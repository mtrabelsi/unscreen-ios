import Foundation

// MARK: - Request Models

struct CreateJobRequest: Codable {
    let user_id: String
}

struct StartProcessingRequest: Codable {
    // Empty body for start processing
}

// MARK: - Response Models

struct CreateJobResponse: Codable {
    let job_id: String
    let upload_url: String
    let status: String
}

struct JobStatusResponse: Codable {
    let job_id: String
    let status: JobStatus
    let user_id: String
    let preview_image_url: String?
    let output_video_url: String?
    let metadata_url: String?
    let error_message: String?
    let processing_time_seconds: Double?
    let created_at: String
    let updated_at: String
    let completed_at: String?
}

enum JobStatus: String, Codable {
    case uploading
    case pending
    case processing
    case completed
    case failed
}

struct StartProcessingResponse: Codable {
    let message: String
    let job_id: String
}

// MARK: - Processing State

enum ProcessingState: Equatable {
    case idle
    case selecting
    case uploading(progress: Double)
    case processing
    case completed(videoURL: String, previewURL: String?)
    case failed(error: String)
}

