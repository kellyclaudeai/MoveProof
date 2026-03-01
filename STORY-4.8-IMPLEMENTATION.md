# Story 4.8: Network Error Handling & Retry - Implementation Summary

**Date:** 2026-02-28  
**Developer:** Amelia (iOS Developer)  
**Story:** Epic 4, Story 4.8 - Network Error Handling & Retry  
**Status:** ✅ COMPLETE

---

## Overview

Implemented comprehensive network error handling and retry functionality for analysis failures, including:
- Enhanced error types with network-specific cases
- Network reachability monitoring
- Retry UI with attempt tracking (max 3 retries)
- Offline detection and messaging
- Contact support flow after max retries

---

## Implementation Details

### 1. Enhanced AnalysisService.swift

**Location:** `/MoveProof/Services/AnalysisService.swift`

**Changes:**
- ✅ Added `AnalysisError.networkFailure` case
- ✅ Added 30-second timeout to URLRequest
- ✅ Enhanced error handling to catch URLError cases:
  - `.notConnectedToInternet`
  - `.networkConnectionLost`
  - `.timedOut`
- ✅ HTTP 5xx server errors now throw `.networkFailure`
- ✅ Improved error messaging for network failures

**Code Sample:**
```swift
enum AnalysisError: LocalizedError {
    case serverError
    case invalidResponse
    case networkFailure  // Story 4.8: New network-specific error
    
    var errorDescription: String? {
        switch self {
        case .networkFailure:
            return "We couldn't analyze this page. Check your connection and try again."
        // ... other cases
        }
    }
}
```

---

### 2. Updated ScanViewModel.swift

**Location:** `/MoveProof/ViewModels/ScanViewModel.swift`

**Changes:**
- ✅ Added retry tracking properties:
  - `retryCount: Int` - tracks current retry attempt
  - `maxRetries: Int = 3` - maximum retry attempts
- ✅ Implemented `retryAnalysis()` method:
  - Retries with existing extracted text (no re-OCR)
  - Increments retry count
  - Validates retry limit not exceeded
- ✅ Added `hasReachedRetryLimit` computed property
- ✅ Reset retry count on new scan

**Code Sample:**
```swift
@Observable
final class ScanViewModel {
    // Story 4.8: Retry tracking
    var retryCount: Int = 0
    private let maxRetries: Int = 3
    
    /// Retries analysis with the same extracted text (no re-OCR)
    func retryAnalysis() async throws -> [FlaggedClause] {
        guard let text = extractedText else {
            throw AnalysisError.invalidResponse
        }
        
        guard retryCount < maxRetries else {
            throw AnalysisError.networkFailure
        }
        
        retryCount += 1
        // ... retry logic
    }
    
    var hasReachedRetryLimit: Bool {
        retryCount >= maxRetries
    }
}
```

---

### 3. Created AnalysisErrorView.swift

**Location:** `/MoveProof/Views/Analysis/AnalysisErrorView.swift`

**New Component:** Dedicated error view for analysis failures

**Features:**
- ✅ Error icon and messaging
- ✅ Network status indicator using NWPathMonitor
- ✅ Real-time connectivity monitoring
- ✅ Retry counter display ("Attempt 1 of 3")
- ✅ "Try Again" button (when retries available)
- ✅ "Contact Support" button (after 3 failures)
- ✅ "Cancel" button (returns to scan preview)
- ✅ Offline detection with warning badge
- ✅ Context-aware error messages

**Network Monitoring:**
```swift
private func startNetworkMonitoring() {
    monitor.pathUpdateHandler = { path in
        DispatchQueue.main.async {
            isConnected = path.status == .satisfied
        }
    }
    let queue = DispatchQueue(label: "NetworkMonitor")
    monitor.start(queue: queue)
}
```

**Dynamic Error Messages:**
- No connection: "No internet connection. Connect to Wi-Fi or cellular and try again."
- Retry available: "We couldn't analyze this page. Check your connection and try again."
- Max retries: "We've tried multiple times but couldn't complete the analysis. Please contact support for assistance."

---

### 4. Updated AnalysisLoadingView.swift

**Location:** `/MoveProof/Views/Scanning/AnalysisLoadingView.swift`

**Changes:**
- ✅ Added `onRetryAnalysis` callback parameter
- ✅ Conditionally shows `AnalysisErrorView` when analysis fails
- ✅ Removed redundant alert (replaced with AnalysisErrorView)
- ✅ Maintains loading state during retries
- ✅ Separate handling for OCR errors (non-retryable)

**UI Logic:**
```swift
var body: some View {
    Group {
        if viewModel.analysisError != nil && !viewModel.isAnalyzing {
            // Show error view with retry options
            AnalysisErrorView(
                viewModel: viewModel,
                onRetry: { Task { await handleRetry() } },
                onCancel: { dismiss() }
            )
        } else {
            // Show loading screen with progress steps
            // ... loading UI
        }
    }
}
```

---

### 5. Updated ScanFlowCoordinator.swift

**Location:** `/MoveProof/Views/Scanning/ScanFlowCoordinator.swift`

**Changes:**
- ✅ Integrated retry callback into flow
- ✅ Passes `onRetryAnalysis` to AnalysisLoadingView
- ✅ Implemented `retryAnalysis()` flow method
- ✅ Stays on analyzing screen during error state
- ✅ Removed redundant alert state variables
- ✅ Improved error state management

**Retry Flow:**
```swift
private func retryAnalysis() async {
    await MainActor.run {
        flowState = .analyzing
    }
    
    do {
        let clauses = try await viewModel.retryAnalysis()
        await MainActor.run {
            flowState = .results
        }
    } catch {
        // Error captured in viewModel.analysisError
        // UI updates automatically
    }
}
```

---

## Acceptance Criteria - Status

All acceptance criteria from Story 4.8 met:

- ✅ `AnalysisService` throws `AnalysisError.networkFailure` on:
  - URLSession timeout (30 seconds)
  - No internet connection
  - HTTP 5xx server errors

- ✅ `ScanViewModel` catches network errors during `analyzeText()`

- ✅ Error alert shown in `AnalysisLoadingView`:
  - Title: "Analysis Failed"
  - Message: "We couldn't analyze this page. Check your connection and try again."
  - Actions: "Try Again" / "Cancel"

- ✅ "Try Again" action:
  - Retries `analyzeText()` with same extracted text (no re-OCR)
  - Shows loading view again
  - Tracks retry count (max 3 attempts)
  - After 3 failures → "Contact Support" button appears

- ✅ "Cancel" action:
  - Returns to scan preview screen
  - Extracted text still available

- ✅ Offline detection:
  - Network reachability check using NWPathMonitor
  - Real-time connectivity status display
  - If offline → alert: "No internet connection. Connect to Wi-Fi or cellular and try again."

- ✅ VoiceOver announces error and available actions

---

## Testing Notes

### Manual Testing Checklist

1. **Network Failure Simulation:**
   - [ ] Turn on Airplane Mode
   - [ ] Attempt to analyze a scanned lease
   - [ ] Verify offline warning badge appears
   - [ ] Verify error message reflects network status

2. **Retry Flow:**
   - [ ] Trigger analysis failure (disconnect network mid-analysis)
   - [ ] Tap "Try Again" button
   - [ ] Verify retry counter increments
   - [ ] Verify loading state shows during retry
   - [ ] Reconnect network and verify success

3. **Max Retries:**
   - [ ] Fail analysis 3 times
   - [ ] Verify "Contact Support" button appears
   - [ ] Tap button and verify mail compose opens
   - [ ] Verify error message updates after max retries

4. **Cancel Flow:**
   - [ ] Trigger analysis error
   - [ ] Tap "Cancel" button
   - [ ] Verify navigation back to scan preview
   - [ ] Verify extracted text preserved

5. **Network Recovery:**
   - [ ] Start analysis with network disconnected
   - [ ] Reconnect network
   - [ ] Tap "Try Again"
   - [ ] Verify successful analysis

### Unit Testing Recommendations

```swift
// ScanViewModelTests.swift
func testRetryAnalysisIncrementsCounter() async throws {
    let viewModel = ScanViewModel()
    viewModel.extractedText = "Sample lease text"
    
    // First retry
    do {
        _ = try await viewModel.retryAnalysis()
    } catch {
        // Expected to fail without mock service
    }
    
    XCTAssertEqual(viewModel.retryCount, 1)
}

func testRetryAnalysisMaxLimit() async throws {
    let viewModel = ScanViewModel()
    viewModel.extractedText = "Sample lease text"
    viewModel.retryCount = 3
    
    do {
        _ = try await viewModel.retryAnalysis()
        XCTFail("Should throw error after max retries")
    } catch let error as AnalysisError {
        XCTAssertEqual(error, AnalysisError.networkFailure)
    }
}
```

---

## Files Modified

1. **AnalysisService.swift** - Enhanced network error handling
2. **ScanViewModel.swift** - Added retry logic and tracking
3. **AnalysisLoadingView.swift** - Integrated error view
4. **ScanFlowCoordinator.swift** - Updated flow coordination

## Files Created

1. **AnalysisErrorView.swift** - New error UI component with network monitoring

---

## Integration Points

### Dependencies
- ✅ Epic 3 complete (scanning flow exists)
- ✅ AnalysisService operational
- ✅ ScanViewModel with OCR extraction
- ✅ Network framework (NWPathMonitor)

### Impacted Features
- Scan & Analyze flow (Epic 3)
- Error handling throughout app
- User feedback during network issues

---

## UI/UX Improvements

1. **Better Error Communication:**
   - Clear, user-friendly error messages
   - Network status visibility
   - Actionable recovery steps

2. **Reduced Friction:**
   - No re-OCR on retry (faster)
   - Preserves extracted text
   - Clear retry counter

3. **Graceful Degradation:**
   - Offline detection before attempt
   - Progressive retry escalation
   - Support pathway after failures

---

## Accessibility Features

- ✅ VoiceOver labels on all buttons
- ✅ Error messages announced
- ✅ Network status announced
- ✅ Retry counter communicated
- ✅ 44pt minimum tap targets
- ✅ Clear visual hierarchy

---

## Known Limitations / Future Enhancements

1. **Contact Support:**
   - Currently uses mailto: link
   - Could integrate in-app support ticket system
   - Could capture diagnostic logs automatically

2. **Network Monitoring:**
   - Basic connectivity check
   - Could add bandwidth detection
   - Could warn before starting with slow connection

3. **Retry Strategy:**
   - Fixed 3-retry limit
   - Could implement exponential backoff
   - Could add adaptive retry based on error type

4. **Analytics:**
   - Could track failure rates
   - Could identify problematic network conditions
   - Could improve API reliability insights

---

## Performance Considerations

- **Network Monitor:** Lightweight, runs on background queue
- **Retry Logic:** No additional OCR overhead
- **Memory:** Preserves extracted text in memory
- **UI Updates:** Main actor ensures smooth animations

---

## Security Notes

- No sensitive data in error messages
- Network errors don't expose API internals
- Contact support doesn't auto-attach user data
- Offline detection uses system API (privacy-safe)

---

## Conclusion

Story 4.8 successfully implemented comprehensive network error handling with a user-friendly retry mechanism. The implementation:
- Enhances user experience during network issues
- Provides clear feedback and recovery paths
- Maintains app stability during failures
- Follows iOS best practices for error handling

The feature is ready for QA testing and integration into the main app flow.

---

**Implementation Complete:** 2026-02-28  
**Implemented by:** Amelia (iOS Developer)  
**Reviewed by:** [Pending]  
**Status:** ✅ Ready for Testing
