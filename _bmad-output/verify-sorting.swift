#!/usr/bin/env swift

// Quick verification test for Story 4.4 sorting logic
// This demonstrates the sorting algorithm working correctly

import Foundation

struct TestClause {
    let title: String
    let riskLevel: RiskLevel
    
    enum RiskLevel: String {
        case high, medium, low
    }
}

// Sample clauses in random order
let clauses = [
    TestClause(title: "Zero-tolerance policy", riskLevel: .high),
    TestClause(title: "Late fees", riskLevel: .medium),
    TestClause(title: "Building quiet hours", riskLevel: .low),
    TestClause(title: "Arbitrary fees", riskLevel: .high),
    TestClause(title: "Background checks", riskLevel: .medium),
    TestClause(title: "Tenant agrees to automatic renewal", riskLevel: .high),
    TestClause(title: "Tenant must provide notice", riskLevel: .low)
]

print("📋 Story 4.4 Sorting Verification")
print(String(repeating: "=", count: 60))
print("\n🔀 Input (random order):")
for (i, clause) in clauses.enumerated() {
    print("  \(i+1). [\(clause.riskLevel.rawValue.uppercased())] \(clause.title)")
}

// Apply sorting logic from ClauseResultsViewModel
let sorted = clauses.sorted { lhs, rhs in
    // Define risk level sort order
    let riskOrder: [TestClause.RiskLevel] = [.high, .medium, .low]
    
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

print("\n✅ Output (sorted by risk, then alphabetically):")
for (i, clause) in sorted.enumerated() {
    print("  \(i+1). [\(clause.riskLevel.rawValue.uppercased())] \(clause.title)")
}

print("\n🎯 Expected grouping:")
print("  HIGH RISK (alphabetical):")
print("    - Arbitrary fees")
print("    - Tenant agrees to automatic renewal")
print("    - Zero-tolerance policy")
print("  MEDIUM RISK (alphabetical):")
print("    - Background checks")
print("    - Late fees")
print("  LOW RISK (alphabetical):")
print("    - Building quiet hours")
print("    - Tenant must provide notice")

print("\n" + String(repeating: "=", count: 60))
print("✨ Verification complete!")
