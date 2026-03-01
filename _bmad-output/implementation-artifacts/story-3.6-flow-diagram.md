# Story 3.6: OCR + Analysis Flow Diagram

## Flow Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                     ScanFlowCoordinator                         │
│  (Orchestrates complete scan → analysis → results flow)        │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
        ┌────────────────────────────────────────┐
        │   State: .preview (Initial)            │
        │   ┌──────────────────────────┐         │
        │   │  ScanPreviewView         │         │
        │   │  - Shows captured image  │         │
        │   │  - Retake button         │         │
        │   │  - Analyze button  ◄─────┼─────────┤ User taps "Analyze"
        │   └──────────────────────────┘         │
        └────────────────────────────────────────┘
                              │
                              ▼
        ┌────────────────────────────────────────┐
        │   State: .analyzing                    │
        │   ┌──────────────────────────┐         │
        │   │  AnalysisLoadingView     │         │
        │   │  ┌────────────────────┐  │         │
        │   │  │ Step 1: OCR        │  │         │
        │   │  │  ● In Progress     │  │◄────────┤ extractText()
        │   │  │  ○ Pending         │  │         │ starts
        │   │  │  ○ Pending         │  │         │
        │   │  └────────────────────┘  │         │
        │   └──────────────────────────┘         │
        └────────────────────────────────────────┘
                              │
                              ▼ OCR complete
        ┌────────────────────────────────────────┐
        │   ┌──────────────────────────┐         │
        │   │  AnalysisLoadingView     │         │
        │   │  ┌────────────────────┐  │         │
        │   │  │ Step 1: OCR        │  │         │
        │   │  │  ✓ Complete        │  │         │
        │   │  │  ● In Progress     │  │◄────────┤ analyzeLeaseText()
        │   │  │  ○ Pending         │  │         │ starts
        │   │  └────────────────────┘  │         │
        │   └──────────────────────────┘         │
        └────────────────────────────────────────┘
                              │
                              ▼ Analysis complete
        ┌────────────────────────────────────────┐
        │   ┌──────────────────────────┐         │
        │   │  AnalysisLoadingView     │         │
        │   │  ┌────────────────────┐  │         │
        │   │  │ Step 1: OCR        │  │         │
        │   │  │  ✓ Complete        │  │         │
        │   │  │  ✓ Complete        │  │         │
        │   │  │  ✓ Complete        │  │◄────────┤ All steps done
        │   │  └────────────────────┘  │         │
        │   └──────────────────────────┘         │
        └────────────────────────────────────────┘
                              │
                              ▼
        ┌────────────────────────────────────────┐
        │   State: .results                      │
        │   ┌──────────────────────────┐         │
        │   │  ClauseResultsView       │         │
        │   │  (or Placeholder)        │         │
        │   │  - Risk summary          │         │
        │   │  - Flagged clauses list  │         │
        │   │  - Save/Share actions    │         │
        │   └──────────────────────────┘         │
        └────────────────────────────────────────┘

                      ERROR HANDLING
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
        ▼                    ▼                    ▼
  ┌─────────────┐    ┌─────────────┐    ┌─────────────┐
  │ OCR Error   │    │ API Error   │    │ Timeout     │
  │ - No text   │    │ - Network   │    │ - 30s limit │
  │ - Invalid   │    │ - 4xx/5xx   │    │ exceeded    │
  └─────────────┘    └─────────────┘    └─────────────┘
        │                    │                    │
        └────────────────────┼────────────────────┘
                             ▼
                      ┌─────────────┐
                      │ Error Alert │
                      │ Try Again   │
                      │ Cancel      │
                      └─────────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
        ▼                    ▼                    ▼
   Try Again            Cancel          Dismiss
   → .analyzing      → .preview         → .preview
```

## State Machine

```
                    ┌──────────┐
                    │ .preview │◄──── Initial state
                    └──────────┘
                         │
                         │ onAnalyze()
                         │
                         ▼
                  ┌─────────────┐
          ┌───────┤ .analyzing  │
          │       └─────────────┘
          │              │
          │              │ Success
          │              │
          │              ▼
          │       ┌────────────┐
          │       │  .results  │
          │       └────────────┘
          │
          │ Error
          │
          └──────► Error Alert
                         │
              ┌──────────┼──────────┐
              │          │          │
         Try Again    Cancel    (timeout)
              │          │          │
              ▼          ▼          ▼
         .analyzing  .preview   .preview
```

## Component Interaction

```
┌─────────────────────────────────────────────────────────────┐
│                    ScanFlowCoordinator                      │
│  @State viewModel: ScanViewModel                            │
│  @State flowState: .preview | .analyzing | .results        │
└─────────────────────────────────────────────────────────────┘
                              │
                              │ owns
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                       ScanViewModel                         │
│  @Observable                                                │
│                                                             │
│  Properties:                                                │
│  • extractedText: String?                                   │
│  • isProcessing: Bool (OCR in progress)                     │
│  • isAnalyzing: Bool (Analysis in progress)                 │
│  • flaggedClauses: [FlaggedClause]                          │
│  • ocrError: Error?                                         │
│  • analysisError: Error?                                    │
│                                                             │
│  Methods:                                                   │
│  • extractText(from:) async throws -> String                │
│  • scanAndAnalyze(image:) async throws -> [FlaggedClause]   │
│  • analyzeLeaseText(_:using:) async throws (private)        │
└─────────────────────────────────────────────────────────────┘
                              │
                              │ uses
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                     AnalysisService                         │
│                                                             │
│  • analyzeLeaseText(_:) async throws -> [FlaggedClause]     │
│  • 30-second timeout via TaskGroup                          │
│  • Network error handling                                   │
└─────────────────────────────────────────────────────────────┘
```

## Progress State Logic

```swift
// AnalysisLoadingView computed properties

ocrStepState:
    if isProcessing && !isAnalyzing → .inProgress
    if extractedText != nil → .complete
    else → .pending

analysisStepState:
    if isAnalyzing && extractedText != nil → .inProgress
    if !flaggedClauses.isEmpty → .complete
    else → .pending

riskAssessmentStepState:
    if !flaggedClauses.isEmpty → .complete
    else → .pending
```

## Error Flow

```
scanAndAnalyze() throws
        │
        ├── ScanError (OCR)
        │   ├── .invalidImage → "Invalid image format"
        │   ├── .ocrFailed → "OCR processing failed"
        │   └── .noTextFound → "No text found"
        │
        └── AnalysisError (API)
            ├── .serverError → "Server error"
            └── .invalidResponse → "Invalid response"

Error Handling:
1. Catch error in scanAndAnalyze()
2. Store in ocrError or analysisError
3. Throw to ScanFlowCoordinator
4. Show alert with retry option
5. On retry → restart scanAndAnalyze()
6. On cancel → return to .preview state
```

## Timeline Example

```
T+0ms   : User taps "Analyze Lease"
T+10ms  : flowState = .analyzing
T+50ms  : Start extractText()
T+100ms : Step 1 shows "In Progress"
T+1.5s  : extractText() completes
T+1.5s  : Step 1 shows "Complete"
T+1.5s  : Start analyzeLeaseText()
T+1.5s  : Step 2 shows "In Progress"
T+4.2s  : analyzeLeaseText() completes
T+4.2s  : Step 2 shows "Complete"
T+4.2s  : Step 3 shows "Complete"
T+4.3s  : flowState = .results
T+4.3s  : Navigate to ClauseResultsView
```

## Key Design Decisions

### 1. **Coordinator Pattern**
- **Why:** Separate flow control from business logic
- **Benefit:** Easy to test, clear state management

### 2. **Timeout via TaskGroup**
- **Why:** Prevent indefinite hangs on slow API
- **Benefit:** Better UX, clear failure path

### 3. **Separate Error Properties**
- **Why:** Distinguish OCR vs Analysis failures
- **Benefit:** More helpful error messages

### 4. **Dynamic Progress States**
- **Why:** Real-time UI feedback based on state
- **Benefit:** User knows exactly what's happening

### 5. **Defer Pattern**
- **Why:** Guaranteed cleanup of state flags
- **Benefit:** No stuck states if error thrown

---

**Visual Summary:**
- **3 States:** preview → analyzing → results
- **3 Steps:** OCR → Analysis → Risk Assessment
- **2 Error Types:** ScanError, AnalysisError
- **1 Timeout:** 30 seconds on API call
- **∞ Retries:** User can retry indefinitely (consider limiting)
