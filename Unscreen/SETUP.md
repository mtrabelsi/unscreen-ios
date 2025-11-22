# Project Setup Guide

## Quick Start

Follow these steps to get your Unscreen iOS app running:

### Step 1: Create Xcode Project

1. Open Xcode
2. File → New → Project
3. Select "App" under iOS
4. Configure:
   - Product Name: **Unscreen**
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Bundle ID: `com.yourcompany.unscreen`

### Step 2: Add Files to Project

Drag and drop the files into your Xcode project in this structure:

```
Unscreen (Group)
├── UnscreenApp.swift          (Replace default)
├── ContentView.swift          (Replace default)
├── Info.plist                 (Replace or merge)
├── Models (Group)
│   └── JobModels.swift
├── Services (Group)
│   └── APIService.swift
├── ViewModels (Group)
│   └── VideoProcessingViewModel.swift
└── Views (Group)
    └── VideoPicker.swift
```

### Step 3: Update API Base URL

In `Services/APIService.swift`, line 8, replace:

```swift
private let baseURL = "http://your-api-domain.com"
```

With your actual API domain.

### Step 4: Configure Build Settings

1. Select your project in the navigator
2. Select the target "Unscreen"
3. Go to "Signing & Capabilities"
4. Select your Team

### Step 5: Set Deployment Target

1. In the same target settings
2. Set "Minimum Deployments" to **iOS 15.0** or higher

### Step 6: Build and Run

Press **⌘ + R** to build and run on a simulator or device.

## File Descriptions

### UnscreenApp.swift
Main app entry point using @main attribute.

### ContentView.swift
Main UI view that contains:
- Idle state with feature cards
- Video selection flow
- Upload progress view
- Processing animation
- Completion view with download
- Error handling

### Models/JobModels.swift
Data models for:
- API requests (CreateJobRequest)
- API responses (CreateJobResponse, JobStatusResponse)
- Job status enum
- Processing state enum

### Services/APIService.swift
API client that handles:
- Job creation (POST /api/jobs)
- S3 upload (PUT to presigned URL)
- Start processing (POST /api/jobs/{id}/start)
- Status polling (GET /api/jobs/{id})
- Video download
- Device UUID management

### ViewModels/VideoProcessingViewModel.swift
ObservableObject that:
- Manages processing state
- Coordinates API calls
- Tracks upload progress
- Handles the complete workflow

### Views/VideoPicker.swift
UIKit wrapper for PHPickerViewController to select videos from photo library.

### Info.plist
Configuration file with:
- Photo library permissions
- Camera permissions
- Network security settings

## Testing Checklist

- [ ] App launches successfully
- [ ] Video picker opens
- [ ] Video can be selected
- [ ] Upload progress shows
- [ ] Processing status updates
- [ ] Completed video can be downloaded
- [ ] Share sheet works
- [ ] Error handling displays correctly
- [ ] Reset functionality works

## Common Issues

### Build Errors

**"Cannot find type 'JobModels' in scope"**
- Make sure all files are added to the target (check Target Membership in File Inspector)

**"Missing Info.plist"**
- Ensure Info.plist is in the project root
- Check Build Settings → Info.plist File path

### Runtime Issues

**"Access Denied" when selecting video**
- Check Info.plist has NSPhotoLibraryUsageDescription
- Delete and reinstall app to trigger permission prompt

**"Invalid URL" error**
- Update the baseURL in APIService.swift
- Ensure backend API is running and accessible

## API Configuration

Your backend must be running and accessible. The app expects these endpoints:

1. `POST /api/jobs` - Create job
2. `PUT <s3-presigned-url>` - Upload video
3. `POST /api/jobs/{id}/start` - Start processing
4. `GET /api/jobs/{id}` - Get status

If using localhost for testing:
- For iOS Simulator: Use `http://localhost:PORT`
- For Physical Device: Use your computer's local IP (e.g., `http://192.168.1.100:PORT`)

## Next Steps

Once the basic app is working:

1. Test with real videos
2. Customize colors and branding
3. Add app icon and launch screen
4. Test error scenarios
5. Optimize for different screen sizes
6. Add analytics (optional)
7. Submit to TestFlight for beta testing

Enjoy building with Unscreen! 🎉

