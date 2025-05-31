//
//  ContentView.swift
//  Crappify
//
//  Created by Henry Perzinski on 5/31/25.
//

import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var selectedFiles: [URL] = []
    @State private var isConverting = false
    @State private var conversionProgress: Double = 0.0
    @State private var currentFile = ""
    @State private var showingFilePicker = false
    @State private var bitrate = "192"
    @State private var quality = "2"
    @State private var createSubfolders = true
    @State private var conversionLog: [String] = []
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var showingFFmpegAlert = false
    
    @StateObject private var ffmpegManager = FFmpegManager.shared
    
    let bitrateOptions = ["128", "192", "256", "320"]
    let qualityOptions = [("0", "Best"), ("2", "High"), ("4", "Standard"), ("6", "Good"), ("9", "Fast")]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Header
                VStack {
                    Image(systemName: "waveform.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    
                    Text("Crappify")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Convert audio files to MP3")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top)
                
                // File Selection
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Selected Files")
                            .font(.headline)
                        Spacer()
                        Text("\(selectedFiles.count) files")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 5) {
                            if selectedFiles.isEmpty {
                                Text("No files selected")
                                    .foregroundColor(.secondary)
                                    .italic()
                                    .frame(maxWidth: .infinity, alignment: .center)
                                    .padding(.vertical, 20)
                            } else {
                                ForEach(selectedFiles, id: \.self) { file in
                                    HStack {
                                        Image(systemName: "music.note")
                                            .foregroundColor(.blue)
                                        Text(file.lastPathComponent)
                                            .lineLimit(1)
                                        Spacer()
                                        Button("Remove") {
                                            selectedFiles.removeAll { $0 == file }
                                        }
                                        .buttonStyle(.borderless)
                                        .foregroundColor(.red)
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(8)
                                }
                            }
                        }
                    }
                    .frame(maxHeight: 150)
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(10)
                    
                    HStack {
                        Button("Add Files") {
                            showingFilePicker = true
                        }
                        .buttonStyle(.borderedProminent)
                        
                        Button("Clear All") {
                            selectedFiles.removeAll()
                        }
                        .buttonStyle(.bordered)
                        .disabled(selectedFiles.isEmpty)
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(15)
                
                // Conversion Options
                VStack(alignment: .leading, spacing: 15) {
                    Text("Conversion Options")
                        .font(.headline)
                    
                    HStack {
                        Text("Bitrate:")
                            .frame(width: 80, alignment: .leading)
                        Picker("Bitrate", selection: $bitrate) {
                            ForEach(bitrateOptions, id: \.self) { rate in
                                Text("\(rate) kbps").tag(rate)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    
                    HStack {
                        Text("Quality:")
                            .frame(width: 80, alignment: .leading)
                        Picker("Quality", selection: $quality) {
                            ForEach(qualityOptions, id: \.0) { option in
                                Text(option.1).tag(option.0)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    
                    Toggle("Create subfolders for output", isOn: $createSubfolders)
                }
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(15)
                
                // Conversion Progress
                if isConverting {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Converting...")
                            .font(.headline)
                        
                        ProgressView(value: conversionProgress)
                            .progressViewStyle(LinearProgressViewStyle())
                        
                        Text("Current: \(currentFile)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(15)
                }
                
                // Convert Button
                Button(action: startConversion) {
                    HStack {
                        if isConverting {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("Converting...")
                        } else {
                            Image(systemName: "arrow.triangle.2.circlepath")
                            Text("Convert to MP3")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(isConverting ? Color.gray : (ffmpegManager.isFFmpegAvailable() ? Color.blue : Color.red))
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .disabled(selectedFiles.isEmpty || isConverting || !ffmpegManager.isFFmpegAvailable())
                
                Spacer()
            }
            .padding()
            .navigationTitle("")
        }
        .fileImporter(
            isPresented: $showingFilePicker,
            allowedContentTypes: [.audio],
            allowsMultipleSelection: true
        ) { result in
            switch result {
            case .success(let files):
                selectedFiles.append(contentsOf: files)
            case .failure(let error):
                alertMessage = "Error selecting files: \(error.localizedDescription)"
                showingAlert = true
            }
        }
        .alert("Conversion Status", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
        .alert("FFmpeg Not Found", isPresented: $showingFFmpegAlert) {
            Button("OK") { }
            Button("Copy Instructions") {
                let pasteboard = NSPasteboard.general
                pasteboard.clearContents()
                pasteboard.setString(ffmpegManager.getInstallationInstructions(), forType: .string)
            }
        } message: {
            Text(ffmpegManager.getInstallationInstructions())
        }
        .onAppear {
            if !ffmpegManager.isFFmpegAvailable() {
                showingFFmpegAlert = true
            }
        }
    }
    
    private func startConversion() {
        guard !selectedFiles.isEmpty else { return }
        
        isConverting = true
        conversionProgress = 0.0
        conversionLog.removeAll()
        
        Task {
            await convertFiles()
        }
    }
    
    private func convertFiles() async {
        let totalFiles = selectedFiles.count
        
        for (index, file) in selectedFiles.enumerated() {
            await MainActor.run {
                currentFile = file.lastPathComponent
                conversionProgress = Double(index) / Double(totalFiles)
            }
            
            await convertSingleFile(file)
            
            // Small delay to show progress
            try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        }
        
        await MainActor.run {
            conversionProgress = 1.0
            isConverting = false
            alertMessage = "Conversion completed! \(totalFiles) files converted to MP3."
            showingAlert = true
        }
    }
    
    private func convertSingleFile(_ inputFile: URL) async {
        let inputPath = inputFile.path
        let inputDirectory = inputFile.deletingLastPathComponent()
        let fileName = inputFile.deletingPathExtension().lastPathComponent
        
        let outputDirectory: URL
        if createSubfolders {
            outputDirectory = inputDirectory.appendingPathComponent("MP3_Output")
        } else {
            outputDirectory = inputDirectory
        }
        
        let outputFile = outputDirectory.appendingPathComponent("\(fileName).mp3")
        
        // Create output directory if it doesn't exist
        try? FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)
        
        do {
            try await FFmpegManager.shared.convertFile(
                inputPath: inputPath,
                outputPath: outputFile.path,
                bitrate: bitrate,
                quality: quality
            )
            
            await MainActor.run {
                conversionLog.append("✅ Converted: \(fileName)")
            }
        } catch {
            await MainActor.run {
                conversionLog.append("❌ Failed: \(fileName) - \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    ContentView()
}
