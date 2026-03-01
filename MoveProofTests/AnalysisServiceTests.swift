import Testing
import Foundation
@testable import MoveProof

@Suite struct AnalysisServiceTests {
    
    @Test func testAnalysisResponseDecoding() async throws {
        // Sample JSON response from edge function
        let sampleJSON = """
        {
            "clauses": [
                {
                    "id": "550e8400-e29b-41d4-a716-446655440000",
                    "originalText": "Tenant agrees to automatic lease renewal unless 60 days written notice is provided.",
                    "summary": "Your lease will automatically renew for another term unless you notify your landlord in writing at least 60 days before it expires.",
                    "riskLevel": "high",
                    "negotiationGuidance": "Request a shorter notice period (30 days) or opt-out clause to avoid being locked into an unwanted renewal."
                },
                {
                    "id": "550e8400-e29b-41d4-a716-446655440001",
                    "originalText": "Late fees of $50 will be charged for rent paid after the 5th of the month.",
                    "summary": "You'll be charged $50 if your rent payment is received after the 5th day of the month.",
                    "riskLevel": "medium",
                    "negotiationGuidance": "Ask for a grace period of at least 5 days before late fees apply, which is standard in many states."
                }
            ]
        }
        """.data(using: .utf8)!
        
        // Decode the response
        let decoder = JSONDecoder()
        let response = try decoder.decode(AnalysisResponse.self, from: sampleJSON)
        
        // Verify decoded clauses
        #expect(response.clauses.count == 2)
        
        let firstClause = response.clauses[0]
        #expect(firstClause.originalText.contains("automatic lease renewal"))
        #expect(firstClause.riskLevel == .high)
        #expect(firstClause.summary.contains("automatically renew"))
        #expect(firstClause.negotiationGuidance.contains("shorter notice period"))
        
        let secondClause = response.clauses[1]
        #expect(secondClause.riskLevel == .medium)
        #expect(secondClause.originalText.contains("Late fees"))
    }
    
    @Test func testAnalysisErrorDescriptions() {
        // Verify error descriptions are user-friendly
        let serverError = AnalysisError.serverError
        #expect(serverError.errorDescription?.contains("server error") == true)
        
        let invalidResponse = AnalysisError.invalidResponse
        #expect(invalidResponse.errorDescription?.contains("Invalid server response") == true)
    }
    
    @Test func testFlaggedClauseRiskLevels() {
        // Verify risk level properties
        let highRisk = FlaggedClause.RiskLevel.high
        #expect(highRisk.label == "High Risk")
        #expect(highRisk.icon == "exclamationmark.triangle.fill")
        
        let mediumRisk = FlaggedClause.RiskLevel.medium
        #expect(mediumRisk.label == "Medium Risk")
        #expect(mediumRisk.icon == "exclamationmark.circle.fill")
        
        let lowRisk = FlaggedClause.RiskLevel.low
        #expect(lowRisk.label == "Low Risk")
        #expect(lowRisk.icon == "checkmark.circle.fill")
    }
}
