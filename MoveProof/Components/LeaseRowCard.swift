//
//  LeaseRowCard.swift
//  MoveProof
//
//  Created by Amelia (iOS Developer) on 2026-02-28.
//  Story 5.2: LeaseRowCard Component & Populated List
//

import SwiftUI

struct LeaseRowCard: View {
    let lease: Lease
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon with circular background
            ZStack {
                Circle()
                    .fill(Color(red: 0.933, green: 0.953, blue: 1.0)) // Blue 50 (#EEF3FF)
                    .frame(width: 48, height: 48)
                
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(Color(red: 0.145, green: 0.388, blue: 0.922)) // Blue 600 (#2563EB)
            }
            
            // Text stack
            VStack(alignment: .leading, spacing: 4) {
                // Address
                Text(lease.address)
                    .font(.headline)
                    .foregroundStyle(Color(red: 0.071, green: 0.071, blue: 0.094)) // Gray 900 (#121214)
                    .lineLimit(2)
                
                // Metadata
                Text(metadataText)
                    .font(.callout)
                    .foregroundStyle(Color(red: 0.427, green: 0.431, blue: 0.451)) // Gray 500 (#6D6E73)
                
                // Risk summary (only shown if there are flagged clauses)
                if !riskSummaryText.isEmpty {
                    Text(riskSummaryText)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            // Chevron
            Image(systemName: "chevron.right")
                .font(.system(size: 16))
                .foregroundStyle(Color(red: 0.612, green: 0.620, blue: 0.639)) // Gray 400 (#9C9EA3)
        }
        .padding(16)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(red: 0.902, green: 0.906, blue: 0.914), lineWidth: 1) // Gray 200 (#E6E7E9)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: Color.black.opacity(0.04), radius: 2, x: 0, y: 1)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabelText)
    }
    
    // MARK: - Computed Properties
    
    private var metadataText: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        let dateString = dateFormatter.string(from: lease.createdAt)
        
        let pageCount = lease.scans.count
        let pageText = pageCount == 1 ? "page" : "pages"
        
        return "Scanned \(dateString) • \(pageCount) \(pageText)"
    }
    
    private var riskSummaryText: String {
        // Flatten all clauses from all scans
        let allClauses = lease.scans.flatMap { $0.flaggedClauses }
        
        // Count by risk level
        let highCount = allClauses.filter { $0.riskLevel == .high }.count
        let mediumCount = allClauses.filter { $0.riskLevel == .medium }.count
        let lowCount = allClauses.filter { $0.riskLevel == .low }.count
        
        // Build summary (only non-zero counts)
        var parts: [String] = []
        
        if highCount > 0 {
            parts.append("\(highCount) High")
        }
        if mediumCount > 0 {
            parts.append("\(mediumCount) Medium")
        }
        if lowCount > 0 {
            parts.append("\(lowCount) Low")
        }
        
        return parts.joined(separator: " • ")
    }
    
    private var accessibilityLabelText: String {
        var label = "Lease for \(lease.address), scanned on \(lease.createdAt.formatted(date: .long, time: .omitted))"
        
        if !riskSummaryText.isEmpty {
            label += ", \(riskSummaryText)"
        }
        
        return label
    }
}

// MARK: - Preview

#Preview("Single Lease") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Lease.self, LeaseScan.self, configurations: config)
    
    // Create lease with scans and clauses
    let lease = Lease(address: "123 Main St Apt 4B")
    
    let scan1 = LeaseScan(extractedText: "Sample text", pageNumber: 1)
    scan1.flaggedClauses = [
        FlaggedClause.sampleHigh,
        FlaggedClause.sampleHigh,
        FlaggedClause.sampleHigh,
        FlaggedClause.sampleMedium,
        FlaggedClause.sampleMedium,
        FlaggedClause.sampleMedium,
        FlaggedClause.sampleMedium,
        FlaggedClause.sampleMedium
    ]
    lease.scans.append(scan1)
    
    let scan2 = LeaseScan(extractedText: "Sample text 2", pageNumber: 2)
    scan2.flaggedClauses = [FlaggedClause.sampleLow, FlaggedClause.sampleLow]
    lease.scans.append(scan2)
    
    container.mainContext.insert(lease)
    
    return VStack(spacing: 12) {
        LeaseRowCard(lease: lease)
        
        Spacer()
    }
    .padding(16)
    .background(Color(red: 0.976, green: 0.976, blue: 0.980)) // Gray 50
    .modelContainer(container)
}

#Preview("Multiple Leases") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Lease.self, LeaseScan.self, configurations: config)
    
    // Lease with high risk
    let lease1 = Lease(address: "123 Main St Apt 4B")
    let scan1 = LeaseScan(extractedText: "Sample text", pageNumber: 1)
    scan1.flaggedClauses = [FlaggedClause.sampleHigh, FlaggedClause.sampleMedium]
    lease1.scans.append(scan1)
    container.mainContext.insert(lease1)
    
    // Lease with no clauses
    let lease2 = Lease(address: "456 Oak Ave Unit 2C")
    let scan2 = LeaseScan(extractedText: "Clean text", pageNumber: 1)
    lease2.scans.append(scan2)
    container.mainContext.insert(lease2)
    
    // Lease with long address
    let lease3 = Lease(address: "789 Westminster Boulevard Penthouse Suite 1234, Downtown District")
    let scan3 = LeaseScan(extractedText: "Sample", pageNumber: 1)
    scan3.flaggedClauses = [FlaggedClause.sampleLow]
    lease3.scans.append(scan3)
    container.mainContext.insert(lease3)
    
    return ScrollView {
        VStack(spacing: 12) {
            LeaseRowCard(lease: lease1)
            LeaseRowCard(lease: lease2)
            LeaseRowCard(lease: lease3)
        }
        .padding(16)
    }
    .background(Color(red: 0.976, green: 0.976, blue: 0.980)) // Gray 50
    .modelContainer(container)
}
