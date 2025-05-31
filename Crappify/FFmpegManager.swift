//
//  FFmpegManager.swift
//  Crappify
//
//  Created by Henry Perzinski on 5/31/25.
//

import Foundation

class FFmpegManager: ObservableObject {
    static let shared = FFmpegManager()
    
    private let possiblePaths = [
        "/opt/homebrew/bin/ffmpeg",
        "/usr/local/bin/ffmpeg",
        "/usr/bin/ffmpeg",
        "/opt/local/bin/ffmpeg"
    ]
    
    private var ffmpegPath: String?
    
    private init() {
        findFFmpegPath()
    }
    
    private func findFFmpegPath() {
        // First check common installation paths
        for path in possiblePaths {
            if FileManager.default.fileExists(atPath: path) {
                ffmpegPath = path
                return
            }
        }
        
        // Try to find using 'which' command
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/which")
        process.arguments = ["ffmpeg"]
        
        let pipe = Pipe()
        process.standardOutput = pipe
        
        do {
            try process.run()
            process.waitUntilExit()
            
            if process.terminationStatus == 0 {
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                if let path = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
                   !path.isEmpty {
                    ffmpegPath = path
                }
            }
        } catch {
            print("Error finding ffmpeg: \(error)")
        }
    }
    
    func isFFmpegAvailable() -> Bool {
        return ffmpegPath != nil
    }
    
    func getFFmpegPath() -> String? {
        return ffmpegPath
    }
    
    func getInstallationInstructions() -> String {
        return """
        FFmpeg is not installed on your system. To use Crappify, please install FFmpeg:
        
        1. Install Homebrew (if not already installed):
           /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        
        2. Install FFmpeg using Homebrew:
           brew install ffmpeg
        
        3. Restart Crappify after installation.
        
        Alternative installation methods:
        • Download from https://ffmpeg.org/download.html
        • Install via MacPorts: sudo port install ffmpeg
        """
    }
    
    func convertFile(
        inputPath: String,
        outputPath: String,
        bitrate: String,
        quality: String,
        progressCallback: @escaping (Double) -> Void = { _ in }
    ) async throws {
        guard let ffmpegPath = ffmpegPath else {
            throw ConversionError.ffmpegNotFound
        }
        
        let arguments = [
            "-i", inputPath,
            "-codec:a", "libmp3lame",
            "-b:a", "\(bitrate)k",
            "-q:a", quality,
            "-y", // Overwrite output files
            "-progress", "pipe:1", // Enable progress reporting
            outputPath
        ]
        
        let process = Process()
        process.executableURL = URL(fileURLWithPath: ffmpegPath)
        process.arguments = arguments
        
        let outputPipe = Pipe()
        let errorPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = errorPipe
        
        // Get file duration for progress calculation
        let duration = try await getFileDuration(inputPath: inputPath)
        
        try process.run()
        
        // Monitor progress in background
        Task {
            let outputHandle = outputPipe.fileHandleForReading
            while process.isRunning {
                let data = outputHandle.availableData
                if !data.isEmpty {
                    let output = String(data: data, encoding: .utf8) ?? ""
                    if let progress = parseProgress(from: output, totalDuration: duration) {
                        await MainActor.run {
                            progressCallback(progress)
                        }
                    }
                }
                try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
            }
        }
        
        process.waitUntilExit()
        
        if process.terminationStatus != 0 {
            let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
            let errorMessage = String(data: errorData, encoding: .utf8) ?? "Unknown error"
            throw ConversionError.conversionFailed(errorMessage)
        }
    }
    
    private func getFileDuration(inputPath: String) async throws -> Double {
        guard let ffmpegPath = ffmpegPath else {
            throw ConversionError.ffmpegNotFound
        }
        
        let process = Process()
        process.executableURL = URL(fileURLWithPath: ffmpegPath)
        process.arguments = [
            "-i", inputPath,
            "-f", "null",
            "-"
        ]
        
        let pipe = Pipe()
        process.standardError = pipe
        
        try process.run()
        process.waitUntilExit()
        
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        let output = String(data: data, encoding: .utf8) ?? ""
        
        // Parse duration from ffmpeg output
        let durationRegex = try NSRegularExpression(pattern: "Duration: (\\d{2}):(\\d{2}):(\\d{2})\\.(\\d{2})")
        let range = NSRange(location: 0, length: output.utf16.count)
        
        if let match = durationRegex.firstMatch(in: output, range: range) {
            let hours = Double((output as NSString).substring(with: match.range(at: 1))) ?? 0
            let minutes = Double((output as NSString).substring(with: match.range(at: 2))) ?? 0
            let seconds = Double((output as NSString).substring(with: match.range(at: 3))) ?? 0
            let centiseconds = Double((output as NSString).substring(with: match.range(at: 4))) ?? 0
            
            return hours * 3600 + minutes * 60 + seconds + centiseconds / 100
        }
        
        return 0
    }
    
    private func parseProgress(from output: String, totalDuration: Double) -> Double? {
        // Parse time from ffmpeg progress output
        let timeRegex = try? NSRegularExpression(pattern: "out_time_ms=(\\d+)")
        let range = NSRange(location: 0, length: output.utf16.count)
        
        if let match = timeRegex?.firstMatch(in: output, range: range) {
            let timeString = (output as NSString).substring(with: match.range(at: 1))
            if let timeMicroseconds = Double(timeString) {
                let timeSeconds = timeMicroseconds / 1_000_000
                return min(timeSeconds / totalDuration, 1.0)
            }
        }
        
        return nil
    }
}

enum ConversionError: LocalizedError {
    case ffmpegNotFound
    case conversionFailed(String)
    case invalidFile
    
    var errorDescription: String? {
        switch self {
        case .ffmpegNotFound:
            return "FFmpeg is not installed or not found in PATH"
        case .conversionFailed(let message):
            return "Conversion failed: \(message)"
        case .invalidFile:
            return "Invalid audio file"
        }
    }
}