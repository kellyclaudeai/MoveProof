import SwiftUI

struct ClauseResultsView: View {
    let flaggedClauses: [FlaggedClause]
    let extractedText: String
    
    @Environment(\.dismiss) private var dismiss
    @Environment(PaywallService.self) private var paywallService
    @State private var viewModel: ClauseResultsViewModel
    @State private var showingMoreMenu = false
    @State private var isSaved = false
    @State private var selectedClause: FlaggedClause?
    @State private var showingPaywall = false
    @State private var isGeneratingPDF = false
    @State private var showingSaveSheet = false
    @State private var showingSaveToast = false
    @State private var showingShareSheet = false
    @State private var pdfURLToShare: URL?
    @State private var showingPDFError = false
    
    init(flaggedClauses: [FlaggedClause], extractedText: String = "") {
        self.flaggedClauses = flaggedClauses
        self.extractedText = extractedText
        self._viewModel = State(initialValue: ClauseResultsViewModel(clauses: flaggedClauses))
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                // Main content
                ScrollView {
                    VStack(spacing: 20) {
                        // Risk Summary Card
                        riskSummaryCard
                            .padding(.horizontal, 16)
                            .padding(.top, 16)
                        
                        // Segmented control tabs
                        segmentedControl
                            .padding(.horizontal, 16)
                        
                        // Clause list
                        if viewModel.filteredClauses.isEmpty {
                            emptyStateView
                                .padding(.top, 40)
                        } else {
                            clauseList
                                .padding(.horizontal, 16)
                        }
                    }
                    .padding(.bottom, 100) // Space for action bar
                }
                
                // Bottom action bar
                actionBar
            }
            .navigationTitle("Scan Results")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .fontWeight(.semibold)
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingMoreMenu = true
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .confirmationDialog("Options", isPresented: $showingMoreMenu) {
                Button("Scan Another Page") {
                    // TODO: Navigate to camera scan
                }
                Button("Delete This Scan", role: .destructive) {
                    // TODO: Implement delete
                }
                Button("Cancel", role: .cancel) {}
            }
            .sheet(item: $selectedClause) { clause in
                ClauseDetailView(clause: clause)
            }
            .sheet(isPresented: $showingPaywall) {
                BlockingPaywallView()
                    .environment(paywallService)
            }
            .sheet(isPresented: $showingShareSheet) {
                if let pdfURL = pdfURLToShare {
                    ShareSheet(items: [pdfURL], onDismiss: {
                        showingShareSheet = false
                        pdfURLToShare = nil
                    })
                }
            }
            .alert("PDF Generation Failed", isPresented: $showingPDFError) {
                Button("Try Again") {
                    handleShareReport()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Failed to generate PDF report. Please try again.")
            }
            .sheet(isPresented: $showingSaveSheet) {
                SaveLeaseSheet(
                    extractedText: extractedText,
                    flaggedClauses: flaggedClauses,
                    onSaveComplete: {
                        isSaved = true
                        showingSaveToast = true
                        
                        // Hide toast after 2 seconds
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            showingSaveToast = false
                        }
                    }
                )
            }
            .overlay(alignment: .top) {
                // Success toast (Story 4.5)
                if showingSaveToast {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text("✓ Lease saved to My Leases")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(.systemBackground))
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                    )
                    .padding(.top, 60)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
        }
        .animation(.easeInOut, value: showingSaveToast)
    }
    
    // MARK: - Share Report Handler
    
    /// Handles Share Report button tap with Pro feature gate (Story 4.6, 7.7)
    private func handleShareReport() {
        // Check Pro status
        if !paywallService.isPro {
            // Free tier: Show paywall
            // Brief scale animation (Story 4.6 acceptance criteria)
            withAnimation(.easeInOut(duration: 0.1)) {
                // Haptic feedback (Story 4.6 acceptance criteria)
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
            }
            
            // Present paywall immediately
            showingPaywall = true
        } else {
            // Pro tier: Generate PDF and share
            Task {
                await generateAndSharePDF()
            }
        }
    }
    
    /// Generates PDF from current scan and presents share sheet (Story 7.6, 7.7)
    private func generateAndSharePDF() async {
        await MainActor.run {
            isGeneratingPDF = true
        }
        
        // Create a temporary lease for PDF generation
        // This represents the current scan that hasn't been saved yet
        let tempLease = Lease(address: "Lease Analysis")
        let tempScan = LeaseScan(extractedText: extractedText)
        tempScan.flaggedClauses = flaggedClauses
        tempLease.scans = [tempScan]
        
        // Generate PDF file URL (Story 7.6, 7.7)
        let pdfURL = await PDFExportService.generatePDFFileURL(for: tempLease)
        
        await MainActor.run {
            isGeneratingPDF = false
            
            if let pdfURL = pdfURL {
                // Store PDF URL and show share sheet (Story 7.7)
                pdfURLToShare = pdfURL
                showingShareSheet = true
            } else {
                // Show error
                showingPDFError = true
            }
        }
    }
    
    // MARK: - Risk Summary Card
    
    private var riskSummaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Headline
            Text("Risk Assessment")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(Color(.label)) // Gray 900
            
            // Risk counts (horizontal stack)
            HStack(spacing: 8) {
                if viewModel.highRiskCount > 0 {
                    RiskBadge(riskLevel: .high, size: .small)
                    Text("\(viewModel.highRiskCount) High")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                
                if viewModel.mediumRiskCount > 0 {
                    RiskBadge(riskLevel: .medium, size: .small)
                    Text("\(viewModel.mediumRiskCount) Medium")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                
                if viewModel.lowRiskCount > 0 {
                    RiskBadge(riskLevel: .low, size: .small)
                    Text("\(viewModel.lowRiskCount) Low")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            
            // Overall assessment
            if viewModel.highRiskCount > 0 || viewModel.mediumRiskCount > 0 {
                HStack(alignment: .top, spacing: 8) {
                    Text("⚠️")
                        .font(.body)
                    
                    Text("This lease has several clauses worth negotiating before signing.")
                        .font(.body)
                        .foregroundStyle(Color(.label).opacity(0.85)) // Gray 700
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.orange.opacity(0.1)) // Amber 50
                .cornerRadius(8)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground)) // White
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color(.systemGray5), lineWidth: 2)
        )
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
    }
    
    // MARK: - Segmented Control
    
    private var segmentedControl: some View {
        HStack(spacing: 8) {
            ForEach(ClauseResultsViewModel.RiskFilter.allCases) { filter in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        viewModel.selectedFilter = filter
                    }
                } label: {
                    Text(filter.rawValue)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(viewModel.selectedFilter == filter ? .white : Color(.label).opacity(0.7))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(
                            viewModel.selectedFilter == filter
                            ? Color.accentColor // Blue background
                            : Color(.systemGray6) // Gray 100 background
                        )
                        .cornerRadius(8)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Clause List
    
    private var clauseList: some View {
        VStack(spacing: 12) {
            ForEach(viewModel.filteredClauses) { clause in
                ClauseCard(clause: clause) {
                    selectedClause = clause
                }
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 60))
                .foregroundStyle(Color(.systemGray3))
            
            Text("No \(viewModel.selectedFilter.rawValue) clauses found")
                .font(.headline)
                .foregroundStyle(Color(.label))
            
            Text("Try selecting a different filter")
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
    
    // MARK: - Action Bar
    
    private var actionBar: some View {
        HStack(spacing: 8) {
            // Save button (Story 4.5)
            Button {
                showingSaveSheet = true
            } label: {
                HStack {
                    Image(systemName: isSaved ? "checkmark" : "folder")
                    Text(isSaved ? "Saved" : "Save")
                }
                .font(.headline)
                .foregroundStyle(isSaved ? .green : Color(.label))
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(isSaved ? Color.green.opacity(0.1) : Color(.systemGray6))
                .cornerRadius(12)
            }
            .disabled(isSaved)
            
            // Share Report button
            Button {
                handleShareReport()
            } label: {
                HStack {
                    // Show lock icon for free tier, share icon for Pro
                    Image(systemName: paywallService.isPro ? "square.and.arrow.up" : "lock")
                    
                    if isGeneratingPDF {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.white)
                    } else {
                        Text("Share Report")
                    }
                }
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.accentColor)
                .cornerRadius(12)
            }
            .disabled(isGeneratingPDF)
            .accessibilityLabel(paywallService.isPro ? "Share Report, exports PDF" : "Share Report, requires Pro upgrade")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            Color(.systemBackground)
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: -5)
        )
    }
}

// MARK: - Previews

#Preview("With Multiple Clauses") {
    ClauseResultsView(flaggedClauses: [
        .sampleHigh,
        .sampleHigh,
        .sampleHigh,
        .sampleMedium,
        .sampleMedium,
        .sampleMedium,
        .sampleMedium,
        .sampleMedium,
        .sampleLow,
        .sampleLow
    ])
}

#Preview("Alphabetical Sorting Test") {
    // This preview demonstrates alphabetical sorting within each risk level
    // Expected order: High (A, T, Z), Medium (B, L), Low (B, T)
    ClauseResultsView(flaggedClauses: [
        .sampleHighZ,      // High: "Zero-tolerance..."
        .sampleMedium,     // Medium: "Late fees..."
        .sampleLowB,       // Low: "Building quiet hours..."
        .sampleHighA,      // High: "Arbitrary fees..."
        .sampleMediumB,    // Medium: "Background checks..."
        .sampleHigh,       // High: "Tenant agrees..."
        .sampleLow         // Low: "Tenant must provide..."
    ])
}

#Preview("Empty State") {
    ClauseResultsView(flaggedClauses: [])
}

#Preview("Only High Risk") {
    ClauseResultsView(flaggedClauses: [
        .sampleHigh,
        .sampleHigh,
        .sampleHigh
    ])
}

#Preview("Only Low Risk") {
    ClauseResultsView(flaggedClauses: [
        .sampleLow,
        .sampleLow
    ])
}
