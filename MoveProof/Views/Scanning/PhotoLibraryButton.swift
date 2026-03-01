import SwiftUI
import PhotosUI

/// Photo library picker for importing existing lease photos
/// Story 3.2: Photo library import as alternative to camera scanning
struct PhotoLibraryButton: View {
    @State private var showingPhotoPicker = false
    
    let onPhotoSelected: (UIImage) -> Void
    
    var body: some View {
        Button {
            showingPhotoPicker = true
        } label: {
            Label("Import from Photos", systemImage: "photo.on.rectangle")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.accentColor.opacity(0.8))
                .cornerRadius(12)
        }
        .accessibilityLabel("Import lease photo from library")
        .sheet(isPresented: $showingPhotoPicker) {
            PhotoPickerView(onPhotoSelected: handlePhotoSelected)
        }
    }
    
    private func handlePhotoSelected(_ image: UIImage) {
        onPhotoSelected(image)
        showingPhotoPicker = false
    }
}

// MARK: - PhotoPickerView (UIKit Bridge)

/// UIViewControllerRepresentable wrapper for PHPickerViewController
/// Filters for images only, returns selected photo as UIImage
struct PhotoPickerView: UIViewControllerRepresentable {
    let onPhotoSelected: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        
        // Filter: images only (no videos)
        configuration.filter = .images
        
        // Single photo selection only for MVP
        configuration.selectionLimit = 1
        
        // Prefer original images for better OCR accuracy
        configuration.preferredAssetRepresentationMode = .current
        
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {
        // No updates needed
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(
            onPhotoSelected: onPhotoSelected,
            dismiss: dismiss
        )
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let onPhotoSelected: (UIImage) -> Void
        let dismiss: DismissAction
        
        init(onPhotoSelected: @escaping (UIImage) -> Void, dismiss: DismissAction) {
            self.onPhotoSelected = onPhotoSelected
            self.dismiss = dismiss
        }
        
        // MARK: - PHPickerViewControllerDelegate
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            // User cancelled or no selection
            guard let result = results.first else {
                dismiss()
                return
            }
            
            // Load the selected image
            result.itemProvider.loadObject(ofClass: UIImage.self) { [weak self] object, error in
                guard let self = self else { return }
                
                DispatchQueue.main.async {
                    if let error = error {
                        print("Error loading photo: \(error.localizedDescription)")
                        self.dismiss()
                        return
                    }
                    
                    guard let image = object as? UIImage else {
                        print("Failed to convert object to UIImage")
                        self.dismiss()
                        return
                    }
                    
                    // Successfully loaded image, pass to OCR flow
                    self.onPhotoSelected(image)
                }
            }
        }
    }
}

// MARK: - Preview

#Preview("Photo Library Button") {
    VStack {
        PhotoLibraryButton { image in
            print("Selected photo: \(image.size)")
        }
        .padding()
    }
}
