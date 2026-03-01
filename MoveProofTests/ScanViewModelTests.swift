import XCTest
import UIKit
import Vision
@testable import MoveProof

final class ScanViewModelTests: XCTestCase {
    
    var viewModel: ScanViewModel!
    
    override func setUp() {
        super.setUp()
        viewModel = ScanViewModel()
    }
    
    override func tearDown() {
        viewModel = nil
        super.tearDown()
    }
    
    // MARK: - Test: Mock image with text returns extracted string
    
    func testExtractTextFromImageWithText() async throws {
        // Given: A test image with text content
        let testImage = createTestImageWithText("Test Lease Agreement")
        
        // When: Extract text from the image
        let extractedText = try await viewModel.extractText(from: testImage)
        
        // Then: Should return extracted text
        XCTAssertFalse(extractedText.isEmpty, "Extracted text should not be empty")
        XCTAssertNotNil(viewModel.extractedText, "ViewModel extractedText property should be set")
        XCTAssertEqual(viewModel.extractedText, extractedText, "ViewModel property should match returned value")
        XCTAssertFalse(viewModel.isProcessing, "Processing flag should be false after completion")
    }
    
    // MARK: - Test: Invalid image throws error
    
    func testExtractTextFromInvalidImage() async {
        // Given: An invalid image (empty/corrupted)
        let invalidImage = UIImage()
        
        // When/Then: Should throw invalidImage error
        do {
            _ = try await viewModel.extractText(from: invalidImage)
            XCTFail("Should have thrown ScanError.invalidImage")
        } catch let error as ScanError {
            XCTAssertEqual(error, ScanError.invalidImage, "Should throw invalidImage error")
            XCTAssertEqual(error.errorDescription, "Invalid image format")
        } catch {
            XCTFail("Should throw ScanError, not \(error)")
        }
    }
    
    // MARK: - Test: Processing state management
    
    func testProcessingStateManagement() async throws {
        // Given: A test image
        let testImage = createTestImageWithText("Processing Test")
        
        // When: Starting text extraction
        XCTAssertFalse(viewModel.isProcessing, "Should not be processing initially")
        
        // Execute extraction
        _ = try await viewModel.extractText(from: testImage)
        
        // Then: Processing should complete
        XCTAssertFalse(viewModel.isProcessing, "Processing flag should be false after completion")
    }
    
    // MARK: - Test: Error cases
    
    func testScanErrorDescriptions() {
        // Test all error descriptions
        XCTAssertEqual(ScanError.invalidImage.errorDescription, "Invalid image format")
        XCTAssertEqual(ScanError.ocrFailed.errorDescription, "OCR processing failed")
        XCTAssertEqual(ScanError.noTextFound.errorDescription, "No text found in image")
    }
    
    // MARK: - Helper Methods
    
    /// Creates a test image with text for OCR testing
    private func createTestImageWithText(_ text: String) -> UIImage {
        let size = CGSize(width: 400, height: 200)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        let image = renderer.image { context in
            // White background
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            
            // Draw text
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.alignment = .center
            
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 24, weight: .medium),
                .foregroundColor: UIColor.black,
                .paragraphStyle: paragraphStyle
            ]
            
            let textRect = CGRect(x: 20, y: 80, width: 360, height: 40)
            text.draw(in: textRect, withAttributes: attributes)
        }
        
        return image
    }
}
