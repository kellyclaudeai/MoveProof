import Foundation

struct AnalysisService {
    private let edgeURL: URL
    
    init() {
        guard let url = URL(string: Config.aiProxyURL) else {
            fatalError("Invalid edge function URL in Config.aiProxyURL")
        }
        self.edgeURL = url
    }
    
    /// Analyzes lease text by sending it to the edge function API
    /// - Parameter text: Extracted OCR text from lease document
    /// - Returns: Array of flagged clauses with risk levels and guidance
    /// - Throws: AnalysisError on network, server, or parsing failures
    func analyzeLeaseText(_ text: String) async throws -> [FlaggedClause] {
        // Create POST request
        var request = URLRequest(url: edgeURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30 // Story 4.8: 30-second timeout
        
        // Encode request body
        let requestBody = AnalysisRequest(text: text)
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        // Perform network request
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch let error as URLError {
            // Story 4.8: Handle network-specific errors
            switch error.code {
            case .notConnectedToInternet, .networkConnectionLost, .timedOut:
                throw AnalysisError.networkFailure
            default:
                throw AnalysisError.networkFailure
            }
        } catch {
            throw AnalysisError.networkFailure
        }
        
        // Validate HTTP response
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AnalysisError.serverError
        }
        
        // Story 4.8: HTTP 5xx server errors throw networkFailure
        if (500...599).contains(httpResponse.statusCode) {
            throw AnalysisError.networkFailure
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw AnalysisError.serverError
        }
        
        // Decode JSON response
        do {
            let analysisResponse = try JSONDecoder().decode(AnalysisResponse.self, from: data)
            return analysisResponse.clauses
        } catch {
            throw AnalysisError.invalidResponse
        }
    }
}

// MARK: - Request/Response Models

private struct AnalysisRequest: Codable {
    let text: String
}

struct AnalysisResponse: Codable {
    let clauses: [FlaggedClause]
}

// MARK: - Error Types

enum AnalysisError: LocalizedError {
    case serverError
    case invalidResponse
    case networkFailure
    
    var errorDescription: String? {
        switch self {
        case .serverError:
            return "Analysis server error. Please check your connection and try again."
        case .invalidResponse:
            return "Invalid server response. The analysis service may be temporarily unavailable."
        case .networkFailure:
            return "We couldn't analyze this page. Check your connection and try again."
        }
    }
}
