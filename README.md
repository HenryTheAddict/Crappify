# Crappify - Audio to MP3 Converter

A beautiful macOS application that converts multiple audio files to MP3 format using FFmpeg.

## Features

- **Batch Conversion**: Convert multiple audio files at once
- **Multiple Audio Formats**: Supports all common audio formats (WAV, FLAC, AAC, OGG, M4A, etc.)
- **Customizable Quality**: Choose from different bitrates (128, 192, 256, 320 kbps) and quality settings
- **Smart Organization**: Automatically creates subfolders for converted files or saves in original location
- **Progress Tracking**: Real-time conversion progress with file-by-file status
- **Modern UI**: Clean, intuitive SwiftUI interface designed for macOS
- **FFmpeg Integration**: Leverages the powerful FFmpeg library for high-quality conversions

## Requirements

- macOS 12.0 or later
- FFmpeg (installation instructions provided in-app)

## Installation

1. **Install FFmpeg** (required for audio conversion):
   ```bash
   # Install Homebrew if you haven't already
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   
   # Install FFmpeg
   brew install ffmpeg
   ```

2. **Build and Run**:
   - Open `Crappify.xcodeproj` in Xcode
   - Build and run the project (⌘+R)

## Usage

1. **Add Files**: Click "Add Files" to select audio files for conversion
2. **Configure Settings**:
   - Choose bitrate (128-320 kbps)
   - Select quality level (Best to Fast)
   - Toggle subfolder creation
3. **Convert**: Click "Convert to MP3" to start the batch conversion
4. **Monitor Progress**: Watch real-time progress and conversion status

## Conversion Options

### Bitrate Settings
- **128 kbps**: Smaller file size, good for voice/podcasts
- **192 kbps**: Balanced quality and size (default)
- **256 kbps**: High quality for music
- **320 kbps**: Maximum quality, larger files

### Quality Settings
- **Best (0)**: Highest quality, slower conversion
- **High (2)**: High quality, good speed (default)
- **Standard (4)**: Balanced quality and speed
- **Good (6)**: Good quality, faster conversion
- **Fast (9)**: Fastest conversion, lower quality

### Output Organization
- **Subfolders Enabled**: Creates `MP3_Output` folder in each source directory
- **Subfolders Disabled**: Saves converted files alongside originals

## Supported Input Formats

- WAV (Waveform Audio File Format)
- FLAC (Free Lossless Audio Codec)
- AAC (Advanced Audio Coding)
- OGG (Ogg Vorbis)
- M4A (MPEG-4 Audio)
- WMA (Windows Media Audio)
- AIFF (Audio Interchange File Format)
- And many more supported by FFmpeg

## Technical Details

- **Framework**: SwiftUI for modern macOS UI
- **Audio Processing**: FFmpeg for high-quality conversions
- **Architecture**: MVVM pattern with async/await for smooth performance
- **File Management**: Automatic directory creation and organization
- **Error Handling**: Comprehensive error reporting and user feedback

## Troubleshooting

### FFmpeg Not Found
If you see "FFmpeg Not Found" error:
1. Install FFmpeg using Homebrew (see installation instructions)
2. Restart the application
3. If issues persist, FFmpeg might be installed in a non-standard location

### Conversion Failures
- Ensure input files are valid audio files
- Check file permissions for both input and output directories
- Verify sufficient disk space for converted files

### Performance Tips
- For large batches, consider using "Fast" quality setting
- Close other applications during conversion for better performance
- Use SSD storage for faster file I/O

## License

This project is open source. FFmpeg is licensed under LGPL/GPL.

## Contributing

Contributions are welcome! Please feel free to submit issues and enhancement requests.

---

**Note**: This application requires FFmpeg to be installed on your system. The app will guide you through the installation process if FFmpeg is not detected.