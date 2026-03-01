import SwiftUI

/// OCR Processing Loading Screen
/// Shows loading UI while OCR extracts text from image
/// Story 3.5 - Non-dismissible loading view with progress steps
struct OCRLoadingView: View {
    @Bindable var viewModel: ScanViewModel
    
    var body: some View {
        ZStack {
            // White background
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                
                // Large circular progress spinner (60pt, blue tint)
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                    .scaleEffect(2.5) // Makes it ~60pt
                    .frame(height: 60)
                
                // Primary status text: "Analyzing your lease..."
                Text("Analyzing your lease...")
                    .font(.title2) // 22pt bold
                    .fontWeight(.bold)
                    .foregroundColor(Color(UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 1.0))) // Gray 900
                    .padding(.top, 24) // 24pt spacing below spinner
                
                // Secondary status text: "This usually takes 3–5 seconds"
                Text("This usually takes 3–5 seconds")
                    .font(.body) // 17pt regular
                    .foregroundColor(Color(UIColor(red: 0.62, green: 0.63, blue: 0.65, alpha: 1.0))) // Gray 500
                    .padding(.top, 8) // 8pt spacing below primary text
                
                // Progress steps (vertical stack, 32pt below text)
                VStack(alignment: .leading, spacing: 16) {
                    // Step 1: Extracting text from image
                    OCRProcessingStep(
                        state: viewModel.isProcessing ? .inProgress : .complete,
                        text: "Extracting text from image"
                    )
                    
                    // Step 2: Analyzing clauses
                    OCRProcessingStep(
                        state: viewModel.isProcessing ? .pending : .inProgress,
                        text: "Analyzing clauses..."
                    )
                    
                    // Step 3: Generating risk assessment
                    OCRProcessingStep(
                        state: .pending,
                        text: "Generating risk assessment"
                    )
                }
                .padding(.top, 32) // 32pt below text
                
                Spacer()
            }
            .padding(.horizontal, 24)
        }
        // Error handling for OCR failures
        .alert("OCR Failed", isPresented: .constant(viewModel.ocrError != nil)) {
            Button("OK") {
                // Dismiss and return to previous screen
                // Navigation handled by parent view
            }
        } message: {
            if let error = viewModel.ocrError {
                Text("We couldn't extract text from this image. Try retaking the photo with better lighting.")
            }
        }
    }
}

// MARK: - OCR Processing Step View

/// Individual step in the OCR processing flow
/// Displays icon/spinner and text with appropriate styling based on state
struct OCRProcessingStep: View {
    let state: OCRStepState
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            // Step icon/indicator
            stepIndicator
                .frame(width: 20, height: 20)
            
            // Step text
            Text(text)
                .font(.body)
                .fontWeight(state == .inProgress ? .semibold : .regular)
                .foregroundColor(textColor)
        }
    }
    
    // Step indicator based on state
    @ViewBuilder
    private var stepIndicator: some View {
        switch state {
        case .complete:
            // Complete: checkmark.circle.fill (green, 20pt)
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.system(size: 20))
            
        case .inProgress:
            // In progress: ProgressView() (blue, 16pt)
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                .scaleEffect(0.8) // 16pt effective size
            
        case .pending:
            // Pending: circle (gray 300, 20pt)
            Image(systemName: "circle")
                .foregroundColor(Color(UIColor(red: 0.82, green: 0.82, blue: 0.84, alpha: 1.0))) // Gray 300
                .font(.system(size: 20))
        }
    }
    
    // Text color based on state
    private var textColor: Color {
        switch state {
        case .complete:
            // Gray 700
            return Color(UIColor(red: 0.33, green: 0.35, blue: 0.38, alpha: 1.0))
        case .inProgress:
            // Gray 900, semibold
            return Color(UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 1.0))
        case .pending:
            // Gray 400
            return Color(UIColor(red: 0.73, green: 0.74, blue: 0.76, alpha: 1.0))
        }
    }
}

// MARK: - OCR Step State

/// State of an individual processing step
enum OCRStepState {
    case complete      // ✅ Green checkmark
    case inProgress    // 🔄 Blue spinner
    case pending       // ⚪ Gray circle
}

// MARK: - Preview

#Preview {
    OCRLoadingView(viewModel: ScanViewModel())
}
