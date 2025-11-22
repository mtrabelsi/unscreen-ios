import SwiftUI
import AVKit

struct ContentView: View {
    @StateObject private var viewModel = VideoProcessingViewModel()
    @State private var showVideoPicker = false
    @State private var showResult = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Main content
                    ScrollView {
                        VStack(spacing: 24) {
                            // Header
                            VStack(spacing: 8) {
                                Image(systemName: "video.badge.waveform.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.white)
                                    .padding(.top, 40)
                                
                                Text("Unscreen")
                                    .font(.system(size: 36, weight: .bold))
                                    .foregroundColor(.white)
                                
                                Text("Remove video backgrounds instantly")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            .padding(.bottom, 20)
                            
                            // Content based on state
                            switch viewModel.processingState {
                            case .idle:
                                IdleStateView(showVideoPicker: $showVideoPicker)
                                
                            case .selecting:
                                SelectingStateView(viewModel: viewModel)
                                
                            case .uploading(let progress):
                                UploadingStateView(progress: progress)
                                
                            case .processing:
                                ProcessingStateView(status: viewModel.currentStatus)
                                
                            case .completed(let videoURL, let previewURL):
                                CompletedStateView(
                                    videoURL: videoURL,
                                    previewURL: previewURL,
                                    viewModel: viewModel
                                )
                                
                            case .failed(let error):
                                FailedStateView(error: error, viewModel: viewModel)
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showVideoPicker) {
                VideoPicker(selectedVideoURL: $viewModel.selectedVideoURL)
                    .onChange(of: viewModel.selectedVideoURL) { newValue in
                        if newValue != nil {
                            viewModel.selectVideo(url: newValue!)
                            showVideoPicker = false
                        }
                    }
            }
        }
    }
}

// MARK: - Idle State

struct IdleStateView: View {
    @Binding var showVideoPicker: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            // Feature cards
            VStack(spacing: 16) {
                FeatureCard(
                    icon: "sparkles",
                    title: "AI-Powered",
                    description: "Advanced AI removes backgrounds with precision"
                )
                
                FeatureCard(
                    icon: "bolt.fill",
                    title: "Lightning Fast",
                    description: "Process your videos in seconds"
                )
                
                FeatureCard(
                    icon: "arrow.down.circle.fill",
                    title: "Easy Export",
                    description: "Download and share your videos instantly"
                )
            }
            .padding(.top, 20)
            
            // CTA Button
            Button(action: { showVideoPicker = true }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                    Text("Select Video")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.white)
                .foregroundColor(Color(hex: "667eea"))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 20, y: 10)
            }
            .padding(.top, 20)
        }
    }
}

// MARK: - Feature Card

struct FeatureCard: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(Color(hex: "667eea"))
                .frame(width: 50, height: 50)
                .background(Color.white)
                .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
            }
            
            Spacer()
        }
        .padding()
        .background(Color.white.opacity(0.15))
        .cornerRadius(16)
    }
}

// MARK: - Selecting State

struct SelectingStateView: View {
    @ObservedObject var viewModel: VideoProcessingViewModel
    
    var body: some View {
        VStack(spacing: 24) {
            // Video preview placeholder
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.2))
                .frame(height: 200)
                .overlay(
                    Image(systemName: "video.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.white.opacity(0.6))
                )
            
            Text("Video Selected")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text("Ready to remove the background")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))
            
            Button(action: {
                Task {
                    await viewModel.startVideoProcessing()
                }
            }) {
                HStack {
                    Image(systemName: "wand.and.stars")
                        .font(.title2)
                    Text("Remove Background")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.white)
                .foregroundColor(Color(hex: "667eea"))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 20, y: 10)
            }
            
            Button(action: {
                viewModel.reset()
            }) {
                Text("Cancel")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(.top, 8)
        }
        .padding(.vertical, 40)
    }
}

// MARK: - Uploading State

struct UploadingStateView: View {
    let progress: Double
    
    var body: some View {
        VStack(spacing: 24) {
            // Progress circle
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.2), lineWidth: 10)
                    .frame(width: 120, height: 120)
                
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.white, lineWidth: 10)
                    .frame(width: 120, height: 120)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear, value: progress)
                
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.top, 40)
            
            VStack(spacing: 8) {
                Text("Uploading Video")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Text("Please wait while we upload your video")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding(.vertical, 40)
    }
}

// MARK: - Processing State

struct ProcessingStateView: View {
    let status: JobStatus
    
    var body: some View {
        VStack(spacing: 24) {
            // Animated loader
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.2), lineWidth: 10)
                    .frame(width: 120, height: 120)
                
                Circle()
                    .trim(from: 0, to: 0.7)
                    .stroke(Color.white, lineWidth: 10)
                    .frame(width: 120, height: 120)
                    .rotationEffect(.degrees(0))
                    .modifier(RotatingModifier())
                
                Image(systemName: "sparkles")
                    .font(.system(size: 40))
                    .foregroundColor(.white)
            }
            .padding(.top, 40)
            
            VStack(spacing: 8) {
                Text(statusText)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Text("AI is working its magic...")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding(.vertical, 40)
    }
    
    var statusText: String {
        switch status {
        case .pending:
            return "Preparing..."
        case .processing:
            return "Removing Background"
        default:
            return "Processing"
        }
    }
}

// MARK: - Completed State

struct CompletedStateView: View {
    let videoURL: String
    let previewURL: String?
    @ObservedObject var viewModel: VideoProcessingViewModel
    @State private var isDownloading = false
    @State private var downloadedURL: URL?
    @State private var showShareSheet = false
    
    var body: some View {
        VStack(spacing: 24) {
            // Success icon
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 120, height: 120)
                
                Image(systemName: "checkmark")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(Color(hex: "667eea"))
            }
            .padding(.top, 40)
            
            VStack(spacing: 8) {
                Text("All Done! 🎉")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Your video is ready")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
            }
            
            // Preview image if available
            if let previewURL = previewURL {
                AsyncImage(url: URL(string: previewURL)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 200)
                        .clipped()
                        .cornerRadius(20)
                } placeholder: {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white.opacity(0.2))
                        .frame(height: 200)
                }
                .padding(.vertical, 8)
            }
            
            // Action buttons
            VStack(spacing: 12) {
                Button(action: {
                    Task {
                        isDownloading = true
                        do {
                            downloadedURL = try await viewModel.downloadVideo(from: videoURL)
                            showShareSheet = true
                        } catch {
                            print("Download error: \(error)")
                        }
                        isDownloading = false
                    }
                }) {
                    HStack {
                        if isDownloading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "667eea")))
                        } else {
                            Image(systemName: "arrow.down.circle.fill")
                                .font(.title2)
                            Text("Download Video")
                                .font(.headline)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.white)
                    .foregroundColor(Color(hex: "667eea"))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.1), radius: 20, y: 10)
                }
                .disabled(isDownloading)
                
                Button(action: {
                    viewModel.reset()
                }) {
                    HStack {
                        Image(systemName: "plus.circle")
                        Text("Process Another Video")
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.white.opacity(0.2))
                    .foregroundColor(.white)
                    .cornerRadius(16)
                }
            }
            .padding(.top, 12)
        }
        .padding(.vertical, 40)
        .sheet(isPresented: $showShareSheet) {
            if let url = downloadedURL {
                ShareSheet(items: [url])
            }
        }
    }
}

// MARK: - Failed State

struct FailedStateView: View {
    let error: String
    @ObservedObject var viewModel: VideoProcessingViewModel
    
    var body: some View {
        VStack(spacing: 24) {
            // Error icon
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 120, height: 120)
                
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.red)
            }
            .padding(.top, 40)
            
            VStack(spacing: 8) {
                Text("Something Went Wrong")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Text(error)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Button(action: {
                viewModel.reset()
            }) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("Try Again")
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.white)
                .foregroundColor(Color(hex: "667eea"))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 20, y: 10)
            }
            .padding(.top, 12)
        }
        .padding(.vertical, 40)
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Rotating Modifier

struct RotatingModifier: ViewModifier {
    @State private var isRotating = 0.0
    
    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(isRotating))
            .onAppear {
                withAnimation(.linear(duration: 1).repeatForever(autoreverses: false)) {
                    isRotating = 360
                }
            }
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    ContentView()
}

