import SwiftUI

struct LeaseDetailView: View {
    let lease: Lease
    @Environment(PaywallService.self) private var paywallService
    @State private var selectedClause: FlaggedClause?
    @State private var showShareSheet = false
    @State private var showingPaywall = false
    @State private var isGeneratingPDF = false
    @State private var pdfURLToShare: URL?
    @State private var showingPDFError = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Lease Info Card (top of scroll view)
                leaseInfoCard
                
                // Section header: "Flagged Clauses"
                Text("Flagged Clauses")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(Color(.label)) // Gray 900
                    .padding(.horizontal, 16)
                
                // Clause list (scrollable)
                clauseList
            }
            .padding(.top, 16)
            .padding(.bottom, 100) // Space for fixed bottom action bar
        }
        .navigationTitle(lease.address)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                shareButton
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomActionBar
        }
        .sheet(item: $selectedClause) { clause in
            ClauseDetailView(clause: clause)
        }
        .sheet(isPresented: $showingPaywall) {
            BlockingPaywallView()
                .environment(paywallService)
        }
        .sheet(isPresented: $showShareSheet) {
            if let pdfURL = pdfURLToShare {
                ShareSheet(items: [pdfURL], onDismiss: {
                    showShareSheet = false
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
    }
    
    // MARK: - Share Report Handler
    
    /// Handles Share Report button tap with Pro feature gate (Story 4.6, 7.7)
    private func handleShareReport() {
        // Check Pro status
        if !paywallService.isPro {
            // Free tier: Show paywall
            // Brief scale animation and haptic feedback
            withAnimation(.easeInOut(duration: 0.1)) {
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
    
    /// Generates PDF and presents share sheet (Story 7.6, 7.7)
    private func generateAndSharePDF() async {
        await MainActor.run {
            isGeneratingPDF = true
        }
        
        // Generate PDF file URL (Story 7.6, 7.7)
        let pdfURL = await PDFExportService.generatePDFFileURL(for: lease)
        
        await MainActor.run {
            isGeneratingPDF = false
            
            if let pdfURL = pdfURL {
                // Store PDF URL and show share sheet (Story 7.7)
                pdfURLToShare = pdfURL
                showShareSheet = true
            } else {
                // Show error
                showingPDFError = true
            }
        }
    }
    
    // MARK: - Lease Info Card
    
    private var leaseInfoCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Address
            Text(lease.address)
                .font(.title2) // 22pt bold
                .fontWeight(.bold)
                .foregroundStyle(Color(.label)) // Gray 900
                .fixedSize(horizontal: false, vertical: true)
            
            // Metadata (8pt below address)
            VStack(alignment: .leading, spacing: 8) {
                // Scanned date
                HStack(spacing: 8) {
                    Image(systemName: "calendar")
                        .font(.system(size: 16))
                        .foregroundStyle(Color(.secondaryLabel)) // Gray 600
                    
                    Text("Scanned \(formattedDate)")
                        .font(.callout)
                        .foregroundStyle(Color(.secondaryLabel)) // Gray 600
                }
                
                // Pages scanned
                HStack(spacing: 8) {
                    Image(systemName: "doc.text")
                        .font(.system(size: 16))
                        .foregroundStyle(Color(.secondaryLabel)) // Gray 600
                    
                    Text("\(lease.scans.count) \(lease.scans.count == 1 ? "page" : "pages") scanned")
                        .font(.callout)
                        .foregroundStyle(Color(.secondaryLabel)) // Gray 600
                }
            }
            
            // Risk summary (16pt below metadata)
            if !riskCounts.isEmpty {
                HStack(spacing: 12) {
                    ForEach(Array(riskCounts.keys.sorted(by: { $0.rawValue < $1.rawValue })), id: \.self) { riskLevel in
                        if let count = riskCounts[riskLevel], count > 0 {
                            RiskBadge(riskLevel: riskLevel, size: .small)
                            
                            Text("\(count)")
                                .font(.footnote)
                                .fontWeight(.semibold)
                                .foregroundStyle(Color(.label))
                        }
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground)) // White background
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color(.systemGray4), lineWidth: 2) // 2pt gray border
        )
        .cornerRadius(16)
        .padding(.horizontal, 16)
    }
    
    // MARK: - Clause List
    
    private var clauseList: some View {
        VStack(spacing: 12) {
            if allFlaggedClauses.isEmpty {
                // Empty state
                emptyClauseState
            } else {
                // Clause cards
                ForEach(sortedClauses) { clause in
                    ClauseCard(clause: clause) {
                        selectedClause = clause
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
    }
    
    // MARK: - Empty Clause State
    
    private var emptyClauseState: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 60))
                .foregroundStyle(.green)
            
            Text("No Flagged Clauses")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(Color(.label))
            
            Text("All scanned pages look standard")
                .font(.body)
                .foregroundStyle(Color(.secondaryLabel))
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 40)
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Share Button
    
    private var shareButton: some View {
        Button {
            handleShareReport()
        } label: {
            if isGeneratingPDF {
                ProgressView()
                    .progressViewStyle(.circular)
            } else {
                Image(systemName: paywallService.isPro ? "square.and.arrow.up" : "lock")
                    .font(.system(size: 18))
            }
        }
        .disabled(isGeneratingPDF)
        .accessibilityLabel(paywallService.isPro ? "Share Report, exports PDF" : "Share Report, requires Pro upgrade")
    }
    
    // MARK: - Bottom Action Bar
    
    private var bottomActionBar: some View {
        VStack(spacing: 0) {
            Divider()
            
            HStack(spacing: 0) {
                Button {
                    handleShareReport()
                } label: {
                    HStack(spacing: 8) {
                        // Show lock icon for free tier, share icon for Pro
                        Image(systemName: paywallService.isPro ? "square.and.arrow.up" : "lock")
                            .font(.system(size: 18))
                        
                        if isGeneratingPDF {
                            ProgressView()
                                .progressViewStyle(.circular)
                                .tint(.white)
                        } else {
                            Text("Share Report")
                                .font(.headline)
                        }
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.accentColor) // Blue 600
                    .cornerRadius(12)
                }
                .disabled(isGeneratingPDF)
                .buttonStyle(.plain)
                .accessibilityLabel(paywallService.isPro ? "Share Report, exports PDF" : "Share Report, requires Pro upgrade")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.systemBackground))
        }
    }
    
    // MARK: - Helper Properties
    
    /// Formatted date string (e.g., "Feb 28, 2026")
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: lease.createdAt)
    }
    
    /// Flatten all clauses from all scans
    private var allFlaggedClauses: [FlaggedClause] {
        lease.scans.flatMap { $0.flaggedClauses }
    }
    
    /// Sort clauses by risk level (High → Medium → Low)
    private var sortedClauses: [FlaggedClause] {
        allFlaggedClauses.sorted { lhs, rhs in
            // Sort by risk level first
            let lhsRank = riskRank(lhs.riskLevel)
            let rhsRank = riskRank(rhs.riskLevel)
            
            if lhsRank != rhsRank {
                return lhsRank < rhsRank
            }
            
            // If same risk level, sort alphabetically by title
            return lhs.title < rhs.title
        }
    }
    
    /// Risk level rank for sorting (lower = higher priority)
    private func riskRank(_ level: FlaggedClause.RiskLevel) -> Int {
        switch level {
        case .high: return 0
        case .medium: return 1
        case .low: return 2
        }
    }
    
    /// Count clauses by risk level for summary
    private var riskCounts: [FlaggedClause.RiskLevel: Int] {
        var counts: [FlaggedClause.RiskLevel: Int] = [:]
        
        for clause in allFlaggedClauses {
            counts[clause.riskLevel, default: 0] += 1
        }
        
        return counts
    }
}

// MARK: - Previews

#Preview("Lease with Multiple Clauses") {
    NavigationStack {
        LeaseDetailView(lease: {
            let lease = Lease(address: "123 Main St Apt 4B")
            
            // Create sample scans with clauses
            let scan1 = LeaseScan(extractedText: "Sample text", pageNumber: 1)
            scan1.flaggedClauses = [
                .sampleHigh,
                .sampleMedium,
                .sampleLow
            ]
            
            let scan2 = LeaseScan(extractedText: "More text", pageNumber: 2)
            scan2.flaggedClauses = [
                .sampleHighA,
                .sampleMediumB
            ]
            
            lease.scans = [scan1, scan2]
            
            return lease
        }())
    }
}

#Preview("Lease with Single Page") {
    NavigationStack {
        LeaseDetailView(lease: {
            let lease = Lease(address: "456 Oak Ave Unit 2C")
            
            let scan = LeaseScan(extractedText: "Sample text", pageNumber: 1)
            scan.flaggedClauses = [
                .sampleHigh,
                .sampleMedium
            ]
            
            lease.scans = [scan]
            
            return lease
        }())
    }
}

#Preview("Lease with No Flagged Clauses") {
    NavigationStack {
        LeaseDetailView(lease: {
            let lease = Lease(address: "789 Pine Rd")
            
            let scan = LeaseScan(extractedText: "Clean lease text", pageNumber: 1)
            scan.flaggedClauses = []
            
            lease.scans = [scan]
            
            return lease
        }())
    }
}

#Preview("Lease with Long Address") {
    NavigationStack {
        LeaseDetailView(lease: {
            let lease = Lease(address: "789 Westminster Boulevard Penthouse Suite 1234, Downtown District")
            
            let scan = LeaseScan(extractedText: "Sample text", pageNumber: 1)
            scan.flaggedClauses = [
                .sampleHigh,
                .sampleMedium,
                .sampleLow
            ]
            
            lease.scans = [scan]
            
            return lease
        }())
    }
}
