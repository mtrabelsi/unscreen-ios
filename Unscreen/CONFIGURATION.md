# Configuration

## API Configuration

To configure your API endpoint, edit `Services/APIService.swift`:

```swift
private let baseURL = "http://your-api-domain.com"
```

### Development Configuration

For local development:

- **iOS Simulator**: Use `http://localhost:3000` (or your port)
- **Physical Device**: Use your computer's local IP, e.g., `http://192.168.1.100:3000`

To find your local IP:
- macOS: System Preferences → Network → Your connection → IP Address
- Or run `ifconfig | grep "inet "` in Terminal

### Production Configuration

For production, update to your production API domain:

```swift
private let baseURL = "https://api.yourdomain.com"
```

## Device ID

The app automatically generates and persists a unique device ID using:
1. `UIDevice.current.identifierForVendor` (preferred)
2. Generated UUID stored in UserDefaults (fallback)

This is used as the `user_id` in API requests.

## Upload Configuration

### Supported Video Formats
- MP4 (default)
- MOV
- M4V

To support more formats, modify `VideoPicker.swift`:

```swift
config.filter = .videos // Currently selects all video formats
```

### Upload Timeout

The default URLSession has no timeout. To add one, modify `APIService.swift`:

```swift
let configuration = URLSessionConfiguration.default
configuration.timeoutIntervalForRequest = 300 // 5 minutes
configuration.timeoutIntervalForResource = 600 // 10 minutes
let session = URLSession(configuration: configuration)
```

## Polling Configuration

Job status polling interval is 3 seconds. To adjust:

In `APIService.swift`, modify:

```swift
try await Task.sleep(nanoseconds: 3_000_000_000) // 3 seconds
// Change to:
try await Task.sleep(nanoseconds: 5_000_000_000) // 5 seconds
```

## UI Customization

### Colors

Main gradient colors in `ContentView.swift`:

```swift
LinearGradient(
    colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
    startPoint: .topLeading,
    endPoint: .bottomTrailing
)
```

To change the theme, replace the hex values:

```swift
LinearGradient(
    colors: [Color(hex: "YOUR_COLOR_1"), Color(hex: "YOUR_COLOR_2")],
    startPoint: .topLeading,
    endPoint: .bottomTrailing
)
```

### Animation Speed

Rotation animation in processing view:

```swift
withAnimation(.linear(duration: 1).repeatForever(autoreverses: false)) {
    isRotating = 360
}
```

Change `duration: 1` to adjust speed (lower = faster).

## Network Security

### App Transport Security

The default `Info.plist` allows all HTTP connections:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

**For production**, use HTTPS and remove this setting, or limit to specific domains:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <false/>
    <key>NSExceptionDomains</key>
    <dict>
        <key>yourdomain.com</key>
        <dict>
            <key>NSExceptionAllowsInsecureHTTPLoads</key>
            <true/>
            <key>NSIncludesSubdomains</key>
            <true/>
        </dict>
    </dict>
</dict>
```

## File Storage

Processed videos are saved to:

```swift
FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
```

To change storage location or add cleanup:

```swift
// In APIService.downloadVideo()
let documentsPath = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
```

## Error Messages

To customize error messages, edit `APIError` enum in `APIService.swift`:

```swift
enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case uploadFailed
    case downloadFailed
    case processingFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Your custom message here"
        // ...
        }
    }
}
```

## Debug Mode

To add debug logging, add this extension to `APIService.swift`:

```swift
private func log(_ message: String) {
    #if DEBUG
    print("[Unscreen] \(message)")
    #endif
}
```

Then use throughout:

```swift
log("Creating job for user: \(deviceId)")
```

## Build Configurations

To create different configurations (Dev, Staging, Prod):

1. In Xcode: Project → Info → Configurations
2. Duplicate "Debug" and "Release"
3. Name them "Dev", "Staging", "Prod"
4. Add build settings for each

Then use in code:

```swift
#if DEV
private let baseURL = "http://localhost:3000"
#elseif STAGING
private let baseURL = "https://staging-api.yourdomain.com"
#else
private let baseURL = "https://api.yourdomain.com"
#endif
```

## Performance Optimization

### Image Caching

For preview images, the default `AsyncImage` doesn't cache. Consider adding a caching layer or using a library like Kingfisher.

### Video Compression

To compress videos before upload, add to `VideoProcessingViewModel`:

```swift
import AVFoundation

func compressVideo(url: URL) async throws -> URL {
    // Add compression logic
}
```

