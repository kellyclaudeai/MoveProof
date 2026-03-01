import Foundation
import SwiftData

@Model
final class LeaseScan {
    var id: UUID
    var pageNumber: Int?             // Optional (user may not scan in order)
    var imageData: Data?             // Original photo (optional, for review)
    var extractedText: String        // OCR output (Vision framework)
    var analyzedAt: Date
    var flaggedClauses: [FlaggedClause] = []  // Embedded Codable structs
    
    @Relationship(inverse: \Lease.scans)
    var lease: Lease?                // Parent relationship
    
    init(extractedText: String, imageData: Data? = nil, pageNumber: Int? = nil) {
        self.id = UUID()
        self.extractedText = extractedText
        self.imageData = imageData
        self.pageNumber = pageNumber
        self.analyzedAt = Date()
        self.flaggedClauses = []
    }
}

// MARK: - Preview Helpers

extension LeaseScan {
    /// Sample scan with flagged clauses for previews and testing
    static let sampleWithClauses: LeaseScan = {
        let scan = LeaseScan(
            extractedText: "Sample lease text with multiple clauses...",
            pageNumber: 1
        )
        scan.flaggedClauses = [
            FlaggedClause.sampleHigh,
            FlaggedClause.sampleMedium,
            FlaggedClause.sampleLow
        ]
        return scan
    }()
    
    /// Sample scan without any flagged clauses (clean page)
    static let sampleClean = LeaseScan(
        extractedText: "This page contains only standard legal boilerplate with no concerning clauses.",
        pageNumber: 2
    )
    
    /// Sample scan with only high-risk clauses
    static let sampleHighRiskOnly: LeaseScan = {
        let scan = LeaseScan(
            extractedText: "Sample lease text with problematic clauses...",
            pageNumber: 3
        )
        scan.flaggedClauses = [FlaggedClause.sampleHigh]
        return scan
    }()
}
