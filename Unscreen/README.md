# Unscreen iOS App

A modern iOS application for removing video backgrounds using AI, built with Swift and SwiftUI.

## Features

- 📹 **Video Selection**: Select videos from your photo library
- ☁️ **Cloud Processing**: Upload videos to S3 for background removal
- 🎨 **Modern UI**: Beautiful, minimal interface with gradient backgrounds
- ⚡ **Real-time Progress**: Live upload and processing status updates
- 💾 **Easy Download**: Download and share processed videos
- 🔄 **Status Polling**: Automatic job status updates

## Requirements

- iOS 15.0+
- Xcode 13.0+
- Swift 5.5+

## Setup Instructions

### 1. Create a New Xcode Project

1. Open Xcode
2. Create a new project: **File → New → Project**
3. Choose **iOS → App**
4. Enter the following details:
   - **Product Name**: Unscreen
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Bundle Identifier**: com.yourcompany.unscreen

### 2. Add the Source Files

Copy the following files from this repository into your Xcode project:

```
Unscreen/
├── UnscreenApp.swift          (Replace the default App file)
├── ContentView.swift          (Replace the default ContentView)
├── Info.plist                 (Replace or merge with existing)
├── Models/
│   └── JobModels.swift
├── Services/
│   └── APIService.swift
├── ViewModels/
│   └── VideoProcessingViewModel.swift
└── Views/
    └── VideoPicker.swift
```

### 3. Configure API Base URL

Open `Services/APIService.swift` and update the base URL:

```swift
private let baseURL = "http://your-api-domain.com"
```

Replace `your-api-domain.com` with your actual API domain.

### 4. Add Required Capabilities

1. Select your project in Xcode
2. Go to **Signing & Capabilities**
3. Ensure you have a valid **Team** selected

### 5. Build and Run

1. Select a simulator or connected device
2. Press **⌘ + R** to build and run

## Architecture

### Models
- **JobModels.swift**: Data models for API requests/responses and processing states

### Services
- **APIService.swift**: Handles all API communication including:
  - Job creation
  - S3 upload with progress tracking
  - Job status polling
  - Video download

### ViewModels
- **VideoProcessingViewModel.swift**: Manages the video processing workflow and state

### Views
- **ContentView.swift**: Main UI with state-based views for each processing stage
- **VideoPicker.swift**: PHPicker integration for video selection

## API Workflow

The app follows this workflow:

1. **Create Job** - `POST /api/jobs`
   - Creates a new processing job
   - Returns job ID and S3 upload URL

2. **Upload Video** - `PUT` to S3 presigned URL
   - Uploads video directly to S3
   - Tracks upload progress

3. **Start Processing** - `POST /api/jobs/{job_id}/start`
   - Triggers background removal processing

4. **Poll Status** - `GET /api/jobs/{job_id}`
   - Polls every 3 seconds until completion
   - Updates UI with current status

5. **Download Result** - Download from presigned URL
   - Downloads processed video
   - Allows sharing via iOS share sheet

## UI States

The app handles the following states:

- **Idle**: Welcome screen with feature cards
- **Selecting**: Video selected, ready to process
- **Uploading**: Shows upload progress
- **Processing**: Shows processing animation
- **Completed**: Shows success with download option
- **Failed**: Shows error with retry option

## Customization

### Colors

The app uses a purple gradient theme. To customize colors, edit the `LinearGradient` in `ContentView.swift`:

```swift
LinearGradient(
    colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
    startPoint: .topLeading,
    endPoint: .bottomTrailing
)
```

### Polling Interval

To adjust the status polling interval, modify the sleep duration in `APIService.swift`:

```swift
try await Task.sleep(nanoseconds: 3_000_000_000) // 3 seconds
```

## Error Handling

The app includes comprehensive error handling for:
- Network failures
- Invalid responses
- Upload failures
- Processing failures

Errors are displayed to users with clear messages and retry options.

## Privacy

The app requires the following permissions (configured in Info.plist):
- Photo Library Access (to select videos)
- Photo Library Write Access (to save processed videos)

## Testing

To test the app:

1. Ensure your backend API is running
2. Update the API base URL in `APIService.swift`
3. Run the app and select a video
4. Monitor the upload and processing progress
5. Download the processed video when complete

## Troubleshooting

### "Invalid URL" Error
- Check that the API base URL is correct in `APIService.swift`
- Ensure the API is accessible from your device/simulator

### Upload Fails
- Verify the presigned S3 URL is valid
- Check network connectivity
- Ensure video file is in a supported format

### Processing Never Completes
- Check backend logs for processing errors
- Verify the job status endpoint is working
- Ensure the backend is processing the job

## Future Enhancements

- [ ] Support for multiple video formats
- [ ] Video preview before upload
- [ ] Processing history
- [ ] User authentication
- [ ] Pricing and subscriptions
- [ ] Custom output settings

## License

This project is provided as-is for demonstration purposes.

## Support

For issues or questions, please contact your backend API provider.

