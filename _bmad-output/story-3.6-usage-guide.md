# Story 3.6 Usage Guide - Combined OCR + Analysis Flow

## Quick Integration Guide

### For Developers Integrating This Flow

#### 1. Basic Usage (ScanFlowCoordinator)

The simplest way to use the combined flow is through `ScanFlowCoordinator`:

```swift
import SwiftUI

// In your parent view
struct CameraView: View {
    @State private var showScanFlow = false
    @State private var capturedImage: UIImage?
    
    var body: some View {
        // Your camera UI...
        .fullScreenCover(item: $capturedImage) { image in
            ScanFlowCoordinator(
                capturedImage: image,
                pageNumber: 1
            )
        }
    }
}
```

**What it does:**
- Shows preview with retake/analyze options
- Runs OCR + AI analysis on "Analyze" button tap
- Shows loading screen with live progress
- Navigates to results on success
- Shows error alerts with retry on failure

---

#### 2. Direct ViewModel Usage

If you need more control, use `ScanViewModel` directly:

```swift
import SwiftUI

struct CustomScanFlow: View {
    @State private var viewModel = ScanViewModel()
    @State private var image: UIImage
    
    var body: some View {
        Button("Start Analysis") {
            Task {
                do {
                    let clauses = try await viewModel.scanAndAnalyze(image: image)
                    // Handle success: clauses contains FlaggedClause array
                    print("Found \(clauses.count) flagged clauses")
                } catch let error as ScanError {
                    // Handle OCR errors
                    print("OCR failed: \(error.localizedDescription)")
                } catch let error as AnalysisError {
                    // Handle analysis errors
                    print("Analysis failed: \(error.localizedDescription)")
                }
            }
        }
    }
}
```

---

#### 3. Monitoring Progress

Bind to ViewModel properties for custom progress UI:

```swift
struct CustomLoadingView: View {
    @Bindable var viewModel: ScanViewModel
    
    var body: some View {
        VStack {
            if viewModel.isProcessing {
                Text("Extracting text...")
            } else if viewModel.isAnalyzing {
                Text("Analyzing clauses...")
            } else if !viewModel.flaggedClauses.isEmpty {
                Text("Complete! Found \(viewModel.flaggedClauses.count) clauses")
            }
            
            // Show errors if any
            if let error = viewModel.ocrError {
                Text("OCR Error: \(error.localizedDescription)")
                    .foregroundColor(.red)
            }
            if let error = viewModel.analysisError {
                Text("Analysis Error: \(error.localizedDescription)")
                    .foregroundColor(.red)
            }
        }
    }
}
```

---

## ViewModel Properties Reference

### ScanViewModel State Properties

```swift
// Text extraction result
var extractedText: String?              // OCR text result

// Processing flags
var isProcessing: Bool                  // true during OCR
var isAnalyzing: Bool                   // true during AI analysis

// Results
var flaggedClauses: [FlaggedClause]     // AI-analyzed clauses

// Errors
var ocrError: Error?                    // OCR-specific errors
var analysisError: Error?               // Analysis-specific errors
```

### State Progression

```
Initial State:
  extractedText = nil
  isProcessing = false
  isAnalyzing = false
  flaggedClauses = []

During OCR:
  isProcessing = true
  isAnalyzing = false

After OCR:
  extractedText = "lease text..."
  isProcessing = false

During Analysis:
  isAnalyzing = true

After Analysis (Success):
  flaggedClauses = [clause1, clause2, ...]
  isAnalyzing = false

After Error:
  ocrError OR analysisError set
  isProcessing = false
  isAnalyzing = false
```

---

## Error Handling Guide

### Error Types

```swift
// OCR Errors (from Vision framework)
enum ScanError: LocalizedError {
    case invalidImage       // Image can't be converted to CGImage
    case ocrFailed          // Vision request failed
    case noTextFound        // No text detected in image
}

// Analysis Errors (from API)
enum AnalysisError: LocalizedError {
    case serverError        // Network/server/timeout error
    case invalidResponse    // JSON decode failure
}
```

### Handling Errors

```swift
do {
    let clauses = try await viewModel.scanAndAnalyze(image: image)
    // Success path
} catch ScanError.invalidImage {
    // Prompt user to take a new photo
} catch ScanError.noTextFound {
    // Ask user to ensure document is visible/clear
} catch AnalysisError.serverError {
    // Check network connection, retry
} catch AnalysisError.invalidResponse {
    // API returned unexpected format
} catch {
    // Unexpected error
}
```

---

## Common Integration Patterns

### Pattern 1: Camera Capture → Analysis

```swift
struct DocumentScanner: View {
    @State private var viewModel = ScanViewModel()
    @State private var capturedImage: UIImage?
    @State private var showResults = false
    
    var body: some View {
        if let image = capturedImage {
            ScanFlowCoordinator(
                capturedImage: image,
                pageNumber: 1
            )
        } else {
            CameraView(onCapture: { image in
                capturedImage = image
            })
        }
    }
}
```

### Pattern 2: Photo Import → Analysis

```swift
struct PhotoImporter: View {
    @State private var viewModel = ScanViewModel()
    @State private var showPhotoPicker = false
    
    var body: some View {
        Button("Import from Photos") {
            showPhotoPicker = true
        }
        .photosPicker(
            isPresented: $showPhotoPicker,
            selection: $selectedPhoto
        )
        .onChange(of: selectedPhoto) { photo in
            Task {
                if let image = await loadImage(from: photo) {
                    let clauses = try await viewModel.scanAndAnalyze(image: image)
                    // Handle results
                }
            }
        }
    }
}
```

### Pattern 3: Batch Processing

```swift
struct BatchScanner: View {
    @State private var viewModel = ScanViewModel()
    @State private var images: [UIImage] = []
    @State private var allClauses: [FlaggedClause] = []
    
    func processBatch() async {
        for (index, image) in images.enumerated() {
            do {
                let clauses = try await viewModel.scanAndAnalyze(image: image)
                allClauses.append(contentsOf: clauses)
                print("Processed page \(index + 1)")
            } catch {
                print("Failed page \(index + 1): \(error)")
                // Continue or stop based on your needs
            }
        }
    }
}
```

---

## Testing Your Integration

### Unit Test Example

```swift
import XCTest
@testable import MoveProof

final class ScanViewModelTests: XCTestCase {
    var viewModel: ScanViewModel!
    
    override func setUp() {
        super.setUp()
        viewModel = ScanViewModel()
    }
    
    func testScanAndAnalyze_Success() async throws {
        // Create test image with text
        let image = createTestImage(withText: "Sample lease text")
        
        // Execute
        let clauses = try await viewModel.scanAndAnalyze(image: image)
        
        // Verify
        XCTAssertFalse(viewModel.isProcessing)
        XCTAssertFalse(viewModel.isAnalyzing)
        XCTAssertNil(viewModel.ocrError)
        XCTAssertNil(viewModel.analysisError)
        XCTAssertFalse(clauses.isEmpty)
    }
    
    func testScanAndAnalyze_OCRFailure() async {
        // Create invalid image
        let image = UIImage()
        
        // Execute and verify error
        do {
            _ = try await viewModel.scanAndAnalyze(image: image)
            XCTFail("Should have thrown error")
        } catch {
            XCTAssertNotNil(viewModel.ocrError)
        }
    }
}
```

---

## Performance Considerations

### Typical Timing
- **OCR:** 0.5-2 seconds (depends on image quality)
- **API Analysis:** 2-5 seconds (network dependent)
- **Total:** 3-7 seconds typical
- **Timeout:** 30 seconds maximum

### Optimization Tips
1. **Image Size:** Resize large images before OCR (max 2048px)
2. **Network:** Use WiFi for better API response times
3. **Caching:** Cache extracted text to avoid re-OCR on retry
4. **Background:** Consider background processing for batch operations

---

## Troubleshooting

### "No text found" Error
**Causes:**
- Image is blank/solid color
- Text is too small or blurry
- Wrong image orientation
- Poor lighting

**Solutions:**
- Ask user to retake with better lighting
- Check image orientation
- Validate image has content before processing

### "Analysis failed" Error
**Causes:**
- No network connection
- API server down
- Timeout (>30 seconds)
- Invalid API response

**Solutions:**
- Check network connectivity
- Implement retry with exponential backoff
- Show offline mode option
- Cache results when successful

### Progress UI Not Updating
**Causes:**
- ViewModel not bound with `@Bindable`
- UI update not on MainActor

**Solutions:**
```swift
// Correct binding
@Bindable var viewModel: ScanViewModel

// Ensure MainActor
await MainActor.run {
    // Update UI-bound properties
}
```

---

## Migration Guide

### From Previous Flow (Pre-3.6)

**Before (Separate OCR + Analysis):**
```swift
// Old way - two separate calls
let text = try await viewModel.extractText(from: image)
// ... navigate to intermediate screen ...
let clauses = try await analysisService.analyzeLeaseText(text)
```

**After (Combined Flow):**
```swift
// New way - single call
let clauses = try await viewModel.scanAndAnalyze(image: image)
// Automatically handles OCR → Analysis → Results
```

**Benefits:**
- ✅ Single method call
- ✅ Automatic progress tracking
- ✅ Better error handling
- ✅ Simplified navigation flow
- ✅ Network timeout built-in

---

## API Reference

### Primary Method

```swift
func scanAndAnalyze(image: UIImage) async throws -> [FlaggedClause]
```

**Parameters:**
- `image`: UIImage to process (captured photo or imported)

**Returns:**
- Array of `FlaggedClause` objects with risk assessments

**Throws:**
- `ScanError` - If OCR fails
- `AnalysisError` - If API call fails

**Side Effects:**
- Sets `isProcessing = true` during OCR
- Sets `isAnalyzing = true` during API call
- Updates `extractedText` after OCR
- Updates `flaggedClauses` after analysis
- Sets `ocrError` or `analysisError` on failure

**Thread Safety:**
- Method is `@MainActor` safe
- Can be called from any thread
- Results delivered on MainActor

---

## Questions & Support

### Common Questions

**Q: Can I cancel mid-analysis?**  
A: Currently no cancellation API. Consider adding `Task.cancel()` support in future.

**Q: Can I customize the timeout?**  
A: Currently hardcoded to 30s. Consider adding parameter in future version.

**Q: How do I handle multiple pages?**  
A: Call `scanAndAnalyze()` for each page, aggregate results.

**Q: Can I skip OCR if I already have text?**  
A: Yes, call `AnalysisService.analyzeLeaseText()` directly with your text.

### Need Help?

- Check `story-3.6-completion.md` for detailed implementation notes
- See `story-3.6-flow-diagram.md` for visual flow charts
- Review `ScanViewModel.swift` source code comments
- Contact Amelia (iOS Developer) for questions

---

**Last Updated:** 2026-02-28  
**Story:** 3.6 - OCR + Analysis Combined Flow  
**Status:** ✅ Complete and Ready to Use
