import Foundation
import SwiftUI

struct FlaggedClause: Codable, Identifiable {
    var id: UUID
    var originalText: String         // Exact clause text from lease
    var summary: String              // Plain-English explanation (AI-generated)
    var riskLevel: RiskLevel         // .high, .medium, .low
    var negotiationGuidance: String  // "Ask your landlord to..." (AI-generated)
    
    enum RiskLevel: String, Codable {
        case high
        case medium
        case low
        
        var color: Color {
            switch self {
            case .high: return .red
            case .medium: return .orange
            case .low: return .green
            }
        }
        
        var label: String {
            switch self {
            case .high: return "High Risk"
            case .medium: return "Medium Risk"
            case .low: return "Low Risk"
            }
        }
        
        var icon: String {
            switch self {
            case .high: return "exclamationmark.triangle.fill"
            case .medium: return "exclamationmark.circle.fill"
            case .low: return "checkmark.circle.fill"
            }
        }
    }
    
    init(id: UUID = UUID(), originalText: String, summary: String, riskLevel: RiskLevel, negotiationGuidance: String) {
        self.id = id
        self.originalText = originalText
        self.summary = summary
        self.riskLevel = riskLevel
        self.negotiationGuidance = negotiationGuidance
    }
    
    /// Extracts a meaningful title from the original clause text
    /// Uses first sentence (up to 50 chars) or truncates intelligently
    var title: String {
        let text = originalText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Try to extract first sentence (up to first period)
        if let firstSentence = text.components(separatedBy: ".").first?.trimmingCharacters(in: .whitespaces) {
            if firstSentence.count <= 50 {
                return firstSentence
            }
        }
        
        // Fallback: truncate to 50 chars with ellipsis
        if text.count > 50 {
            return String(text.prefix(50)) + "..."
        }
        
        return text
    }
}

// MARK: - Preview Helpers

extension FlaggedClause {
    static let sampleHigh = FlaggedClause(
        originalText: "Tenant agrees to automatic lease renewal unless 60 days written notice is provided.",
        summary: "Your lease will automatically renew for another term unless you notify your landlord in writing at least 60 days before it expires.",
        riskLevel: .high,
        negotiationGuidance: "Request a shorter notice period (30 days) or opt-out clause to avoid being locked into an unwanted renewal."
    )
    
    static let sampleMedium = FlaggedClause(
        originalText: "Late fees of $50 will be charged for rent paid after the 5th of the month.",
        summary: "You'll be charged $50 if your rent payment is received after the 5th day of the month.",
        riskLevel: .medium,
        negotiationGuidance: "Ask for a grace period of at least 5 days before late fees apply, which is standard in many states."
    )
    
    static let sampleLow = FlaggedClause(
        originalText: "Tenant must provide 24 hours notice before landlord entry for non-emergency maintenance.",
        summary: "Your landlord must give you 24 hours notice before entering your apartment for routine maintenance.",
        riskLevel: .low,
        negotiationGuidance: "This is a standard tenant protection. Consider this clause fair as written."
    )
    
    // Additional samples to test alphabetical sorting
    static let sampleHighA = FlaggedClause(
        originalText: "Arbitrary fees can be charged at landlord's discretion without prior notice.",
        summary: "Your landlord can charge you fees without warning you first.",
        riskLevel: .high,
        negotiationGuidance: "Require all fees to be specified in the lease and limit arbitrary charges."
    )
    
    static let sampleHighZ = FlaggedClause(
        originalText: "Zero-tolerance policy for any lease violation results in immediate eviction.",
        summary: "Any violation of the lease, no matter how minor, can result in immediate eviction.",
        riskLevel: .high,
        negotiationGuidance: "Negotiate for a warning system and reasonable cure periods before eviction."
    )
    
    static let sampleMediumB = FlaggedClause(
        originalText: "Background checks may be performed at any time during tenancy at tenant's expense.",
        summary: "Your landlord can run background checks on you during your lease and you have to pay for them.",
        riskLevel: .medium,
        negotiationGuidance: "Limit background checks to pre-lease screening only."
    )
    
    static let sampleLowB = FlaggedClause(
        originalText: "Building quiet hours are enforced from 10 PM to 8 AM daily.",
        summary: "You must keep noise levels down between 10 PM and 8 AM.",
        riskLevel: .low,
        negotiationGuidance: "This is a standard and reasonable noise policy."
    )
}
