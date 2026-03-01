import SwiftUI

/// Coordinates the complete scan flow: Preview → Analysis → Results
/// Story 3.6: OCR + Analysis Combined Flow
struct ScanFlowCoordinator: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = ScanViewModel()
    
    let capturedImage: UIImage
    let pageNumber: Int
    
    @State private var flowState: FlowState = .preview
    
    var body: some View {
        Group {
            switch flowState {
            case .preview:
                ScanPreviewView(
                    capturedImage: capturedImage,
                    pageNumber: pageNumber,
                    onRetake: {
                        dismiss()
                    },
                    onAnalyze: {
                        startAnalysis()
                    }
                )
                
            case .analyzing:
                // Story 4.8: Pass retry handler to AnalysisLoadingView
                AnalysisLoadingView(
                    viewModel: viewModel,
                    onRetryAnalysis: {
                        await retryAnalysis()
                    }
                )
                
            case .results:
                // Story 3.6: Navigate to results screen with clauses
                // Story 4.5: Use actual ClauseResultsView with extracted text
                ClauseResultsView(
                    flaggedClauses: viewModel.flaggedClauses,
                    extractedText: viewModel.extractedText ?? ""
                )
            }
        }
    }
    
    // MARK: - Flow Control
    
    private func startAnalysis() {
        flowState = .analyzing
        
        Task {
            do {
                // Story 3.6: Execute combined OCR + AI analysis flow
                let clauses = try await viewModel.scanAndAnalyze(image: capturedImage)
                
                // Success: Navigate to results
                await MainActor.run {
                    flowState = .results
                }
                
            } catch let error as ScanError {
                // OCR-specific errors - these are non-retryable
                // Error will be shown by AnalysisLoadingView's alert
                await MainActor.run {
                    // Stay on analyzing screen to show OCR error
                }
                
            } catch let error as AnalysisError {
                // Analysis-specific errors - Story 4.8: Show retry UI
                // Error will be shown by AnalysisErrorView embedded in AnalysisLoadingView
                await MainActor.run {
                    // Stay on analyzing screen to show error view
                }
                
            } catch {
                // Unexpected errors
                await MainActor.run {
                    viewModel.analysisError = error
                    // Stay on analyzing screen to show error view
                }
            }
        }
    }
    
    // MARK: - Story 4.8: Retry Logic
    
    /// Retry analysis after a failure (without re-doing OCR)
    private func retryAnalysis() async {
        // Ensure we stay in analyzing state during retry
        await MainActor.run {
            flowState = .analyzing
        }
        
        do {
            // Story 4.8: Retry with existing extracted text
            let clauses = try await viewModel.retryAnalysis()
            
            // Success: Navigate to results
            await MainActor.run {
                flowState = .results
            }
            
        } catch {
            // Error will be captured in viewModel.analysisError
            // AnalysisErrorView will update automatically to show retry count
            // and "Contact Support" button if max retries reached
        }
    }
}

// MARK: - Flow State

private enum FlowState {
    case preview
    case analyzing
    case results
}

// MARK: - Placeholder Results View

/// Temporary placeholder for ClauseResultsView (Story 4.1)
/// This will be replaced by the actual ClauseResultsView implementation
private struct ClauseResultsPlaceholder: View {
    let clauses: [FlaggedClause]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Analysis Complete!")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Found \(clauses.count) flagged clauses")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                
                Section("Flagged Clauses") {
                    ForEach(clauses) { clause in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: clause.riskLevel.icon)
                                    .foregroundStyle(clause.riskLevel.color)
                                Text(clause.riskLevel.label)
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(clause.riskLevel.color.opacity(0.1))
                                    .clipShape(Capsule())
                            }
                            
                            Text(clause.summary)
                                .font(.body)
                            
                            Text(clause.originalText)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Scan Results")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Preview

#Preview("Scan Flow - Preview State") {
    let renderer = UIGraphicsImageRenderer(size: CGSize(width: 400, height: 600))
    let sampleImage = renderer.image { context in
        UIColor.systemGray5.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 400, height: 600))
    }
    
    return ScanFlowCoordinator(
        capturedImage: sampleImage,
        pageNumber: 1
    )
}

#Preview("Results - With Clauses") {
    ClauseResultsPlaceholder(clauses: [
        .sampleHigh,
        .sampleMedium,
        .sampleLow
    ])
}
