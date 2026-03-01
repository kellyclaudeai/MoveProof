import SwiftUI

/// Scan Preview & Confirmation Screen
/// Story 3.3: Show captured image with retake/confirm options before OCR processing
struct ScanPreviewView: View {
    @Environment(\.dismiss) private var dismiss
    
    let capturedImage: UIImage
    let pageNumber: Int
    let onRetake: () -> Void
    let onAnalyze: () -> Void
    
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    
    var body: some View {
        ZStack {
            // Black background
            Color.black
                .ignoresSafeArea()
            
            // Image preview with zoom/pan
            GeometryReader { geometry in
                Image(uiImage: capturedImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .scaleEffect(scale)
                    .offset(offset)
                    .gesture(
                        MagnificationGesture()
                            .onChanged { value in
                                let delta = value / lastScale
                                lastScale = value
                                scale *= delta
                                // Limit scale between 1x and 4x
                                scale = min(max(scale, 1.0), 4.0)
                            }
                            .onEnded { _ in
                                lastScale = 1.0
                                // Reset to normal if zoomed out below 1x
                                if scale < 1.0 {
                                    withAnimation(.spring()) {
                                        scale = 1.0
                                        offset = .zero
                                        lastOffset = .zero
                                    }
                                }
                            }
                    )
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                // Only allow panning when zoomed
                                guard scale > 1.0 else { return }
                                offset = CGSize(
                                    width: lastOffset.width + value.translation.width,
                                    height: lastOffset.height + value.translation.height
                                )
                            }
                            .onEnded { _ in
                                lastOffset = offset
                            }
                    )
            }
            
            // Top bar overlay
            VStack {
                HStack {
                    // Close/Cancel button
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.black.opacity(0.4))
                            .clipShape(Circle())
                    }
                    .accessibilityLabel("Cancel and discard photo")
                    
                    Spacer()
                    
                    // Page number
                    Text("Page \(pageNumber)")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.4))
                        .clipShape(Capsule())
                    
                    Spacer()
                    
                    // Spacer for balance (same width as close button)
                    Color.clear
                        .frame(width: 44, height: 44)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                Spacer()
            }
            
            // Bottom action bar
            VStack {
                Spacer()
                
                HStack(spacing: 4) {
                    // Retake button (50% width, leading)
                    Button(action: {
                        onRetake()
                    }) {
                        VStack(spacing: 6) {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 24, weight: .regular))
                            Text("Retake")
                                .font(.callout)
                                .fontWeight(.medium)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 80)
                        .background(Color.black.opacity(0.8))
                    }
                    .accessibilityLabel("Retake photo")
                    
                    // Analyze Lease button (50% width, trailing)
                    Button(action: {
                        onAnalyze()
                    }) {
                        VStack(spacing: 6) {
                            Image(systemName: "checkmark")
                                .font(.system(size: 24, weight: .semibold))
                            Text("Analyze Lease")
                                .font(.callout)
                                .fontWeight(.semibold)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 80)
                        .background(Color.accentColor)
                    }
                    .accessibilityLabel("Analyze lease, starts text extraction")
                }
                .frame(height: 80)
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }
}

// MARK: - Preview

#Preview("Scan Preview") {
    // Create a sample image for preview
    let renderer = UIGraphicsImageRenderer(size: CGSize(width: 400, height: 600))
    let sampleImage = renderer.image { context in
        UIColor.systemGray5.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 400, height: 600))
        
        // Draw some sample text
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center
        
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 18, weight: .medium),
            .foregroundColor: UIColor.label,
            .paragraphStyle: paragraphStyle
        ]
        
        let text = "Sample Lease Document\n\nThis is a preview of your scanned page."
        text.draw(with: CGRect(x: 20, y: 250, width: 360, height: 200),
                  options: .usesLineFragmentOrigin,
                  attributes: attrs,
                  context: nil)
    }
    
    return ScanPreviewView(
        capturedImage: sampleImage,
        pageNumber: 1,
        onRetake: {
            print("Retake tapped")
        },
        onAnalyze: {
            print("Analyze tapped")
        }
    )
}

#Preview("Scan Preview - Dark") {
    let renderer = UIGraphicsImageRenderer(size: CGSize(width: 400, height: 600))
    let sampleImage = renderer.image { context in
        UIColor.systemGray2.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 400, height: 600))
    }
    
    return ScanPreviewView(
        capturedImage: sampleImage,
        pageNumber: 2,
        onRetake: {},
        onAnalyze: {}
    )
    .preferredColorScheme(.dark)
}
