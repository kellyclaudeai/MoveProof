import Foundation
import UIKit
import Vision
import Observation

@Observable
final class ScanViewModel {
    // MARK: - Properties
    
    var extractedText: String?
    var isProcessing: Bool = false
    var ocrError: Error?
    
    // Story 3.6: Combined OCR + Analysis flow properties
    var flaggedClauses: [FlaggedClause] = []
    var analysisError: Error?
    var isAnalyzing: Bool = false
    
    // Story 4.8: Retry tracking
    var retryCount: Int = 0
    private let maxRetries: Int = 3
    
    // MARK: - OCR Methods
    
    /// Extracts text from a UIImage using Apple Vision OCR
    /// - Parameter image: UIImage to process
    /// - Returns: Extracted text as String
    /// - Throws: ScanError on invalid image, OCR failure, or no text found
    func extractText(from image: UIImage) async throws -> String {
        // Set processing state
        isProcessing = true
        defer { isProcessing = false }
        
        // Convert UIImage to CGImage
        guard let cgImage = image.cgImage else {
            throw ScanError.invalidImage
        }
        
        // Create Vision text recognition request
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        
        // Create request handler
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        
        // Perform OCR request
        do {
            try handler.perform([request])
        } catch {
            throw ScanError.ocrFailed
        }
        
        // Extract results
        guard let observations = request.results, !observations.isEmpty else {
            throw ScanError.ocrFailed
        }
        
        // Extract text from observations
        let extractedStrings = observations.compactMap { observation in
            observation.topCandidates(1).first?.string
        }
        
        let text = extractedStrings.joined(separator: "\n")
        
        // Validate we found text
        guard !text.isEmpty else {
            throw ScanError.noTextFound
        }
        
        // Store extracted text
        self.extractedText = text
        
        return text
    }
    
    // MARK: - Combined OCR + Analysis Flow (Story 3.6)
    
    /// Combines OCR extraction and AI analysis into a single flow
    /// - Parameter image: UIImage to process
    /// - Returns: Array of flagged clauses with risk assessments
    /// - Throws: ScanError or AnalysisError on failures
    func scanAndAnalyze(image: UIImage) async throws -> [FlaggedClause] {
        // Set analyzing state
        isAnalyzing = true
        defer { isAnalyzing = false }
        
        // Clear previous errors and results
        ocrError = nil
        analysisError = nil
        flaggedClauses = []
        retryCount = 0 // Story 4.8: Reset retry count on new scan
        
        do {
            // Step 1: Extract text from image (OCR)
            let text = try await extractText(from: image)
            
            // Step 2: Analyze the extracted text with AI
            let analysisService = AnalysisService()
            let clauses = try await analyzeLeaseText(text, using: analysisService)
            
            // Store results
            self.flaggedClauses = clauses
            
            return clauses
        } catch let error as ScanError {
            // OCR-specific errors
            self.ocrError = error
            throw error
        } catch let error as AnalysisError {
            // Analysis-specific errors
            self.analysisError = error
            throw error
        } catch {
            // Unexpected errors
            self.analysisError = error
            throw error
        }
    }
    
    // MARK: - Retry Logic (Story 4.8)
    
    /// Retries analysis with the same extracted text (no re-OCR)
    /// - Returns: Array of flagged clauses with risk assessments
    /// - Throws: AnalysisError on failure
    func retryAnalysis() async throws -> [FlaggedClause] {
        // Verify we have extracted text to retry with
        guard let text = extractedText else {
            throw AnalysisError.invalidResponse
        }
        
        // Story 4.8: Check if we've exceeded max retries
        guard retryCount < maxRetries else {
            throw AnalysisError.networkFailure
        }
        
        // Increment retry count
        retryCount += 1
        
        // Set analyzing state
        isAnalyzing = true
        defer { isAnalyzing = false }
        
        // Clear previous analysis error (keep extracted text)
        analysisError = nil
        flaggedClauses = []
        
        do {
            // Retry analysis with existing extracted text
            let analysisService = AnalysisService()
            let clauses = try await analyzeLeaseText(text, using: analysisService)
            
            // Store results
            self.flaggedClauses = clauses
            
            return clauses
        } catch let error as AnalysisError {
            // Store error for UI display
            self.analysisError = error
            throw error
        } catch {
            // Unexpected errors
            self.analysisError = error
            throw error
        }
    }
    
    /// Check if retry limit has been reached
    var hasReachedRetryLimit: Bool {
        retryCount >= maxRetries
    }
    
    /// Analyzes lease text with network timeout
    private func analyzeLeaseText(_ text: String, using service: AnalysisService) async throws -> [FlaggedClause] {
        // Create a task with 30-second timeout (Story 3.6 requirement)
        return try await withThrowingTaskGroup(of: [FlaggedClause].self) { group in
            // Add the analysis task
            group.addTask {
                try await service.analyzeLeaseText(text)
            }
            
            // Add a timeout task
            group.addTask {
                try await Task.sleep(for: .seconds(30))
                throw AnalysisError.serverError
            }
            
            // Return the first completed task (either analysis or timeout)
            guard let result = try await group.next() else {
                throw AnalysisError.serverError
            }
            
            // Cancel the remaining task
            group.cancelAll()
            
            return result
        }
    }
}

// MARK: - Error Types

enum ScanError: LocalizedError {
    case invalidImage
    case ocrFailed
    case noTextFound
    
    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Invalid image format"
        case .ocrFailed:
            return "OCR processing failed"
        case .noTextFound:
            return "No text found in image"
        }
    }
}
