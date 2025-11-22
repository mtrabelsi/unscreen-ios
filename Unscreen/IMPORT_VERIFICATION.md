# Import Verification & Troubleshooting

## ✅ All Imports Are Now Correct

All files have been verified and have the correct imports for an iOS project.

### File Import Summary

#### 1. UnscreenApp.swift ✅
```swift
import SwiftUI
```
**Used for**: SwiftUI App protocol, entry point

---

#### 2. ContentView.swift ✅
```swift
import SwiftUI
import AVKit
```
**Used for**:
- `SwiftUI` - All UI components
- `AVKit` - Video types and player support

---

#### 3. Models/JobModels.swift ✅
```swift
import Foundation
```
**Used for**: Codable protocols, basic Swift types

---

#### 4. Services/APIService.swift ✅
```swift
import Foundation
import UIKit
```
**Used for**:
- `Foundation` - URLSession, Data, JSONEncoder/Decoder
- `UIKit` - UIDevice for getting device UUID

---

#### 5. ViewModels/VideoProcessingViewModel.swift ✅
```swift
import SwiftUI
import PhotosUI
import AVKit
```
**Used for**:
- `SwiftUI` - ObservableObject, Published
- `PhotosUI` - PHPickerViewController types
- `AVKit` - Video handling

---

#### 6. Views/VideoPicker.swift ✅
```swift
import SwiftUI
import PhotosUI
import AVKit
import UniformTypeIdentifiers
```
**Used for**:
- `SwiftUI` - UIViewControllerRepresentable
- `PhotosUI` - PHPickerViewController, PHPickerConfiguration
- `AVKit` - Video support
- `UniformTypeIdentifiers` - UTType.movie

---

## Common Xcode Issues & Solutions

### Issue 1: "Cannot find type in scope"
**Solution**: Make sure all files are added to your target
1. Select each Swift file in Xcode
2. Open File Inspector (right sidebar)
3. Check "Target Membership" - ensure "Unscreen" is checked

### Issue 2: "No such module"
**Solution**: Check your deployment target
1. Select project in Xcode
2. Select target "Unscreen"
3. General tab → Deployment Info → Minimum Deployments should be **iOS 15.0** or higher

### Issue 3: Build errors about Info.plist
**Solution**: Update build settings
1. Select project → Build Settings
2. Search for "Info.plist"
3. Set path to: `Unscreen/Info.plist`

### Issue 4: "App Transport Security" errors
**Solution**: Info.plist is already configured with NSAllowsArbitraryLoads
- This allows HTTP connections for development
- For production, switch to HTTPS and remove this setting

### Issue 5: Photo picker not appearing
**Solution**: Info.plist permissions
- Already included: NSPhotoLibraryUsageDescription
- Delete app from simulator/device and reinstall to trigger permission prompt

---

## Verify Your Setup

### 1. Check File Structure in Xcode
Your Xcode project navigator should look like:

```
Unscreen (blue folder)
├── UnscreenApp.swift
├── ContentView.swift
├── Models (folder)
│   └── JobModels.swift
├── Services (folder)
│   └── APIService.swift
├── ViewModels (folder)
│   └── VideoProcessingViewModel.swift
├── Views (folder)
│   └── VideoPicker.swift
├── Assets.xcassets
└── Info.plist
```

### 2. Verify Target Membership
For **each Swift file** (7 total):
- [x] UnscreenApp.swift → Target: Unscreen
- [x] ContentView.swift → Target: Unscreen
- [x] JobModels.swift → Target: Unscreen
- [x] APIService.swift → Target: Unscreen
- [x] VideoProcessingViewModel.swift → Target: Unscreen
- [x] VideoPicker.swift → Target: Unscreen

### 3. Build Settings to Check
- **iOS Deployment Target**: 15.0 or higher
- **Swift Language Version**: Swift 5
- **Info.plist File**: Unscreen/Info.plist

---

## Quick Build Test

Try building with these steps:

1. **Clean Build Folder**: ⌘ + Shift + K
2. **Build**: ⌘ + B
3. **Run**: ⌘ + R

If you still see errors, check the specific error messages and:
- Look for typos in file names
- Ensure no duplicate files
- Verify all files are saved
- Restart Xcode if needed

---

## API Configuration Reminder

Don't forget to update the API base URL in `Services/APIService.swift`:

```swift
private let baseURL = "http://your-api-domain.com"  // ← Change this!
```

For local testing:
- **Simulator**: `http://localhost:3000` (or your port)
- **Physical Device**: `http://192.168.x.x:3000` (your Mac's IP)

To find your Mac's IP:
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

---

## Module Dependencies

The app uses **ONLY native iOS frameworks** - no external dependencies needed!

All required frameworks come with iOS:
- ✅ SwiftUI (iOS 13+)
- ✅ Foundation (iOS 2.0+)
- ✅ UIKit (iOS 2.0+)
- ✅ AVKit (iOS 8.0+)
- ✅ PhotosUI (iOS 14.0+)
- ✅ UniformTypeIdentifiers (iOS 14.0+)

---

## Still Having Issues?

If you're still seeing errors after checking everything above:

1. **Share the exact error message** - Copy from Xcode's issue navigator
2. **Check which file** - The error will indicate which file has the problem
3. **Line number** - Note which line is causing the issue

Common error patterns:

- `"Cannot find X in scope"` → Missing target membership
- `"No such module X"` → Wrong iOS version or typo in import
- `"Type X is not available"` → iOS version too low
- `"Value of type X has no member Y"` → Missing import

---

## Working Configuration

Your project should build successfully with:
- Xcode 13.0+
- iOS 15.0+ deployment target
- All Swift files added to target
- Info.plist properly configured
- No external dependencies

**Status**: ✅ All imports verified and correct!

