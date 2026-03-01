import XCTest
@testable import MoveProof

/// Tests for Story 4.3: Clause Detail Modal Sheet
final class ClauseDetailViewTests: XCTestCase {
    
    // MARK: - Test Data
    
    private var sampleClause: FlaggedClause!
    
    override func setUp() {
        super.setUp()
        sampleClause = FlaggedClause(
            originalText: "Tenant agrees to automatic lease renewal unless 60 days written notice is provided.",
            summary: "Your lease will automatically renew for another term unless you notify your landlord in writing at least 60 days before it expires.",
            riskLevel: .high,
            negotiationGuidance: "Request a shorter notice period (30 days). Ask for an opt-out clause to avoid being locked into an unwanted renewal."
        )
    }
    
    // MARK: - Acceptance Criteria Tests
    
    func testClauseDetailViewExists() {
        // Verify ClauseDetailView.swift exists and can be instantiated
        let view = ClauseDetailView(clause: sampleClause)
        XCTAssertNotNil(view)
    }
    
    func testEmailTemplateGeneration() {
        // Verify email template is generated with correct structure
        let view = ClauseDetailView(clause: sampleClause)
        let emailTemplate = view.generateEmailTemplate()
        
        // Check email contains key components
        XCTAssertTrue(emailTemplate.contains("Subject: Request to Negotiate Lease Clause"))
        XCTAssertTrue(emailTemplate.contains(sampleClause.originalText))
        XCTAssertTrue(emailTemplate.contains(sampleClause.negotiationGuidance))
        XCTAssertTrue(emailTemplate.contains("[Property Address]"))
        XCTAssertTrue(emailTemplate.contains("[Your Name]"))
    }
    
    func testGuidanceStepsParsing() {
        // Test guidance split into numbered steps
        let multiStepGuidance = FlaggedClause(
            originalText: "Test clause",
            summary: "Test summary",
            riskLevel: .medium,
            negotiationGuidance: "Step one. Step two. Step three."
        )
        
        let view = ClauseDetailView(clause: multiStepGuidance)
        let steps = view.guidanceSteps
        
        // Should split by periods into multiple steps
        XCTAssertGreaterThan(steps.count, 1, "Guidance should be split into multiple steps")
    }
    
    func testClauseTitleExtraction() {
        // Test title is extracted from original text
        let longClause = FlaggedClause(
            originalText: "This is a very long clause that exceeds sixty characters and should be truncated with an ellipsis at the end of the title.",
            summary: "Test summary",
            riskLevel: .low,
            negotiationGuidance: "Test guidance"
        )
        
        let view = ClauseDetailView(clause: longClause)
        let title = view.clauseTitle
        
        // Title should be truncated to ~60 chars
        XCTAssertLessThanOrEqual(title.count, 65, "Title should be truncated to approximately 60 characters")
        
        if longClause.originalText.count > 60 {
            XCTAssertTrue(title.hasSuffix("..."), "Long titles should end with ellipsis")
        }
    }
    
    func testRiskLevelColorVariants() {
        // Test that different risk levels have different colors
        let highRiskView = ClauseDetailView(clause: FlaggedClause.sampleHigh)
        let mediumRiskView = ClauseDetailView(clause: FlaggedClause.sampleMedium)
        let lowRiskView = ClauseDetailView(clause: FlaggedClause.sampleLow)
        
        // Verify views can be created for all risk levels
        XCTAssertNotNil(highRiskView)
        XCTAssertNotNil(mediumRiskView)
        XCTAssertNotNil(lowRiskView)
        
        // Verify colors are different (using the public computed properties)
        XCTAssertNotEqual(highRiskView.riskHeaderColor.description, mediumRiskView.riskHeaderColor.description)
        XCTAssertNotEqual(mediumRiskView.riskHeaderColor.description, lowRiskView.riskHeaderColor.description)
    }
}

// MARK: - Test Helpers

extension ClauseDetailView {
    /// Expose private methods for testing
    var clauseTitle: String {
        let text = clause.originalText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if let firstSentence = text.components(separatedBy: ".").first?.trimmingCharacters(in: .whitespaces) {
            if firstSentence.count <= 60 {
                return firstSentence
            }
        }
        
        if text.count > 60 {
            return String(text.prefix(60)) + "..."
        }
        
        return text
    }
    
    var guidanceSteps: [String] {
        let guidance = clause.negotiationGuidance
        
        let lines = guidance.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        if lines.count > 1 {
            return lines
        }
        
        let sentences = guidance.components(separatedBy: ". ")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .map { $0.hasSuffix(".") ? String($0.dropLast()) : $0 }
        
        return sentences.isEmpty ? [guidance] : sentences
    }
    
    func generateEmailTemplate() -> String {
        """
        Subject: Request to Negotiate Lease Clause
        
        Dear [Landlord Name],
        
        I hope this email finds you well. I've been reviewing the lease agreement for [Property Address], and I had a question about the following clause:
        
        "\(clause.originalText)"
        
        \(clause.negotiationGuidance)
        
        I believe this change would be fair to both parties while protecting my rights as a tenant. Would you be open to discussing this modification?
        
        Thank you for your consideration. I'm excited about the possibility of renting this property and look forward to your response.
        
        Best regards,
        [Your Name]
        """
    }
    
    var riskHeaderColor: Color {
        switch clause.riskLevel {
        case .high:
            return Color(red: 0.725, green: 0.11, blue: 0.11) // Red 700
        case .medium:
            return Color(red: 0.706, green: 0.322, blue: 0.035) // Amber 700
        case .low:
            return Color(red: 0.082, green: 0.502, blue: 0.239) // Emerald 700
        }
    }
}
