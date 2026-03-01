import SwiftUI
import UIKit

/// SwiftUI wrapper for UIActivityViewController (native iOS share sheet)
/// Story 7.7 - Share Sheet Integration
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    let onDismiss: () -> Void
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
        
        // Set completion handler
        controller.completionWithItemsHandler = { _, completed, _, _ in
            if completed {
                // Haptic feedback on successful share (Story 7.7 acceptance criteria)
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
            }
            onDismiss()
        }
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No updates needed
    }
}
