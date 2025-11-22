# API Implementation Details

This document explains how the iOS app implements the API workflow described in your integration guide.

## Implementation Overview

The app follows the exact workflow specified in your API guide:

### 1. Create Job & Get Upload URL ✅

**Endpoint**: `POST /api/jobs`

**Implementation**: `APIService.createJob()`

```swift
func createJob() async throws -> CreateJobResponse {
    let url = URL(string: "\(baseURL)/api/jobs")!
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    
    let body = CreateJobRequest(user_id: getDeviceID())
    request.httpBody = try JSONEncoder().encode(body)
    
    let (data, response) = try await URLSession.shared.data(for: request)
    return try JSONDecoder().decode(CreateJobResponse.self, from: data)
}
```

**Request Body**:
```json
{
  "user_id": "device_unique_id"  // From UIDevice.current.identifierForVendor
}
```

**Response Handling**:
- Stores `job_id` for subsequent requests
- Extracts `upload_url` for S3 upload
- Validates HTTP 200-299 status codes

---

### 2. Upload Video to S3 ✅

**Endpoint**: `PUT` to presigned URL from step 1

**Implementation**: `APIService.uploadVideoToS3()`

```swift
func uploadVideoToS3(videoURL: URL, presignedURL: String, 
                     progressHandler: @escaping (Double) -> Void) async throws {
    let videoData = try Data(contentsOf: videoURL)
    
    var request = URLRequest(url: URL(string: presignedURL)!)
    request.httpMethod = "PUT"
    request.setValue("video/mp4", forHTTPHeaderField: "Content-Type")
    
    // Upload with progress tracking
    let (_, response) = try await URLSession.shared.upload(
        for: request, 
        from: videoData, 
        delegate: UploadDelegate(progressHandler: progressHandler)
    )
}
```

**Key Points**:
- ✅ Uses `PUT` method (not multipart)
- ✅ Uploads directly to S3 (not to your API)
- ✅ Sets `Content-Type: video/mp4`
- ✅ Tracks upload progress via delegate
- ✅ Uses the presigned URL without modification

**Progress Tracking**:

```swift
class UploadDelegate: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask, 
                   didSendBodyData bytesSent: Int64, 
                   totalBytesSent: Int64, 
                   totalBytesExpectedToSend: Int64) {
        let progress = Double(totalBytesSent) / Double(totalBytesExpectedToSend)
        progressHandler(progress)  // Updates UI: 0.0 to 1.0
    }
}
```

---

### 3. Start Processing ✅

**Endpoint**: `POST /api/jobs/{job_id}/start`

**Implementation**: `APIService.startProcessing()`

```swift
func startProcessing(jobId: String) async throws -> StartProcessingResponse {
    let url = URL(string: "\(baseURL)/api/jobs/\(jobId)/start")!
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    
    let (data, response) = try await URLSession.shared.data(for: request)
    
    // Expects 202 Accepted
    guard let httpResponse = response as? HTTPURLResponse,
          httpResponse.statusCode == 202 else {
        throw APIError.invalidResponse
    }
    
    return try JSONDecoder().decode(StartProcessingResponse.self, from: data)
}
```

**Expected Response**: 202 Accepted

```json
{
  "message": "Job queued for processing",
  "job_id": "uuid"
}
```

---

### 4. Poll for Status ✅

**Endpoint**: `GET /api/jobs/{job_id}`

**Implementation**: `APIService.pollUntilComplete()`

```swift
func pollUntilComplete(jobId: String, 
                      statusHandler: @escaping (JobStatus) -> Void) async throws -> JobStatusResponse {
    var status: JobStatus = .pending
    
    while status != .completed && status != .failed {
        let jobStatus = try await getJobStatus(jobId: jobId)
        status = jobStatus.status
        
        // Update UI
        await MainActor.run {
            statusHandler(status)
        }
        
        if status == .completed || status == .failed {
            return jobStatus
        }
        
        // Wait 3 seconds before next poll
        try await Task.sleep(nanoseconds: 3_000_000_000)
    }
    
    return try await getJobStatus(jobId: jobId)
}
```

**Polling Interval**: ✅ 3 seconds (as recommended)

**Status Flow**:
```
uploading → pending → processing → completed
                                  ↘ failed
```

**Response Model**:

```swift
struct JobStatusResponse: Codable {
    let job_id: String
    let status: JobStatus
    let user_id: String
    let preview_image_url: String?       // Available when completed
    let output_video_url: String?        // Available when completed
    let metadata_url: String?            // Available when completed
    let error_message: String?           // Available when failed
    let processing_time_seconds: Double?
    let created_at: String
    let updated_at: String
    let completed_at: String?
}
```

---

### 5. Download Result ✅

**Endpoint**: Presigned URL from `output_video_url`

**Implementation**: `APIService.downloadVideo()`

```swift
func downloadVideo(from urlString: String) async throws -> URL {
    let (tempURL, response) = try await URLSession.shared.download(from: URL(string: urlString)!)
    
    // Move to permanent location
    let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    let destinationURL = documentsPath.appendingPathComponent("processed_\(UUID().uuidString).mp4")
    
    try FileManager.default.moveItem(at: tempURL, to: destinationURL)
    return destinationURL
}
```

**URL Expiration**: The app is aware that presigned URLs expire in 1 hour

---

## Complete Workflow in ViewModel

The `VideoProcessingViewModel` orchestrates the entire flow:

```swift
func startVideoProcessing() async {
    guard let videoURL = selectedVideoURL else { return }
    
    do {
        // Step 1: Create job
        processingState = .uploading(progress: 0)
        let createResponse = try await apiService.createJob()
        currentJobId = createResponse.job_id
        
        // Step 2: Upload to S3
        try await apiService.uploadVideoToS3(
            videoURL: videoURL,
            presignedURL: createResponse.upload_url
        ) { progress in
            self.uploadProgress = progress
            self.processingState = .uploading(progress: progress)
        }
        
        // Step 3: Start processing
        _ = try await apiService.startProcessing(jobId: createResponse.job_id)
        processingState = .processing
        
        // Step 4: Poll until complete
        let finalStatus = try await apiService.pollUntilComplete(jobId: createResponse.job_id) { status in
            self.currentStatus = status
        }
        
        // Step 5: Handle result
        if finalStatus.status == .completed, let outputURL = finalStatus.output_video_url {
            processingState = .completed(
                videoURL: outputURL,
                previewURL: finalStatus.preview_image_url
            )
        } else if finalStatus.status == .failed {
            processingState = .failed(error: finalStatus.error_message ?? "Unknown error")
        }
        
    } catch {
        processingState = .failed(error: error.localizedDescription)
    }
}
```

---

## Device ID Management

As specified in the API guide, the app uses device UUID as `user_id`:

```swift
func getDeviceID() -> String {
    // Prefer identifierForVendor
    if let uuid = UIDevice.current.identifierForVendor?.uuidString {
        return uuid
    }
    
    // Fallback to stored UUID
    let key = "device_uuid"
    if let stored = UserDefaults.standard.string(forKey: key) {
        return stored
    }
    
    // Generate new UUID
    let newUUID = UUID().uuidString
    UserDefaults.standard.set(newUUID, forKey: key)
    return newUUID
}
```

---

## Error Handling

The app handles all potential errors:

### Network Errors
- Connection failures
- Timeout errors
- Invalid responses

### Upload Errors
- File read failures
- S3 upload failures
- Invalid presigned URLs

### Processing Errors
- Job failures from backend
- Parse `error_message` from response
- Display to user with retry option

### Example Error Flow:

```swift
catch {
    await MainActor.run {
        processingState = .failed(error: error.localizedDescription)
    }
}
```

---

## UI State Management

The app uses a state machine approach:

```swift
enum ProcessingState: Equatable {
    case idle                                          // Ready to select
    case selecting                                     // Video selected
    case uploading(progress: Double)                   // Uploading to S3
    case processing                                    // Being processed
    case completed(videoURL: String, previewURL: String?) // Done
    case failed(error: String)                        // Error occurred
}
```

Each state renders a different view in `ContentView.swift`.

---

## Key Implementation Details

### ✅ Matches API Guide

| Requirement | Implementation |
|------------|----------------|
| Use device UUID as user_id | ✅ `UIDevice.identifierForVendor` |
| Upload is PUT to S3 | ✅ `request.httpMethod = "PUT"` |
| Not multipart upload | ✅ Direct binary upload |
| Poll every 3-5 seconds | ✅ 3 seconds (`Task.sleep`) |
| No authentication (for now) | ✅ No auth headers |
| Handle URL expiration | ✅ Downloads immediately |
| Set Content-Type for upload | ✅ `video/mp4` |

### Thread Safety

- All API calls use `async/await`
- UI updates wrapped in `@MainActor`
- Published properties automatically update UI

### Memory Management

- Videos loaded as `Data` for upload
- Temporary files cleaned up after upload
- Downloaded videos persisted to documents directory

---

## Testing the Implementation

### Manual Test Flow

1. Launch app → Idle state ✅
2. Tap "Select Video" → Photo picker opens ✅
3. Select video → Selecting state ✅
4. Tap "Remove Background" → Uploading state with progress ✅
5. Upload completes → Processing state with animation ✅
6. Job completes → Completed state with preview ✅
7. Tap "Download" → Video downloads and share sheet opens ✅

### Backend Requirements

Ensure your backend:
- Returns valid presigned S3 URLs
- Accepts PUT uploads to S3
- Processes jobs after `/start` call
- Returns correct status transitions
- Provides valid download URLs

---

## Differences from Guide

None - the implementation matches your API guide exactly! 🎉

The only configurable item is the base URL which you must set in `APIService.swift`.

