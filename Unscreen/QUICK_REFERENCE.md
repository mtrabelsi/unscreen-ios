# Unscreen iOS - Quick Reference

## 🎯 One-Page Cheat Sheet

### Project Files

```
📦 Unscreen iOS App
├── 📄 UnscreenApp.swift              → App entry point (@main)
├── 📄 ContentView.swift              → Main UI (all states)
├── 📄 Info.plist                     → Permissions & config
├── 📁 Models/
│   └── JobModels.swift              → API models, enums
├── 📁 Services/
│   └── APIService.swift             → Network layer
├── 📁 ViewModels/
│   └── VideoProcessingViewModel.swift → Business logic
└── 📁 Views/
    └── VideoPicker.swift            → Photo picker
```

### Quick Setup (5 Steps)

1. **Create Xcode project** (iOS App, SwiftUI)
2. **Add files** (copy structure above)
3. **Set API URL** in `APIService.swift` line 8
4. **Run** with ⌘+R
5. **Test** - select video → process → download

### API Configuration

```swift
// Services/APIService.swift, line 8
private let baseURL = "http://your-api-domain.com"  // ← CHANGE THIS

// For local testing:
// Simulator: http://localhost:3000
// Device: http://192.168.1.XXX:3000  (your Mac's IP)
```

### Workflow

```
User → Select Video → Upload to S3 → Process → Download
  ↓         ↓              ↓            ↓          ↓
Idle → Selecting → Uploading(%) → Processing → Completed
                        ↓              ↓
                     3s poll       animate
```

### API Calls

| Step | Method | Endpoint | Description |
|------|--------|----------|-------------|
| 1 | POST | `/api/jobs` | Create job, get upload URL |
| 2 | PUT | S3 presigned URL | Upload video binary |
| 3 | POST | `/api/jobs/{id}/start` | Start processing (202) |
| 4 | GET | `/api/jobs/{id}` | Poll status (3s) |
| 5 | GET | S3 presigned URL | Download result |

### Key Code Locations

**Change Colors**: `ContentView.swift` line 20
```swift
colors: [Color(hex: "667eea"), Color(hex: "764ba2")]
```

**Change Polling**: `APIService.swift` line 93
```swift
try await Task.sleep(nanoseconds: 3_000_000_000)
```

**Device ID**: `APIService.swift` line 11
```swift
UIDevice.current.identifierForVendor?.uuidString
```

### Processing States

```swift
enum ProcessingState {
    case idle                    // 🏠 Welcome screen
    case selecting              // ✅ Video picked
    case uploading(progress)    // ⬆️ 0-100%
    case processing            // ⚙️ Backend working
    case completed(urls)       // 🎉 Success!
    case failed(error)         // ❌ Oops
}
```

### Common Fixes

| Problem | Solution |
|---------|----------|
| Build fails | Check all files in target, iOS 15.0+ |
| No photo access | Info.plist has NSPhotoLibraryUsageDescription |
| Upload fails | Check baseURL, test backend with curl |
| Processing hangs | Verify backend processing, check 3s polling |
| localhost fails on device | Use Mac's IP (ifconfig → inet) |

### Testing Commands

```bash
# Test create job
curl -X POST http://localhost:3000/api/jobs \
  -H "Content-Type: application/json" \
  -d '{"user_id":"test"}'

# Test status
curl http://localhost:3000/api/jobs/YOUR_JOB_ID
```

### Required Permissions (Info.plist)

- ✅ NSPhotoLibraryUsageDescription
- ✅ NSPhotoLibraryAddUsageDescription
- ✅ NSAppTransportSecurity → NSAllowsArbitraryLoads (dev only)

### UI Customization

**Gradient**: `ContentView.swift` line 20
**Button text**: Search for "Select Video", "Remove Background", etc.
**Icons**: Search for `Image(systemName:` throughout
**Fonts**: Search for `.font(.` throughout

### Dependencies

None! Uses only native iOS frameworks:
- SwiftUI (UI)
- Foundation (basics)
- PhotosUI (video picker)
- AVKit (video types)
- UIKit (device ID)

### Performance Tips

- Videos are loaded as `Data` for upload (memory intensive for large files)
- Consider adding compression for large videos
- Polling creates network request every 3s
- Downloads are saved to Documents directory

### Deploy Checklist

- [ ] Update baseURL to production
- [ ] Remove NSAllowsArbitraryLoads (use HTTPS)
- [ ] Add app icon (1024x1024)
- [ ] Test on physical device
- [ ] Add crash reporting
- [ ] Test all error scenarios
- [ ] Archive and upload to TestFlight

### File Sizes

| File | Lines | Purpose |
|------|-------|---------|
| ContentView.swift | ~600 | All UI views |
| APIService.swift | ~200 | Network layer |
| VideoProcessingViewModel.swift | ~90 | State management |
| VideoPicker.swift | ~55 | Photo picker wrapper |
| JobModels.swift | ~50 | Data models |
| UnscreenApp.swift | ~10 | Entry point |

### Next Steps After Setup

1. ✅ Test complete workflow with real video
2. ✅ Customize colors/branding
3. ✅ Add app icon
4. ✅ Test error scenarios
5. ✅ Deploy to TestFlight
6. ✅ Gather feedback
7. ✅ Add enhancements

### Need Help?

- **Setup**: Read `SETUP.md`
- **API details**: Read `API_IMPLEMENTATION.md`
- **Configuration**: Read `CONFIGURATION.md`
- **Overview**: Read `PROJECT_OVERVIEW.md`

---

**TL;DR**: Create Xcode project → Add files → Set API URL → Run → Test! 🚀

