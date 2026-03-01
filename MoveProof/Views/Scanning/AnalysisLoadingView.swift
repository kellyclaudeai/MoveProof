import SwiftUI

/// Loading screen shown during OCR + AI analysis with progress steps and status messages
struct AnalysisLoadingView: View {
    @Bindable var viewModel: ScanViewModel
    
    // Story 4.8: Navigation for error handling
    @Environment(\.dismiss) private var dismiss
    var onRetryAnalysis: (() async -> Void)?
    
    // MARK: - Computed Progress States (Story 3.6)
    
    /// Step 1: OCR extraction state
    private var ocrStepState: AnalysisStepState {
        if viewModel.isProcessing && !viewModel.isAnalyzing {
            return .inProgress
        } else if viewModel.extractedText != nil || viewModel.isAnalyzing {
            return .complete
        } else {
            return .pending
        }
    }
    
    /// Step 2: AI analysis state
    private var analysisStepState: AnalysisStepState {
        if viewModel.isAnalyzing && viewModel.extractedText != nil {
            return .inProgress
        } else if !viewModel.flaggedClauses.isEmpty {
            return .complete
        } else {
            return .pending
        }
    }
    
    /// Step 3: Risk assessment state (completes with analysis)
    private var riskAssessmentStepState: AnalysisStepState {
        if !viewModel.flaggedClauses.isEmpty {
            return .complete
        } else {
            return .pending
        }
    }
    
    var body: some View {
        Group {
            // Story 4.8: Show error view if analysis failed
            if viewModel.analysisError != nil && !viewModel.isAnalyzing {
                AnalysisErrorView(
                    viewModel: viewModel,
                    onRetry: {
                        Task {
                            await handleRetry()
                        }
                    },
                    onCancel: {
                        // Return to scan preview screen
                        dismiss()
                    }
                )
            } else {
                // Show loading screen
                ZStack {
                    Color.white
                        .ignoresSafeArea()
                    
                    VStack(spacing: 0) {
                        Spacer()
                        
                        // Large circular progress spinner
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                            .scaleEffect(2.5) // Makes it ~60pt
                            .frame(height: 60)
                        
                        // Primary status text
                        Text("Analyzing your lease...")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.12)) // Gray 900
                            .padding(.top, 24)
                        
                        // Secondary status text
                        Text("This usually takes 3–5 seconds")
                            .font(.body)
                            .foregroundColor(Color(red: 0.62, green: 0.63, blue: 0.65)) // Gray 500
                            .padding(.top, 8)
                        
                        // Progress steps (Story 3.6: Dynamic progress tracking)
                        VStack(alignment: .leading, spacing: 16) {
                            // Step 1: OCR extraction
                            AnalysisStepView(
                                state: ocrStepState,
                                text: "Extracting text from image"
                            )
                            
                            // Step 2: AI analysis
                            AnalysisStepView(
                                state: analysisStepState,
                                text: "Analyzing clauses..."
                            )
                            
                            // Step 3: Risk assessment (completes with analysis)
                            AnalysisStepView(
                                state: riskAssessmentStepState,
                                text: "Generating risk assessment"
                            )
                        }
                        .padding(.top, 32)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                }
            }
        }
        // Story 3.6: Handle OCR errors (non-retryable)
        .alert("OCR Error", isPresented: .constant(viewModel.ocrError != nil && !viewModel.isProcessing)) {
            Button("OK") {
                viewModel.ocrError = nil
                dismiss()
            }
        } message: {
            if let error = viewModel.ocrError {
                Text(error.localizedDescription)
            }
        }
    }
    
    // MARK: - Story 4.8: Retry Handler
    
    /// Handle retry action - calls the retry callback or retries analysis
    private func handleRetry() async {
        if let onRetryAnalysis = onRetryAnalysis {
            await onRetryAnalysis()
        } else {
            // Fallback: use viewModel's retry method
            do {
                _ = try await viewModel.retryAnalysis()
            } catch {
                // Error will be captured in viewModel.analysisError
                // UI will update automatically
            }
        }
    }
    
    /// Check if any error occurred
    private var hasError: Bool {
        viewModel.ocrError != nil || viewModel.analysisError != nil
    }
}

// MARK: - Analysis Step View

/// Represents a single step in the analysis process
struct AnalysisStepView: View {
    let state: AnalysisStepState
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            // Step icon/indicator
            Group {
                switch state {
                case .complete:
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.system(size: 20))
                case .inProgress:
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                        .frame(width: 16, height: 16)
                case .pending:
                    Image(systemName: "circle")
                        .foregroundColor(Color(red: 0.82, green: 0.82, blue: 0.84)) // Gray 300
                        .font(.system(size: 20))
                }
            }
            .frame(width: 20, height: 20)
            
            // Step text
            Text(text)
                .font(.body)
                .fontWeight(state == .inProgress ? .semibold : .regular)
                .foregroundColor(stepTextColor)
        }
    }
    
    private var stepTextColor: Color {
        switch state {
        case .complete:
            return Color(red: 0.33, green: 0.35, blue: 0.38) // Gray 700
        case .inProgress:
            return Color(red: 0.11, green: 0.11, blue: 0.12) // Gray 900
        case .pending:
            return Color(red: 0.73, green: 0.74, blue: 0.76) // Gray 400
        }
    }
}

// MARK: - Analysis Step State

enum AnalysisStepState {
    case complete
    case inProgress
    case pending
}

// MARK: - Preview

#Preview {
    AnalysisLoadingView(viewModel: ScanViewModel())
}
