import Foundation
import UIKit

class APIService {
    static let shared = APIService()
    
    // TODO: Replace with your actual API domain
    private let baseURL = "http://your-api-domain.com"
    
    private init() {}
    
    // MARK: - Device ID
    
    func getDeviceID() -> String {
        if let uuid = UIDevice.current.identifierForVendor?.uuidString {
            return uuid
        }
        // Fallback to stored UUID
        let key = "device_uuid"
        if let stored = UserDefaults.standard.string(forKey: key) {
            return stored
        }
        let newUUID = UUID().uuidString
        UserDefaults.standard.set(newUUID, forKey: key)
        return newUUID
    }
    
    // MARK: - 1. Create Job
    
    func createJob() async throws -> CreateJobResponse {
        let url = URL(string: "\(baseURL)/api/jobs")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = CreateJobRequest(user_id: getDeviceID())
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.invalidResponse
        }
        
        return try JSONDecoder().decode(CreateJobResponse.self, from: data)
    }
    
    // MARK: - 2. Upload Video to S3
    
    func uploadVideoToS3(videoURL: URL, presignedURL: String, progressHandler: @escaping (Double) -> Void) async throws {
        guard let url = URL(string: presignedURL) else {
            throw APIError.invalidURL
        }
        
        let videoData = try Data(contentsOf: videoURL)
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("video/mp4", forHTTPHeaderField: "Content-Type")
        
        // Create upload task with progress tracking
        let (_, response) = try await URLSession.shared.upload(for: request, from: videoData, delegate: UploadDelegate(progressHandler: progressHandler))
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.uploadFailed
        }
    }
    
    // MARK: - 3. Start Processing
    
    func startProcessing(jobId: String) async throws -> StartProcessingResponse {
        let url = URL(string: "\(baseURL)/api/jobs/\(jobId)/start")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 202 else {
            throw APIError.invalidResponse
        }
        
        return try JSONDecoder().decode(StartProcessingResponse.self, from: data)
    }
    
    // MARK: - 4. Get Job Status
    
    func getJobStatus(jobId: String) async throws -> JobStatusResponse {
        let url = URL(string: "\(baseURL)/api/jobs/\(jobId)")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.invalidResponse
        }
        
        return try JSONDecoder().decode(JobStatusResponse.self, from: data)
    }
    
    // MARK: - 5. Poll for Completion
    
    func pollUntilComplete(jobId: String, statusHandler: @escaping (JobStatus) -> Void) async throws -> JobStatusResponse {
        var status: JobStatus = .pending
        
        while status != .completed && status != .failed {
            let jobStatus = try await getJobStatus(jobId: jobId)
            status = jobStatus.status
            
            // Update UI with current status
            await MainActor.run {
                statusHandler(status)
            }
            
            if status == .completed || status == .failed {
                return jobStatus
            }
            
            // Wait 3 seconds before next poll
            try await Task.sleep(nanoseconds: 3_000_000_000)
        }
        
        // Should never reach here, but satisfy compiler
        return try await getJobStatus(jobId: jobId)
    }
    
    // MARK: - 6. Download Video
    
    func downloadVideo(from urlString: String) async throws -> URL {
        guard let url = URL(string: urlString) else {
            throw APIError.invalidURL
        }
        
        let (tempURL, response) = try await URLSession.shared.download(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.downloadFailed
        }
        
        // Move to permanent location
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let destinationURL = documentsPath.appendingPathComponent("processed_\(UUID().uuidString).mp4")
        
        try? FileManager.default.removeItem(at: destinationURL)
        try FileManager.default.moveItem(at: tempURL, to: destinationURL)
        
        return destinationURL
    }
}

// MARK: - Upload Delegate for Progress Tracking

class UploadDelegate: NSObject, URLSessionTaskDelegate {
    let progressHandler: (Double) -> Void
    
    init(progressHandler: @escaping (Double) -> Void) {
        self.progressHandler = progressHandler
    }
    
    func urlSession(_ session: URLSession, task: URLSessionTask, didSendBodyData bytesSent: Int64, totalBytesSent: Int64, totalBytesExpectedToSend: Int64) {
        let progress = Double(totalBytesSent) / Double(totalBytesExpectedToSend)
        DispatchQueue.main.async {
            self.progressHandler(progress)
        }
    }
}

// MARK: - Errors

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case uploadFailed
    case downloadFailed
    case processingFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .uploadFailed:
            return "Failed to upload video"
        case .downloadFailed:
            return "Failed to download video"
        case .processingFailed(let message):
            return "Processing failed: \(message)"
        }
    }
}

