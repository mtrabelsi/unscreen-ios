import SwiftUI
import PhotosUI
import AVKit
import Combine

class VideoProcessingViewModel: ObservableObject {
    @Published var processingState: ProcessingState = .idle
    @Published var selectedVideoURL: URL?
    @Published var currentJobId: String?
    @Published var uploadProgress: Double = 0
    @Published var currentStatus: JobStatus = .uploading
    
    private let apiService = APIService.shared
    
    func selectVideo(url: URL) {
        selectedVideoURL = url
        processingState = .selecting
    }
    
    func startVideoProcessing() async {
        guard let videoURL = selectedVideoURL else { return }
        
        do {
            // Step 1: Create job
            await MainActor.run {
                processingState = .uploading(progress: 0)
            }
            
            let createResponse = try await apiService.createJob()
            currentJobId = createResponse.job_id
            
            // Step 2: Upload to S3
            try await apiService.uploadVideoToS3(
                videoURL: videoURL,
                presignedURL: createResponse.upload_url
            ) { [weak self] progress in
                Task { @MainActor in
                    self?.uploadProgress = progress
                    self?.processingState = .uploading(progress: progress)
                }
            }
            
            // Step 3: Start processing
            _ = try await apiService.startProcessing(jobId: createResponse.job_id)
            
            await MainActor.run {
                processingState = .processing
            }
            
            // Step 4: Poll for completion
            let finalStatus = try await apiService.pollUntilComplete(jobId: createResponse.job_id) { [weak self] status in
                self?.currentStatus = status
            }
            
            // Step 5: Handle result
            if finalStatus.status == .completed, let outputURL = finalStatus.output_video_url {
                await MainActor.run {
                    processingState = .completed(
                        videoURL: outputURL,
                        previewURL: finalStatus.preview_image_url
                    )
                }
            } else if finalStatus.status == .failed {
                let errorMsg = finalStatus.error_message ?? "Unknown error"
                await MainActor.run {
                    processingState = .failed(error: errorMsg)
                }
            }
            
        } catch {
            await MainActor.run {
                processingState = .failed(error: error.localizedDescription)
            }
        }
    }
    
    func reset() {
        processingState = .idle
        selectedVideoURL = nil
        currentJobId = nil
        uploadProgress = 0
        currentStatus = .uploading
    }
    
    func downloadVideo(from urlString: String) async throws -> URL {
        return try await apiService.downloadVideo(from: urlString)
    }
}

