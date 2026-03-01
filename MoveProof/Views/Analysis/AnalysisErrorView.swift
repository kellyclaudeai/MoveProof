import SwiftUI
import Network

/// Error view shown when analysis fails with retry and network status options
/// Story 4.8: Network Error Handling & Retry
struct AnalysisErrorView: View {
    @Bindable var viewModel: ScanViewModel
    let onRetry: () -> Void
    let onCancel: () -> Void
    
    @State private var isConnected: Bool = true
    private let monitor = NWPathMonitor()
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                
                // Error icon
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.red)
                    .padding(.bottom, 24)
                
                // Error title
                Text("Analysis Failed")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.12)) // Gray 900
                    .padding(.bottom, 8)
                
                // Error message
                Text(errorMessage)
                    .font(.body)
                    .foregroundColor(Color(red: 0.62, green: 0.63, blue: 0.65)) // Gray 500
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 8)
                
                // Network status indicator
                if !isConnected {
                    HStack(spacing: 8) {
                        Image(systemName: "wifi.slash")
                            .font(.system(size: 16))
                        Text("No internet connection")
                            .font(.callout)
                    }
                    .foregroundColor(.orange)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.orange.opacity(0.1))
                    )
                    .padding(.bottom, 24)
                } else {
                    Spacer()
                        .frame(height: 24)
                }
                
                // Retry count indicator (if retries have been attempted)
                if viewModel.retryCount > 0 {
                    Text("Attempt \(viewModel.retryCount) of \(3)")
                        .font(.caption)
                        .foregroundColor(Color(red: 0.62, green: 0.63, blue: 0.65)) // Gray 500
                        .padding(.bottom, 16)
                }
                
                // Action buttons
                VStack(spacing: 12) {
                    // Try Again button (or Contact Support if limit reached)
                    if viewModel.hasReachedRetryLimit {
                        // Contact Support button
                        Button(action: {
                            openContactSupport()
                        }) {
                            HStack {
                                Image(systemName: "envelope.fill")
                                Text("Contact Support")
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .font(.headline)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal, 24)
                    } else {
                        // Try Again button
                        Button(action: onRetry) {
                            HStack {
                                Image(systemName: "arrow.clockwise")
                                Text("Try Again")
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .font(.headline)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    // Cancel button
                    Button(action: onCancel) {
                        Text("Cancel")
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color(red: 0.96, green: 0.96, blue: 0.97)) // Gray 100
                            .foregroundColor(Color(red: 0.33, green: 0.35, blue: 0.38)) // Gray 700
                            .font(.headline)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 24)
                }
                
                Spacer()
            }
            .padding(.horizontal, 24)
        }
        .onAppear {
            startNetworkMonitoring()
        }
        .onDisappear {
            stopNetworkMonitoring()
        }
    }
    
    // MARK: - Computed Properties
    
    /// Error message based on retry state and network connectivity
    private var errorMessage: String {
        if !isConnected {
            return "No internet connection. Connect to Wi-Fi or cellular and try again."
        } else if viewModel.hasReachedRetryLimit {
            return "We've tried multiple times but couldn't complete the analysis. Please contact support for assistance."
        } else {
            return "We couldn't analyze this page. Check your connection and try again."
        }
    }
    
    // MARK: - Network Monitoring
    
    /// Start monitoring network connectivity
    private func startNetworkMonitoring() {
        monitor.pathUpdateHandler = { path in
            DispatchQueue.main.async {
                isConnected = path.status == .satisfied
            }
        }
        let queue = DispatchQueue(label: "NetworkMonitor")
        monitor.start(queue: queue)
    }
    
    /// Stop monitoring network connectivity
    private func stopNetworkMonitoring() {
        monitor.cancel()
    }
    
    // MARK: - Actions
    
    /// Open contact support (mail compose or settings contact)
    private func openContactSupport() {
        // For MVP: Open Settings contact support
        // In production, this could open mail compose or in-app support
        if let url = URL(string: "mailto:support@moveproof.com?subject=Analysis%20Failed%20After%20Multiple%20Retries") {
            #if os(iOS)
            UIApplication.shared.open(url)
            #endif
        }
    }
}

// MARK: - Preview

#Preview("Network Error") {
    AnalysisErrorView(
        viewModel: {
            let vm = ScanViewModel()
            vm.analysisError = AnalysisError.networkFailure
            vm.retryCount = 1
            return vm
        }(),
        onRetry: {},
        onCancel: {}
    )
}

#Preview("Retry Limit Reached") {
    AnalysisErrorView(
        viewModel: {
            let vm = ScanViewModel()
            vm.analysisError = AnalysisError.networkFailure
            vm.retryCount = 3
            return vm
        }(),
        onRetry: {},
        onCancel: {}
    )
}
