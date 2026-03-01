import SwiftUI

/// Example integration of CameraScanView with ScanPreviewView
/// Story 3.1 + 3.3: Complete camera → preview flow
/// This shows how other views should present the camera scanner and preview
struct CameraScanIntegrationExample: View {
    @State private var showingCamera = false
    @State private var showingPreview = false
    @State private var capturedImage: UIImage?
    @State private var analyzedImage: UIImage?
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                if let image = analyzedImage {
                    // Show analyzed image
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 300)
                        .cornerRadius(12)
                    
                    Text("Image scanned and analyzed!")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    
                    Text("In the real app, this would show OCR results and AI analysis.")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                } else {
                    // Empty state
                    VStack(spacing: 16) {
                        Image(systemName: "doc.text.viewfinder")
                            .font(.system(size: 80))
                            .foregroundStyle(.blue)
                        
                        Text("Scan Your First Lease")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Get instant AI analysis of risky clauses")
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                // Scan button
                Button {
                    showingCamera = true
                } label: {
                    Label("Scan Lease", systemImage: "camera")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.accentColor)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 32)
            }
            .navigationTitle("Camera Scanner Demo")
            // Step 1: Show camera scanner
            .fullScreenCover(isPresented: $showingCamera) {
                CameraScanView { image in
                    // Capture image and show preview
                    capturedImage = image
                    showingCamera = false
                    showingPreview = true
                }
            }
            // Step 2: Show scan preview
            .fullScreenCover(isPresented: $showingPreview) {
                if let image = capturedImage {
                    ScanPreviewView(
                        capturedImage: image,
                        pageNumber: 1,
                        onRetake: {
                            // Return to camera
                            showingPreview = false
                            showingCamera = true
                        },
                        onAnalyze: {
                            // Start analysis (OCR + AI)
                            analyzedImage = capturedImage
                            showingPreview = false
                            
                            // In real implementation, this would:
                            // 1. Navigate to loading screen
                            // 2. Start OCR processing (Story 3.4)
                            // 3. Send to analysis API (Story 3.6)
                            // 4. Navigate to results screen (Story 4.1)
                        }
                    )
                }
            }
        }
    }
}

#Preview {
    CameraScanIntegrationExample()
}
