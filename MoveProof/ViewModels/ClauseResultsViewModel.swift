import Foundation
import SwiftUI

@Observable
final class ClauseResultsViewModel {
    // MARK: - Published Properties
    
    var allClauses: [FlaggedClause]
    var selectedFilter: RiskFilter = .all
    
    // MARK: - Initialization
    
    init(clauses: [FlaggedClause]) {
        self.allClauses = clauses
    }
    
    // MARK: - Computed Properties
    
    /// Filtered clauses based on selected risk filter, sorted by risk level and alphabetically within each level
    var filteredClauses: [FlaggedClause] {
        // Apply filter
        let filtered: [FlaggedClause]
        switch selectedFilter {
        case .all:
            filtered = allClauses
        case .high:
            filtered = allClauses.filter { $0.riskLevel == .high }
        case .medium:
            filtered = allClauses.filter { $0.riskLevel == .medium }
        case .low:
            filtered = allClauses.filter { $0.riskLevel == .low }
        }
        
        // Sort by risk level (high → medium → low), then alphabetically by title within each level
        return filtered.sorted { lhs, rhs in
            // Define risk level sort order
            let riskOrder: [FlaggedClause.RiskLevel] = [.high, .medium, .low]
            
            guard let lhsIndex = riskOrder.firstIndex(of: lhs.riskLevel),
                  let rhsIndex = riskOrder.firstIndex(of: rhs.riskLevel) else {
                return false
            }
            
            // If different risk levels, sort by risk order
            if lhsIndex != rhsIndex {
                return lhsIndex < rhsIndex
            }
            
            // Same risk level: sort alphabetically by title (case-insensitive)
            return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
        }
    }
    
    // MARK: - Risk Counts
    
    var highRiskCount: Int {
        allClauses.filter { $0.riskLevel == .high }.count
    }
    
    var mediumRiskCount: Int {
        allClauses.filter { $0.riskLevel == .medium }.count
    }
    
    var lowRiskCount: Int {
        allClauses.filter { $0.riskLevel == .low }.count
    }
    
    // MARK: - Filter Types
    
    enum RiskFilter: String, CaseIterable, Identifiable {
        case all = "All"
        case high = "High Risk"
        case medium = "Medium"
        case low = "Low"
        
        var id: String { rawValue }
    }
}
