import SwiftUI

/// Scan options view presenting both camera and photo library import
/// Story 3.2: Integration of camera scan and photo library import
/// Story 6.2: Free Tier Limit Enforcement (Blocking Paywall)
struct ScanOptionsView: View {
    @Environment(ScanCountService.self) private var scanCountService
    @Environment(PaywallService.self) private var paywallService
    
    @State private var showingCamera = false
    @State private var showingPhotoLibrary = false
    @State private var showingBlockingPaywall = false
    @State private var scannedImage: UIImage?
    @State private var scanSource: ScanSource?
    
    enum ScanSource {
        case camera
        case photoLibrary
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                if let image = scannedImage {
                    // Show scanned image
                    VStack(spacing: 16) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 300)
                            .cornerRadius(12)
                            .shadow(radius: 4)
                        
                        Text("Image loaded successfully!")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        
                        if let source = scanSource {
                            Text("Source: \(source == .camera ? "Camera" : "Photo Library")")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                        
                        // Reset button for demo
                        Button("Scan Another") {
                            scannedImage = nil
                            scanSource = nil
                        }
                        .font(.subheadline)
                        .foregroundStyle(.blue)
                    }
                } else {
                    // Empty state
                    Spacer()
                    
                    VStack(spacing: 16) {
                        Image(systemName: "doc.text.viewfinder")
                            .font(.system(size: 80))
                            .foregroundStyle(.blue)
                        
                        Text("Scan Your Lease")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Choose to scan with camera or import from your photo library")
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    
                    Spacer()
                    
                    // Scan options buttons
                    VStack(spacing: 12) {
                        // Primary: Camera scan
                        Button {
                            // Story 6.2: Check scan limit before opening camera
                            checkLimitAndOpenCamera()
                        } label: {
                            Label("Scan with Camera", systemImage: "camera")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color.accentColor)
                                .cornerRadius(12)
                        }
                        .accessibilityLabel("Scan lease with camera")
                        
                        // Secondary: Photo library
                        Button {
                            // Story 6.2: Check scan limit before opening photo library
                            checkLimitAndOpenPhotoLibrary()
                        } label: {
                            Label("Import from Photos", systemImage: "photo.on.rectangle")
                                .font(.headline)
                                .foregroundStyle(Color.accentColor)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color.accentColor.opacity(0.1))
                                .cornerRadius(12)
                        }
                        .accessibilityLabel("Import lease photo from library")
                    }
                    .padding(.horizontal, 32)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Scan Lease")
            .fullScreenCover(isPresented: $showingCamera) {
                CameraScanView { image in
                    // Handle camera scanned image
                    scannedImage = image
                    scanSource = .camera
                    showingCamera = false
                    
                    // In real implementation, this would:
                    // 1. Navigate to scan preview screen
                    // 2. Start OCR processing
                    // 3. Send to analysis API
                }
            }
            .sheet(isPresented: $showingPhotoLibrary) {
                PhotoPickerView { image in
                    // Handle photo library selected image
                    scannedImage = image
                    scanSource = .photoLibrary
                    showingPhotoLibrary = false
                    
                    // Same OCR flow as camera:
                    // 1. Navigate to scan preview screen
                    // 2. Start OCR processing
                    // 3. Send to analysis API
                }
            }
            // Story 6.2: Non-dismissible paywall when scan limit reached
            .fullScreenCover(isPresented: $showingBlockingPaywall) {
                BlockingPaywallView()
                    .environment(paywallService)
            }
        }
    }
    
    // MARK: - Story 6.2: Free Tier Limit Enforcement
    
    /// Check scan limit before opening camera
    /// Pro users bypass limit check entirely (Story 6.2 acceptance criteria)
    private func checkLimitAndOpenCamera() {
        // Pro users bypass limit check entirely (Story 6.2)
        if paywallService.isPro {
            showingCamera = true
            return
        }
        
        // Free tier: Check if limit reached
        if scanCountService.hasReachedLimit {
            // Show non-dismissible blocking paywall (Story 6.2)
            showingBlockingPaywall = true
        } else {
            // Under limit: Open camera normally
            showingCamera = true
        }
    }
    
    /// Check scan limit before opening photo library
    /// Pro users bypass limit check entirely (Story 6.2 acceptance criteria)
    private func checkLimitAndOpenPhotoLibrary() {
        // Pro users bypass limit check entirely (Story 6.2)
        if paywallService.isPro {
            showingPhotoLibrary = true
            return
        }
        
        // Free tier: Check if limit reached
        if scanCountService.hasReachedLimit {
            // Show non-dismissible blocking paywall (Story 6.2)
            showingBlockingPaywall = true
        } else {
            // Under limit: Open photo library normally
            showingPhotoLibrary = true
        }
    }
}

#Preview {
    ScanOptionsView()
}
