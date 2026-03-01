//
//  ContentView.swift
//  MoveProof
//
//  Story 5.6: Home Screen with Saved Leases
//  Updated: 2026-02-28 by Amelia (iOS Developer)
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(PaywallService.self) private var paywallService
    @Query(sort: \Lease.createdAt, order: .reverse) private var leases: [Lease]
    
    @State private var showingSettings = false
    @State private var showingScan = false
    @State private var showingPaywall = false
    @State private var onboardingViewModel = OnboardingViewModel()
    @State private var scanCountService = ScanCountService.shared
    
    /// Create a Binding to track onboarding presentation
    private var showOnboardingBinding: Binding<Bool> {
        Binding(
            get: { onboardingViewModel.showOnboarding },
            set: { _ in }
        )
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                // Main content
                ScrollView {
                    VStack(spacing: 0) {
                        if leases.isEmpty {
                            emptyState
                        } else {
                            populatedState
                        }
                    }
                }
                
                // Floating Action Button (FAB)
                if !leases.isEmpty {
                    fab
                }
            }
            .navigationTitle("MoveProof")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gear")
                            .foregroundStyle(.primary)
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showingScan) {
                // TODO: Wire up scan flow when ready
                ScanOptionsView()
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
        }
        .fullScreenCover(isPresented: showOnboardingBinding) {
            OnboardingView()
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // Hero icon
            Image(systemName: "doc.text.viewfinder")
                .font(.system(size: 100))
                .foregroundStyle(Color(red: 0.145, green: 0.388, blue: 0.922)) // Blue 600
                .accessibilityHidden(true)
            
            VStack(spacing: 8) {
                // Headline
                Text("Scan Your First Lease")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(Color(red: 0.071, green: 0.071, blue: 0.094)) // Gray 900
                
                // Subheadline
                Text("Get instant AI-powered clause analysis")
                    .font(.body)
                    .foregroundStyle(Color(red: 0.427, green: 0.431, blue: 0.451)) // Gray 500
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)
            }
            
            // Scan count info
            Text("\(scanCountService.scansRemaining) of 5 free scans remaining")
                .font(.callout)
                .foregroundStyle(Color(red: 0.427, green: 0.431, blue: 0.451)) // Gray 500
            
            // Primary CTA button
            Button {
                handleScanTap()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "camera.fill")
                    Text("Start Scanning")
                }
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color(red: 0.145, green: 0.388, blue: 0.922)) // Blue 600
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 48)
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Scan your first lease. Get instant AI-powered clause analysis. \(scanCountService.scansRemaining) of 5 free scans remaining.")
    }
    
    // MARK: - Populated State
    
    private var populatedState: some View {
        VStack(spacing: 24) {
            // Scan Summary Card
            scanSummaryCard
                .padding(.horizontal, 16)
                .padding(.top, 16)
            
            // My Leases Section
            VStack(alignment: .leading, spacing: 12) {
                // Section header
                Text("My Leases")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(Color(red: 0.071, green: 0.071, blue: 0.094)) // Gray 900
                    .padding(.horizontal, 16)
                
                // Recent leases (limit 3)
                VStack(spacing: 12) {
                    ForEach(Array(leases.prefix(3))) { lease in
                        NavigationLink(value: lease) {
                            LeaseRowCard(lease: lease)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                
                // View All button (only if more than 3 leases)
                if leases.count > 3 {
                    NavigationLink {
                        LeaseListView()
                    } label: {
                        HStack {
                            Text("View All (\(leases.count))")
                                .font(.body)
                                .fontWeight(.medium)
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14))
                        }
                        .foregroundStyle(Color(red: 0.145, green: 0.388, blue: 0.922)) // Blue 600
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(red: 0.145, green: 0.388, blue: 0.922), lineWidth: 2) // Blue 600
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal, 16)
                    .accessibilityLabel("View all \(leases.count) saved leases")
                }
            }
            .padding(.bottom, 100) // Space for FAB
        }
        .navigationDestination(for: Lease.self) { lease in
            LeaseDetailView(lease: lease)
        }
    }
    
    // MARK: - Scan Summary Card
    
    private var scanSummaryCard: some View {
        HStack(spacing: 12) {
            // Icon
            Image(systemName: "doc.text.viewfinder")
                .font(.system(size: 32))
                .foregroundStyle(.white)
            
            // Text stack
            VStack(alignment: .leading, spacing: 2) {
                Text(paywallService.isPro ? "Pro Account" : "Free Scans Remaining")
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.8))
                
                Text(paywallService.isPro ? "Unlimited" : "\(scanCountService.scansRemaining) of 5")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
            }
            
            Spacer()
            
            // Go Pro button (only for free users)
            if !paywallService.isPro {
                Button {
                    showingPaywall = true
                } label: {
                    Text("Go Pro")
                        .font(.callout)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.2))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .accessibilityLabel("Upgrade to Pro")
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.145, green: 0.388, blue: 0.922), // Blue 600
                    Color(red: 0.118, green: 0.314, blue: 0.745)  // Blue 700
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(paywallService.isPro ? "Pro account, unlimited scans" : "\(scanCountService.scansRemaining) of 5 free scans remaining. Tap Go Pro to upgrade.")
    }
    
    // MARK: - Floating Action Button
    
    private var fab: some View {
        Button {
            handleScanTap()
        } label: {
            Image(systemName: "plus.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(Color(red: 0.145, green: 0.388, blue: 0.922)) // Blue 600
                .background(
                    Circle()
                        .fill(.white)
                        .frame(width: 68, height: 68)
                )
                .shadow(color: Color(red: 0.145, green: 0.388, blue: 0.922).opacity(0.3), radius: 12, x: 0, y: 4)
        }
        .padding(.trailing, 24)
        .padding(.bottom, 32)
        .accessibilityLabel("Start new scan")
    }
    
    // MARK: - Actions
    
    private func handleScanTap() {
        // Check if free tier limit reached
        if !paywallService.isPro && scanCountService.hasReachedLimit {
            showingPaywall = true
        } else {
            showingScan = true
        }
    }
}

// MARK: - Preview

#Preview("Empty State") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Lease.self, LeaseScan.self, configurations: config)
    
    return ContentView()
        .modelContainer(container)
        .environment(PaywallService())
}

#Preview("With Leases (Free Tier)") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Lease.self, LeaseScan.self, configurations: config)
    
    // Create 5 sample leases
    for i in 1...5 {
        let lease = Lease(address: "\(i * 123) Main St Apt \(i)B")
        let scan = LeaseScan(extractedText: "Sample text", pageNumber: 1)
        scan.flaggedClauses = [
            FlaggedClause.sampleHigh,
            FlaggedClause.sampleMedium,
            FlaggedClause.sampleLow
        ]
        lease.scans.append(scan)
        container.mainContext.insert(lease)
    }
    
    return ContentView()
        .modelContainer(container)
        .environment(PaywallService())
}

#Preview("With Leases (Pro)") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Lease.self, LeaseScan.self, configurations: config)
    
    // Create 2 sample leases
    let lease1 = Lease(address: "123 Main St Apt 4B")
    let scan1 = LeaseScan(extractedText: "Sample text", pageNumber: 1)
    scan1.flaggedClauses = [FlaggedClause.sampleHigh, FlaggedClause.sampleMedium]
    lease1.scans.append(scan1)
    container.mainContext.insert(lease1)
    
    let lease2 = Lease(address: "456 Oak Ave Unit 2C")
    let scan2 = LeaseScan(extractedText: "Clean text", pageNumber: 1)
    lease2.scans.append(scan2)
    container.mainContext.insert(lease2)
    
    let proService = PaywallService()
    #if DEBUG
    proService.bypassPaywall()
    #endif
    
    return ContentView()
        .modelContainer(container)
        .environment(proService)
}
