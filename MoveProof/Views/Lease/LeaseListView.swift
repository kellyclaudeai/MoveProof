//
//  LeaseListView.swift
//  MoveProof
//
//  Created by Amelia (iOS Developer) on 2026-02-28.
//  Story 5.1: My Leases List Screen (Empty State)
//  Story 5.2: LeaseRowCard Component & Populated List
//  Story 5.3: Swipe-to-Delete Lease
//

import SwiftUI
import SwiftData

struct LeaseListView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var viewModel = LeaseListViewModel()
    @State private var showingSortOptions = false
    @State private var leaseToDelete: Lease?
    @State private var showingDeleteConfirmation = false
    
    // Dynamic query based on sort option
    private var leases: [Lease] {
        switch viewModel.sortOption {
        case .date:
            return sortedLeasesByDate
        case .address:
            return sortedLeasesByAddress
        }
    }
    
    @Query(sort: \Lease.createdAt, order: .reverse) private var sortedLeasesByDate: [Lease]
    @Query(sort: \Lease.address, order: .forward) private var sortedLeasesByAddress: [Lease]
    
    var body: some View {
        NavigationStack {
            Group {
                if leases.isEmpty {
                    emptyState
                } else {
                    populatedList
                }
            }
            .navigationTitle("My Leases")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundStyle(.primary)
                    }
                    .accessibilityLabel("Back")
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingSortOptions = true
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundStyle(.primary)
                    }
                    .accessibilityLabel("More options")
                }
            }
            .confirmationDialog("Sort Options", isPresented: $showingSortOptions) {
                Button {
                    viewModel.sortOption = .date
                    announceAccessibility(viewModel.sortOption.accessibilityAnnouncement)
                } label: {
                    if viewModel.sortOption == .date {
                        Label("Sort by Date", systemImage: "checkmark")
                    } else {
                        Text("Sort by Date")
                    }
                }
                
                Button {
                    viewModel.sortOption = .address
                    announceAccessibility(viewModel.sortOption.accessibilityAnnouncement)
                } label: {
                    if viewModel.sortOption == .address {
                        Label("Sort by Address", systemImage: "checkmark")
                    } else {
                        Text("Sort by Address")
                    }
                }
                
                Button("Cancel", role: .cancel) {}
            }
            .alert("Delete Lease?", isPresented: $showingDeleteConfirmation, presenting: leaseToDelete) { lease in
                Button("Cancel", role: .cancel) {
                    leaseToDelete = nil
                }
                Button("Delete", role: .destructive) {
                    deleteLease(lease)
                }
            } message: { lease in
                Text("This will permanently delete '\(lease.address)' and all scanned pages. This cannot be undone.")
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            
            // Folder icon
            Image(systemName: "folder")
                .font(.system(size: 100))
                .foregroundStyle(Color(red: 0.831, green: 0.843, blue: 0.855)) // Gray 300 (#D4D5DA)
                .accessibilityHidden(true)
            
            // Headline
            Text("No Saved Leases")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(Color(red: 0.071, green: 0.071, blue: 0.094)) // Gray 900 (#121214)
            
            // Subheadline
            Text("Scan a lease and tap Save to keep it here")
                .font(.body)
                .foregroundStyle(Color(red: 0.427, green: 0.431, blue: 0.451)) // Gray 500 (#6D6E73)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 260)
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("No saved leases. Scan a lease and tap Save to add one here.")
    }
    
    // MARK: - Populated List
    
    private var populatedList: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(leases) { lease in
                    NavigationLink(value: lease) {
                        LeaseRowCard(lease: lease)
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            leaseToDelete = lease
                            showingDeleteConfirmation = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                    .accessibilityHint("Swipe left to delete, requires confirmation")
                }
            }
            .padding(16)
        }
        .background(Color(red: 0.976, green: 0.976, blue: 0.980)) // Gray 50 (#F9F9FC)
        .navigationDestination(for: Lease.self) { lease in
            // TODO: LeaseDetailView (Story 5.4)
            Text("Lease detail for \(lease.address)")
        }
    }
    
    // MARK: - Delete Action
    
    private func deleteLease(_ lease: Lease) {
        withAnimation {
            modelContext.delete(lease)
            // SwiftData cascade delete will automatically remove all related LeaseScan objects
            // CloudKit sync (Pro users) will automatically sync this deletion to iCloud
            
            // Haptic feedback
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
        
        leaseToDelete = nil
        
        // Note: Toast notification "Lease deleted" would be implemented in a future story
        // For now, the deletion is confirmed by the item disappearing from the list
        // If this was the last lease, the empty state will appear automatically
    }
    
    // MARK: - Accessibility
    
    private func announceAccessibility(_ message: String) {
        // Post accessibility announcement for VoiceOver users
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            UIAccessibility.post(notification: .announcement, argument: message)
        }
    }
}

// MARK: - Preview

#Preview("Empty State") {
    LeaseListView()
        .modelContainer(for: Lease.self, inMemory: true)
}

#Preview("With Leases") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Lease.self, LeaseScan.self, configurations: config)
    
    // Lease 1: Multiple scans with high/medium risk
    let lease1 = Lease(address: "123 Main St Apt 4B")
    let scan1a = LeaseScan(extractedText: "Sample text", pageNumber: 1)
    scan1a.flaggedClauses = [
        FlaggedClause.sampleHigh,
        FlaggedClause.sampleHigh,
        FlaggedClause.sampleHigh,
        FlaggedClause.sampleMedium,
        FlaggedClause.sampleMedium
    ]
    lease1.scans.append(scan1a)
    
    let scan1b = LeaseScan(extractedText: "Sample text 2", pageNumber: 2)
    scan1b.flaggedClauses = [FlaggedClause.sampleMedium]
    lease1.scans.append(scan1b)
    container.mainContext.insert(lease1)
    
    // Lease 2: Clean lease (no flagged clauses)
    let lease2 = Lease(address: "456 Oak Ave Unit 2C")
    let scan2 = LeaseScan(extractedText: "Clean text", pageNumber: 1)
    lease2.scans.append(scan2)
    container.mainContext.insert(lease2)
    
    // Lease 3: Long address with low risk
    let lease3 = Lease(address: "789 Westminster Boulevard Penthouse Suite 1234")
    let scan3 = LeaseScan(extractedText: "Sample", pageNumber: 1)
    scan3.flaggedClauses = [FlaggedClause.sampleLow, FlaggedClause.sampleLow]
    lease3.scans.append(scan3)
    container.mainContext.insert(lease3)
    
    return LeaseListView()
        .modelContainer(container)
}
