import SwiftUI
import VisionKit
import AVFoundation

/// Camera scan view with document edge detection
/// Story 3.1: Full-screen camera interface using VNDocumentCameraViewController
struct CameraScanView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showingScanner = true
    @State private var showingPermissionAlert = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    
    let onScanComplete: (UIImage) -> Void
    
    var body: some View {
        ZStack {
            if showingScanner {
                DocumentCameraView(
                    onScanComplete: handleScanComplete,
                    onCancel: handleCancel,
                    onError: handleError
                )
                .ignoresSafeArea()
            } else {
                // Fallback for simulator or unavailable camera
                CameraUnavailableView(onClose: handleCancel)
            }
        }
        .alert("Camera Access Required", isPresented: $showingPermissionAlert) {
            Button("Open Settings") {
                if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsURL)
                }
            }
            .accessibilityLabel("Open Settings to enable camera access")
            .accessibilityHint("Opens Settings app to enable camera permission for MoveProof")
            
            Button("Cancel", role: .cancel) {
                handleCancel()
            }
            .accessibilityLabel("Cancel and return to previous screen")
        } message: {
            Text("MoveProof needs camera access to scan lease pages. Please enable in Settings > MoveProof > Camera.")
        }
        .alert("Camera Error", isPresented: $showingErrorAlert) {
            Button("OK", role: .cancel) {
                handleCancel()
            }
            .accessibilityLabel("Dismiss error and return")
        } message: {
            Text(errorMessage)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Camera error: \(errorMessage)")
        .onAppear {
            checkCameraPermission()
        }
    }
    
    // MARK: - Camera Permission
    
    private func checkCameraPermission() {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        
        switch status {
        case .authorized:
            // Already authorized, scanner will show
            break
        case .notDetermined:
            // Request permission
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if !granted {
                        showingPermissionAlert = true
                        showingScanner = false
                        // VoiceOver announcement
                        UIAccessibility.post(notification: .announcement, 
                                           argument: "Camera access denied. Please enable camera access in Settings to scan lease pages.")
                    }
                }
            }
        case .denied, .restricted:
            // Show permission alert
            showingPermissionAlert = true
            showingScanner = false
            // VoiceOver announcement for denied/restricted permission
            UIAccessibility.post(notification: .announcement, 
                               argument: "Camera access is required to scan lease pages. Please enable camera access in Settings app under MoveProof, Camera.")
        @unknown default:
            showingScanner = false
        }
    }
    
    // MARK: - Handlers
    
    private func handleScanComplete(_ image: UIImage) {
        onScanComplete(image)
    }
    
    private func handleCancel() {
        dismiss()
    }
    
    private func handleError(_ error: Error) {
        errorMessage = "Camera unavailable: \(error.localizedDescription)"
        showingErrorAlert = true
    }
}

// MARK: - DocumentCameraView (UIKit Bridge)

struct DocumentCameraView: UIViewControllerRepresentable {
    let onScanComplete: (UIImage) -> Void
    let onCancel: () -> Void
    let onError: (Error) -> Void
    
    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let controller = VNDocumentCameraViewController()
        controller.delegate = context.coordinator
        return controller
    }
    
    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {
        // No updates needed
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(
            onScanComplete: onScanComplete,
            onCancel: onCancel,
            onError: onError
        )
    }
    
    class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let onScanComplete: (UIImage) -> Void
        let onCancel: () -> Void
        let onError: (Error) -> Void
        
        init(onScanComplete: @escaping (UIImage) -> Void,
             onCancel: @escaping () -> Void,
             onError: @escaping (Error) -> Void) {
            self.onScanComplete = onScanComplete
            self.onCancel = onCancel
            self.onError = onError
        }
        
        // MARK: - VNDocumentCameraViewControllerDelegate
        
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            guard scan.pageCount > 0 else {
                onCancel()
                return
            }
            
            // Get the first scanned page
            let image = scan.imageOfPage(at: 0)
            onScanComplete(image)
        }
        
        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            onCancel()
        }
        
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
            onError(error)
        }
    }
}

// MARK: - Camera Unavailable View

struct CameraUnavailableView: View {
    let onClose: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // Icon
            Image(systemName: "camera.slash")
                .font(.system(size: 80))
                .foregroundStyle(.gray.opacity(0.3))
                .accessibilityLabel("Camera unavailable icon")
            
            // Message
            VStack(spacing: 8) {
                Text("Camera Not Available")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                
                Text("Camera is not available on this device. Use 'Import from Photos' to scan existing lease images.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Camera not available on this device. Use Import from Photos to scan existing lease images")
            
            Spacer()
            
            // Close button
            Button(action: onClose) {
                Text("Close")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.accentColor)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 32)
            .accessibilityLabel("Close and return to previous screen")
            .accessibilityHint("Dismisses camera unavailable view")
        }
        .background(Color(.systemBackground))
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Preview

#Preview("Camera Scanner") {
    CameraScanView { image in
        print("Scanned image: \(image.size)")
    }
}

#Preview("Camera Unavailable") {
    CameraUnavailableView {
        print("Close tapped")
    }
}
