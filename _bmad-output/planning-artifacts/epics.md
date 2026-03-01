# MoveProof — Epics & Stories

**Project:** moveproof  
**Platform:** iOS 18.0+  
**Story Writer:** Bob (Scrum Master, iOS Factory)  
**Created:** 2026-02-28  
**Total Stories:** 46

---

## Readiness Gate Resolution

**Concern #1 (Story Count Mismatch):** Addressed  
- **Original UX estimate:** ~68 stories (1-hour granularity)  
- **Consolidated to:** 46 stories (1-3 hour vertical slices)  
- **Strategy:** Combined related UI stories into larger vertical slices while maintaining testability  
- **Example:** "Camera UI" + "Edge detection" + "Flash toggle" → Single 3-hour story

**Concern #2 (PDF Generation):** Resolved  
- **Decision:** Native UIGraphicsPDFRenderer (no third-party dependencies)  
- **Documented in:** Architecture.md (Section 4: Data Export)  
- **Story complexity:** 2-3 hours (Story 7.6)

**Concern #3 (Scan History Limits):** Clarified  
- **Free tier:** 5 scans, **unlimited local storage** (no saved lease limits)  
- **Pro tier:** Unlimited scans + iCloud sync + PDF export  
- **No UX changes needed** (current design supports unlimited local storage)

---

## Epic Overview

| Epic | Stories | Est. Hours | Description |
|------|---------|------------|-------------|
| **1. Foundation** | 5 | 8h | Project scaffold, data models, core services |
| **2. Onboarding** | 4 | 7h | Welcome flow (4 screens) + camera permission |
| **3. Scanning & OCR** | 7 | 16h | Camera interface, Vision OCR, loading states |
| **4. Analysis & Results** | 8 | 18h | AI analysis integration, clause display, risk UI |
| **5. Scan History** | 6 | 13h | My Leases list, detail view, save/delete |
| **6. Free Tier** | 3 | 5h | Scan count tracking, limit enforcement |
| **7. Paywall & Pro** | 8 | 19h | StoreKit 2, PDF export, iCloud sync |
| **8. Settings** | 5 | 10h | Settings UI, legal pages, about, debug |
| **TOTAL** | **46** | **96h** | 6-8 week sprint (40-50 stories target met) |

---

## Epic 1: Foundation

**Goal:** Establish project structure, data models, and core services before feature implementation.

**Dependencies:** None (starts sprint)

---

### Story 1.1: Project Scaffold & Navigation Structure

**Description:**  
Generate Xcode project using XcodeGen, configure SwiftUI app entry point with navigation stack, set up `project.yml` with iOS 18.0 deployment target, and establish core folder structure (Models, Views, ViewModels, Services, Components).

**Acceptance Criteria:**
- [ ] `project.yml` created with:
  - iOS 18.0 minimum deployment target
  - SwiftUI framework
  - Signing configured for team ID
  - Capabilities: iCloud (CloudKit container)
- [ ] `xcodegen generate` creates MoveProof.xcodeproj successfully
- [ ] `MoveProofApp.swift` entry point with:
  - `@main` attribute
  - `WindowGroup` containing `ContentView`
  - `.modelContainer(for: [Lease.self, LeaseScan.self])` for SwiftData
- [ ] `ContentView` with `NavigationStack` root view
- [ ] Folder structure matches architecture.md (Models/, Views/, ViewModels/, Services/, Components/)
- [ ] Project compiles and runs on iOS Simulator (empty screen expected)
- [ ] `.gitignore` excludes `.xcodeproj` (XcodeGen-generated)

**Effort:** 2 hours  
**Dependencies:** None

---

### Story 1.2: SwiftData Models (Lease, LeaseScan, FlaggedClause)

**Description:**  
Implement SwiftData `@Model` classes for `Lease`, `LeaseScan`, and `FlaggedClause` struct matching architecture.md data model specifications.

**Acceptance Criteria:**
- [ ] `Models/Lease.swift` created with:
  - `@Model final class Lease`
  - Properties: `id: UUID`, `address: String`, `createdAt: Date`
  - `@Relationship(deleteRule: .cascade) var scans: [LeaseScan]`
  - `init(address: String)` initializer
- [ ] `Models/LeaseScan.swift` created with:
  - `@Model final class LeaseScan`
  - Properties: `id: UUID`, `pageNumber: Int?`, `imageData: Data?`, `extractedText: String`, `analyzedAt: Date`, `flaggedClauses: [FlaggedClause]`
  - `@Relationship(inverse: \Lease.scans) var lease: Lease?`
  - `init(extractedText: String, imageData: Data? = nil, pageNumber: Int? = nil)` initializer
- [ ] `Models/FlaggedClause.swift` created with:
  - `struct FlaggedClause: Codable, Identifiable`
  - Properties: `id: UUID`, `originalText: String`, `summary: String`, `riskLevel: RiskLevel`, `negotiationGuidance: String`
  - `enum RiskLevel: String, Codable { case high, medium, low }`
  - Computed properties: `color: Color`, `label: String`, `icon: String` (SF Symbol names)
- [ ] SwiftData model container initializes without errors
- [ ] Preview helpers created for each model (sample data for previews)

**Effort:** 2 hours  
**Dependencies:** 1.1

---

### Story 1.3: PaywallService (StoreKit 2 Entitlement Checking)

**Description:**  
Create `@Observable` PaywallService singleton with StoreKit 2 entitlement checking, product loading, and Pro status management.

**Acceptance Criteria:**
- [ ] `Services/PaywallService.swift` created with:
  - `@Observable final class PaywallService`
  - `@MainActor var isPro: Bool = false`
  - `var availableProducts: [Product] = []`
  - `var isLoading: Bool = false`
- [ ] `checkEntitlements()` method:
  - Iterates `Transaction.currentEntitlements`
  - Sets `isPro = true` if verified transaction for annual/monthly/lifetime product
  - Sets `isPro = false` if no valid entitlements
- [ ] `loadProducts()` async method fetches products for IDs:
  - `com.kellyclaudeai.moveproof.annual`
  - `com.kellyclaudeai.moveproof.monthly`
  - `com.kellyclaudeai.moveproof.lifetime`
- [ ] `init()` calls `Task { await checkEntitlements() }`
- [ ] Service injected via `.environment(paywallService)` in `MoveProofApp.swift`
- [ ] Unit test: `checkEntitlements()` sets `isPro = true` when mock transaction exists

**Effort:** 2 hours  
**Dependencies:** 1.1

---

### Story 1.4: AnalysisService (Edge Function Client)

**Description:**  
Create AnalysisService with async method to send extracted OCR text to edge function API and parse JSON response into `[FlaggedClause]`.

**Acceptance Criteria:**
- [ ] `Services/AnalysisService.swift` created with:
  - `struct AnalysisService`
  - `func analyzeLeaseText(_ text: String) async throws -> [FlaggedClause]`
- [ ] `Services/Config.swift` created with:
  - `enum Config { static let aiProxyURL = "https://..." }` (placeholder URL)
  - `#if DEBUG static let isDebugBuild = true #else ... #endif`
- [ ] `analyzeLeaseText()` method:
  - Creates URLRequest with POST to `Config.aiProxyURL`
  - Body: `{ "text": "<extracted text>" }` (JSON-encoded)
  - Header: `Content-Type: application/json`
  - Decodes response to `AnalysisResponse` struct: `{ clauses: [FlaggedClause] }`
  - Throws `AnalysisError.serverError` on 4xx/5xx status codes
  - Throws `AnalysisError.invalidResponse` on JSON decode failure
- [ ] `enum AnalysisError: LocalizedError` with cases: `serverError`, `invalidResponse`
- [ ] Error descriptions provided for each case
- [ ] Unit test: Mock URLSession returns sample JSON, verifies clause parsing

**Effort:** 2 hours  
**Dependencies:** 1.2 (needs FlaggedClause model)

---

### Story 1.5: RiskBadge Component (Reusable SwiftUI View)

**Description:**  
Create reusable `RiskBadge` SwiftUI component with variants (large, medium, small) for displaying risk levels with color-coded backgrounds and SF Symbol icons.

**Acceptance Criteria:**
- [ ] `Components/RiskBadge.swift` created with:
  - `struct RiskBadge: View`
  - Parameters: `riskLevel: RiskLevel`, `size: BadgeSize = .medium`
  - `enum BadgeSize { case large, medium, small }`
- [ ] Badge renders:
  - Background: `riskLevel.color.opacity(0.1)` (e.g., Red 50 for high risk)
  - Text: `riskLevel.label` (e.g., "High Risk")
  - Icon: SF Symbol matching risk level (leading position)
    - High: `exclamationmark.triangle.fill`
    - Medium: `exclamationmark.circle.fill`
    - Low: `checkmark.circle.fill`
  - Text color: Dark shade of risk color (e.g., Red 700 for high risk)
- [ ] Size variants apply correct padding, font size, icon size:
  - Large: 40pt height, 16pt padding horizontal, Callout font, 20pt icon
  - Medium: 28pt height, 12pt padding horizontal, Footnote font, 16pt icon
  - Small: 20pt height, 8pt padding horizontal, Caption font, 12pt icon
- [ ] Corner radius scales with size (large: 10pt, medium: 8pt, small: 6pt)
- [ ] Preview shows all 3 risk levels × 3 sizes (9 variants)

**Effort:** 1 hour  
**Dependencies:** 1.2 (needs RiskLevel enum)

---

## Epic 2: Onboarding

**Goal:** Implement 4-screen onboarding flow (welcome, how it works, pricing, camera permission) shown on first launch only.

**Dependencies:** Epic 1 complete

---

### Story 2.1: Onboarding Welcome Screen

**Description:**  
Create onboarding welcome screen with hero illustration, headline, subheadline, and "Get Started" CTA button.

**Design References:**
- UX Design mockup: `01-onboarding-welcome.png`
- Screen 1.1 in ux-design.md

**Acceptance Criteria:**
- [ ] `Views/Onboarding/WelcomeScreen.swift` created
- [ ] Hero image placeholder (top 40% of screen):
  - Soft gradient background (Blue 600 → Blue 700)
  - Rounded top corners (24pt radius)
  - Illustration: Person scanning document (use SF Symbol `doc.text.viewfinder` placeholder for MVP)
- [ ] Content area (bottom 60%, white background):
  - Headline: "Understand Your Lease Before You Sign"
    - Font: `.title` (28pt bold)
    - Color: `Color(.label)` (Gray 900)
    - Max width: 300pt, centered
  - Subheadline: "AI-powered clause analysis in seconds"
    - Font: `.body` (17pt regular)
    - Color: `Color(.secondaryLabel)` (Gray 500)
    - 16pt spacing below headline
- [ ] "Get Started" button:
  - Full width minus 48pt padding
  - Height: 56pt
  - Background: Brand Primary (Blue 600, use `Color.accentColor`)
  - Text: White, `.headline` font
  - Corner radius: 12pt
  - Action: Navigates to next screen in onboarding flow
- [ ] Page indicator (iOS native `TabView` page dots, 4 dots, first selected)
- [ ] Screen respects safe area insets (notch, home indicator)

**Effort:** 2 hours  
**Dependencies:** 1.1

---

### Story 2.2: Onboarding How It Works Screen

**Description:**  
Create onboarding "How It Works" screen with 3-step illustration (Scan, Analyze, Negotiate) and continue button.

**Design References:**
- UX Design mockup: `02-onboarding-how-it-works.png`
- Screen 1.2 in ux-design.md

**Acceptance Criteria:**
- [ ] `Views/Onboarding/HowItWorksScreen.swift` created
- [ ] Title: "How It Works"
  - Font: `.largeTitle` (34pt bold)
  - Padding: 24pt horizontal, 48pt top
- [ ] 3 steps rendered vertically with 32pt spacing between:
  - **Step 1: Scan**
    - Icon: `doc.text.viewfinder` (48pt, Blue 600)
    - Circular background: Gray 100 fill, 72pt diameter
    - Title: "Scan" (Headline font, Gray 900)
    - Description: "Photograph any lease page" (Callout font, Gray 500)
  - **Step 2: Analyze**
    - Icon: `brain` or `sparkles` (48pt, Blue 600)
    - Title: "Analyze"
    - Description: "AI flags risky clauses instantly"
  - **Step 3: Negotiate**
    - Icon: `bubble.left.and.bubble.right` (48pt, Blue 600)
    - Title: "Negotiate"
    - Description: "Get talking points for your landlord"
- [ ] "Continue" button (same style as Story 2.1, advances to next screen)
- [ ] "Skip" button (top trailing, Callout font, Gray 500, dismisses onboarding → Home)
- [ ] VoiceOver labels: "Step 1, Scan, Photograph any lease page"

**Effort:** 2 hours  
**Dependencies:** 2.1

---

### Story 2.3: Onboarding Pricing & Permission Screens

**Description:**  
Create onboarding pricing screen (Free vs Pro tiers) and camera permission screen as single vertical flow with navigation.

**Design References:**
- UX Design mockups: `03-onboarding-pricing.png`, `04-onboarding-permission.png`
- Screens 1.3-1.4 in ux-design.md

**Acceptance Criteria:**
- [ ] `Views/Onboarding/PricingScreen.swift` created with:
  - Title: "Choose Your Plan"
  - **Free Tier Card:**
    - White background, 2pt Gray 200 border, 16pt corner radius
    - Badge: "FREE" (Gray 100 bg, Gray 700 text)
    - Title: "Free" (Title 2 font)
    - Features: "5 total scans", "Full clause analysis", "Risk flagging"
    - Checkmark icons (Gray 500, 16pt) + text (Body, Gray 700)
  - **Pro Tier Card:**
    - Linear gradient background (Blue 600 → Blue 700)
    - Badge: "PRO" (White/20% opacity bg, White text)
    - Title: "Pro — $9.99" (Title 2, White)
    - Subtitle: "One-time purchase" (Callout, White/80%)
    - Features: "Unlimited scans", "Save unlimited leases", "iCloud sync", "Export PDF reports"
    - Checkmark icons (White, 16pt) + text (Body, White)
  - "Start with Free Tier" button (primary, advances to permission screen)
  - "Go Pro — $9.99" button (secondary, gray border, opens paywall then advances)
- [ ] `Views/Onboarding/PermissionsScreen.swift` created with:
  - Icon: `camera.fill` (80pt, Blue 600, circular Gray 100 bg)
  - Headline: "MoveProof Needs Camera Access"
  - Explanation: "To scan your lease pages, we need permission to use your camera. Your photos are never uploaded — OCR happens on-device."
  - Privacy note: "🔒 100% private — all processing on your device" (Callout, Gray 500)
  - "Allow Camera Access" button triggers `AVCaptureDevice.requestAccess(for: .video)`
  - **If granted:** Dismiss onboarding → navigate to Home
  - **If denied:** Show inline error: "Camera access is required to scan leases. Please enable in Settings."
  - Button text changes to "Open Settings" → opens Settings app via `UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)`
- [ ] Navigation flow: Welcome → How It Works → Pricing → Permission → Home
- [ ] Onboarding shown once only (UserDefaults flag: `hasSeenOnboarding`)

**Effort:** 3 hours  
**Dependencies:** 2.2, 1.3 (PaywallService for "Go Pro" button)

---

### Story 2.4: Onboarding Flow Coordination & State Management

**Description:**  
Create `OnboardingViewModel` to manage onboarding state, page navigation, and dismissal logic with UserDefaults persistence.

**Acceptance Criteria:**
- [ ] `ViewModels/OnboardingViewModel.swift` created with:
  - `@Observable final class OnboardingViewModel`
  - `var currentPage: Int = 0`
  - `var hasSeenOnboarding: Bool` (bound to UserDefaults)
  - `var showOnboarding: Bool` (computed: `!hasSeenOnboarding`)
  - `func advancePage()` increments `currentPage`
  - `func skipOnboarding()` sets `hasSeenOnboarding = true`
  - `func completeOnboarding()` sets `hasSeenOnboarding = true`
- [ ] `Views/Onboarding/OnboardingView.swift` parent container:
  - `TabView(selection: $viewModel.currentPage)` with 4 pages
  - Page 0: `WelcomeScreen()`
  - Page 1: `HowItWorksScreen()`
  - Page 2: `PricingScreen()`
  - Page 3: `PermissionsScreen()`
  - `.tabViewStyle(.page)` for swipe navigation
  - `.indexViewStyle(.page(backgroundDisplayMode: .always))` for page dots
- [ ] `ContentView.swift` shows onboarding if `showOnboarding == true`:
  - `.fullScreenCover(isPresented: $viewModel.showOnboarding) { OnboardingView() }`
- [ ] UserDefaults key: `UserDefaultsKey.hasSeenOnboarding` (enum in Models/)
- [ ] Unit test: `skipOnboarding()` sets flag to true, dismisses onboarding

**Effort:** 2 hours  
**Dependencies:** 2.1, 2.2, 2.3

---

## Epic 3: Scanning & OCR

**Goal:** Implement camera document scanning with Apple Vision OCR and loading states.

**Dependencies:** Epic 1 complete

---

### Story 3.1: Camera Document Scan Interface

**Description:**  
Create camera scan view with document edge detection overlay, shutter button, and flash toggle using Apple Vision's VNDocumentCameraViewController or custom implementation.

**Design References:**
- UX Design mockup: `07-camera-scan.png`
- Screen 3.1 in ux-design.md

**Acceptance Criteria:**
- [ ] `Views/Scan/CameraView.swift` created (UIViewControllerRepresentable wrapping VNDocumentCameraViewController)
- [ ] Camera opens in document scan mode with edge detection
- [ ] Top bar overlay (black/40% blur background):
  - Close button (leading): `xmark` icon, dismisses camera
  - Page counter (center): "Page 1 of 1" (updates if user scans multiple pages)
  - Flash toggle (trailing): `bolt.slash` / `bolt` icons (toggles camera flash)
- [ ] Document frame guide (white outline with corner brackets):
  - Displays when no document detected
  - Turns green when edges detected
- [ ] Instruction text (below frame):
  - "Position document within frame" (no detection)
  - "Hold steady..." (detecting edges)
  - "Tap to capture" (edges detected, ready)
- [ ] Shutter button (center bottom):
  - 80pt diameter circle, white background
  - Inner blue circle (64pt) with `camera.fill` icon
  - Tap triggers capture
- [ ] Post-capture: Brief flash animation → navigate to preview screen with captured UIImage
- [ ] Error handling:
  - Camera permission denied → show alert "Camera access required. Open Settings to enable."
  - Camera unavailable (simulator) → show error view "Camera not available on this device"

**Effort:** 3 hours  
**Dependencies:** 1.1

---

### Story 3.2: Photo Library Import Alternative

**Description:**  
Add photo picker alternative to camera scanning for users who have existing lease photos.

**Acceptance Criteria:**
- [ ] `Views/Scan/PhotoPickerView.swift` created (UIViewControllerRepresentable wrapping PHPickerViewController)
- [ ] Home screen "Scan Lease" button adds secondary "Import from Photos" option
- [ ] Photo picker opens with filter: `.images` only (no videos)
- [ ] User selects photo → converts to UIImage → passes to OCR flow (same as camera capture)
- [ ] Multiple photo selection not required for MVP (single photo at a time)
- [ ] Cancel button dismisses picker → returns to Home
- [ ] VoiceOver label: "Import lease photo from library"

**Effort:** 2 hours  
**Dependencies:** 3.1

---

### Story 3.3: Scan Preview & Confirmation Screen

**Description:**  
Create preview screen showing captured photo with "Retake" and "Use Photo" actions before OCR processing.

**Design References:**
- UX Design mockup: `08-scan-preview.png`
- Screen 3.2 in ux-design.md

**Acceptance Criteria:**
- [ ] `Views/Scan/ScanPreviewView.swift` created
- [ ] Full-screen image preview:
  - Black background
  - Captured photo fills screen (maintains aspect ratio)
  - Pinch-to-zoom enabled
  - Pan gesture enabled when zoomed
- [ ] Top bar overlay:
  - Close/Cancel button (leading) → dismisses to Home (discards photo)
  - Page number (center): "Page 1" (text label)
- [ ] Bottom action bar (black/80% blur):
  - "Retake" button (50% width, leading):
    - Icon: `arrow.counterclockwise` (above text)
    - Action: Returns to camera view
  - "Use Photo" button (50% width, trailing):
    - Icon: `checkmark` (above text)
    - Background: Blue 600 (accent color)
    - Action: Starts OCR processing → navigates to loading screen
- [ ] Buttons have minimum 44pt tap targets
- [ ] VoiceOver labels: "Retake photo", "Use photo, starts text extraction"

**Effort:** 2 hours  
**Dependencies:** 3.1

---

### Story 3.4: ScanViewModel with Vision OCR Integration

**Description:**  
Create ScanViewModel with async OCR text extraction using Apple Vision framework (VNRecognizeTextRequest).

**Acceptance Criteria:**
- [ ] `ViewModels/ScanViewModel.swift` created with:
  - `@Observable final class ScanViewModel`
  - `var extractedText: String?`
  - `var isProcessing: Bool = false`
  - `var ocrError: Error?`
  - `func extractText(from image: UIImage) async throws -> String`
- [ ] `extractText()` method:
  - Converts `UIImage` to `CGImage` (throws `ScanError.invalidImage` if nil)
  - Creates `VNRecognizeTextRequest()` with:
    - `.recognitionLevel = .accurate`
    - `.usesLanguageCorrection = true`
  - Performs request with `VNImageRequestHandler(cgImage: cgImage)`
  - Extracts text from `request.results` (top candidates)
  - Joins observations with newlines: `observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")`
  - Throws `ScanError.ocrFailed` if no observations
  - Throws `ScanError.noTextFound` if extracted text is empty
- [ ] `enum ScanError: LocalizedError` with cases: `invalidImage`, `ocrFailed`, `noTextFound`
- [ ] Error descriptions: "Invalid image format", "OCR processing failed", "No text found in image"
- [ ] Sets `extractedText` property after successful extraction
- [ ] Unit test: Mock image with text returns extracted string

**Effort:** 2 hours  
**Dependencies:** 1.1

---

### Story 3.5: OCR Processing Loading Screen

**Description:**  
Create loading screen shown during OCR + AI analysis with progress steps and status messages.

**Design References:**
- UX Design mockup: `09-analysis-loading.png`
- Screen 3.3 in ux-design.md

**Acceptance Criteria:**
- [ ] `Views/Scan/AnalysisLoadingView.swift` created
- [ ] White background with centered content
- [ ] Large circular progress spinner (60pt, blue tint)
- [ ] Primary status text: "Analyzing your lease..."
  - Font: `.title2` (22pt bold)
  - Color: Gray 900
  - 24pt spacing below spinner
- [ ] Secondary status text: "This usually takes 3–5 seconds"
  - Font: `.body` (17pt regular)
  - Color: Gray 500
  - 8pt spacing below primary text
- [ ] Progress steps (vertical stack, 32pt below text):
  - Step 1: ✅ "Extracting text from image" (complete, green checkmark)
  - Step 2: 🔄 "Analyzing clauses..." (in progress, blue spinner)
  - Step 3: ⚪ "Generating risk assessment" (pending, gray circle)
- [ ] Step states:
  - Complete: `checkmark.circle.fill` (green, 20pt) + text (gray 700)
  - In progress: `ProgressView()` (blue, 16pt) + text (gray 900, semibold)
  - Pending: `circle` (gray 300, 20pt) + text (gray 400)
- [ ] Auto-navigates to results screen on analysis completion
- [ ] Error handling:
  - If OCR fails → alert "We couldn't extract text from this image. Try retaking the photo with better lighting."
  - If analysis fails → alert "Analysis failed. Check your connection and try again." (Try Again / Cancel)
- [ ] Non-dismissible (no close button, must complete or error)

**Effort:** 2 hours  
**Dependencies:** 3.4

---

### Story 3.6: OCR + Analysis Combined Flow

**Description:**  
Integrate ScanViewModel with AnalysisService to combine OCR extraction and AI analysis into single flow triggered by "Use Photo" button.

**Acceptance Criteria:**
- [ ] ScanViewModel extended with:
  - `var flaggedClauses: [FlaggedClause] = []`
  - `var analysisError: Error?`
  - `var isAnalyzing: Bool = false`
  - `func scanAndAnalyze(image: UIImage) async throws -> [FlaggedClause]`
- [ ] `scanAndAnalyze()` method:
  - Step 1: Calls `extractText(from: image)` → updates progress UI
  - Step 2: Calls `AnalysisService().analyzeLeaseText(extractedText)` → updates progress UI
  - Returns `flaggedClauses` array
  - Sets `isAnalyzing = true` during processing, `false` on completion
  - Catches and stores errors in `analysisError` property
- [ ] `ScanPreviewView` "Use Photo" button:
  - Navigates to `AnalysisLoadingView`
  - Triggers `Task { await scanAndAnalyze(image) }`
  - On success → navigates to `ClauseResultsView(clauses: viewModel.flaggedClauses)`
  - On failure → shows error alert with retry option
- [ ] Progress step updates reflect current operation:
  - During OCR: Step 1 in progress, steps 2-3 pending
  - During analysis: Step 1 complete, step 2 in progress, step 3 pending
  - On completion: All 3 steps complete (before navigation)
- [ ] Network timeout handled: 30 second timeout on analysis API call

**Effort:** 3 hours  
**Dependencies:** 3.4, 3.5, 1.4 (AnalysisService)

---

### Story 3.7: Camera Permission & Error States

**Description:**  
Handle camera permission denied, unavailable camera (simulator), and provide clear user guidance for recovery.

**Acceptance Criteria:**
- [ ] Camera permission check before opening camera:
  - `AVCaptureDevice.authorizationStatus(for: .video)` checked
  - If `.notDetermined` → request permission
  - If `.denied` or `.restricted` → show permission alert
- [ ] Permission denied alert:
  - Title: "Camera Access Required"
  - Message: "MoveProof needs camera access to scan lease pages. Please enable in Settings > MoveProof > Camera."
  - Actions: "Open Settings" (deep link to Settings), "Cancel"
- [ ] Simulator error handling:
  - Camera unavailable → show error view instead of camera
  - Error view: `camera.slash` icon, "Camera not available on this device" message
  - "Close" button returns to Home
- [ ] Photo picker fallback:
  - If camera unavailable, "Import from Photos" button becomes primary action on Home
  - Error message suggests: "Use 'Import from Photos' to scan existing lease images"
- [ ] VoiceOver announces permission requirement and recovery steps

**Effort:** 2 hours  
**Dependencies:** 3.1, 3.2

---

## Epic 4: Analysis & Results

**Goal:** Display analyzed clauses with risk levels, summaries, and detail views.

**Dependencies:** Epic 3 complete (scanning flow), Epic 1 (models, services)

---

### Story 4.1: Clause Analysis Results Screen

**Description:**  
Create results screen displaying risk summary card, segmented filter tabs, and scrollable list of flagged clauses sorted by risk level.

**Design References:**
- UX Design mockup: `10-clause-results.png`
- Screen 4.1 in ux-design.md

**Acceptance Criteria:**
- [ ] `Views/Clause/ClauseResultsView.swift` created with navigation bar:
  - Title: "Scan Results"
  - Leading: Back button (returns to Home)
  - Trailing: More menu (ellipsis icon) → action sheet: "Scan Another Page", "Delete This Scan", "Cancel"
- [ ] Risk Summary Card (top of scroll view):
  - White background, 2pt gray border, 16pt corner radius, 20pt padding
  - Margin: 16pt horizontal, 16pt top
  - Shadow: subtle (0 2pt 8pt rgba(0,0,0,0.04))
  - **Headline:** "Risk Assessment" (Title 3, Gray 900)
  - **Risk counts** (horizontal stack, 12pt below headline):
    - High: Red badge "3 High" (using `RiskBadge` component, small size)
    - Medium: Amber badge "5 Medium"
    - Low: Green badge "2 Low"
  - **Overall assessment** (16pt below badges):
    - Text: "⚠️ This lease has several clauses worth negotiating before signing."
    - Background: Amber 50, 12pt padding, 8pt corner radius
    - Font: `.body`, Gray 700
- [ ] Segmented control tabs (20pt below card):
  - Options: "All" / "High Risk" / "Medium" / "Low"
  - Filters clause list based on selection
  - Selected: Blue background, white text
  - Unselected: Gray 100 background, Gray 700 text
- [ ] Clause list (scrollable):
  - Each item: `ClauseCard` component (Story 4.2)
  - Sorted by risk level (High → Medium → Low)
  - 12pt spacing between cards
  - 16pt horizontal padding
- [ ] Bottom action bar (fixed, 80pt height):
  - "Save" button (48% width, gray background, folder icon)
  - "Share Report" button (48% width, blue background, share icon)
  - 4pt spacing between buttons

**Effort:** 3 hours  
**Dependencies:** 1.5 (RiskBadge), 4.2 (ClauseCard)

---

### Story 4.2: ClauseCard Component

**Description:**  
Create reusable ClauseCard component for displaying individual flagged clauses in results list.

**Design References:**
- UX Design: Components Library → ClauseCard
- Used in Screens 4.1, 5.3

**Acceptance Criteria:**
- [ ] `Components/ClauseCard.swift` created with:
  - `struct ClauseCard: View`
  - Parameter: `clause: FlaggedClause`
  - Tap gesture navigates to detail view (passed as closure)
- [ ] Card layout:
  - White background
  - Border: 2pt, color varies by risk level (Red 200 / Amber 200 / Green 200)
  - Corner radius: 16pt
  - Padding: 16pt
  - Shadow: 0 2pt 8pt rgba(0,0,0,0.04)
- [ ] Content:
  - **Risk badge** (top leading):
    - Uses `RiskBadge(riskLevel: clause.riskLevel, size: .small)`
  - **Clause title** (8pt below badge):
    - Text: Clause name (e.g., "Automatic Lease Renewal")
    - Font: `.headline` (17pt semibold)
    - Color: Gray 900
    - Max lines: 2 (truncates with ellipsis)
  - **Summary text** (8pt below title):
    - Text: `clause.summary`
    - Font: `.body` (17pt regular)
    - Color: Gray 600
    - Max lines: 3 (truncates with ellipsis)
  - **Chevron** (trailing, vertically centered):
    - Icon: `chevron.right` (Gray 400, 16pt)
- [ ] Accessibility:
  - Label: "[Risk level] clause, [title], [summary]"
  - Hint: "Double tap to view details"
- [ ] Preview shows all 3 risk level variants

**Effort:** 2 hours  
**Dependencies:** 1.2 (FlaggedClause), 1.5 (RiskBadge)

---

### Story 4.3: Clause Detail Modal Sheet

**Description:**  
Create detail modal displaying full clause text, plain-English summary, risk explanation, and negotiation guidance.

**Design References:**
- UX Design mockup: `11-clause-detail.png`
- Screen 4.2 in ux-design.md

**Acceptance Criteria:**
- [ ] `Views/Clause/ClauseDetailView.swift` created (presented as sheet)
- [ ] Sheet presentation: `.presentationDetent([.medium, .large])` (expandable)
- [ ] Sheet header:
  - Drag handle (iOS native)
  - Risk badge (leading, 16pt below handle) using `RiskBadge(size: .medium)`
  - Close button (trailing, top): `xmark.circle.fill` (Gray 400, 28pt)
- [ ] Clause title (12pt below badge):
  - Text: Clause name
  - Font: `.title2` (22pt bold)
  - Color: Gray 900
  - 20pt horizontal padding
- [ ] Content sections (scrollable):
  - **Section 1: Original Text**
    - Header: "Original Clause" (Headline, Gray 900)
    - Text block: Gray 50 background, 1pt gray border, 12pt corner radius
    - Text: `clause.originalText` (Body font, Gray 800, monospaced SF Mono)
  - **Section 2: Plain-English Summary**
    - Header: "What This Means" (24pt top spacing)
    - Text: `clause.summary` (Body, Gray 700, line height 1.4)
  - **Section 3: Why This Is Risky**
    - Header: "Why This Is Risky" (Red 700 color)
    - Callout box: Red 50 background, 2pt Red 200 border, 12pt corner radius
    - Icon: `exclamationmark.triangle.fill` (Red 600, leading)
    - Text: Risk explanation (Body, Red 900)
  - **Section 4: Negotiation Guidance**
    - Header: "What to Negotiate" (Blue 600 color)
    - Guidance card: Blue 50 background, 2pt Blue 200 border
    - Numbered steps: `clause.negotiationGuidance` split by newlines (Body, Blue 900)
- [ ] "Copy Email Template" button (below guidance):
  - Icon: `doc.on.clipboard`, Text: "Copy Email Template"
  - Secondary style: White background, 2pt Blue 300 border, Blue text
  - Action: Copies pre-written email to clipboard → haptic feedback + toast "Copied to clipboard"
- [ ] All sections have 20pt horizontal padding
- [ ] VoiceOver reads sections sequentially

**Effort:** 3 hours  
**Dependencies:** 4.2

---

### Story 4.4: Clause List Filtering & Sorting

**Description:**  
Implement segmented control filtering (All/High/Medium/Low) and risk-level sorting for clause results list.

**Acceptance Criteria:**
- [ ] `ClauseResultsViewModel` created with:
  - `@Published var allClauses: [FlaggedClause]`
  - `@Published var selectedFilter: RiskFilter = .all`
  - `enum RiskFilter { case all, high, medium, low }`
  - `var filteredClauses: [FlaggedClause]` computed property
- [ ] `filteredClauses` computed property:
  - If `.all` → returns `allClauses` sorted by risk (high → medium → low)
  - If `.high` → returns only high-risk clauses
  - If `.medium` → returns only medium-risk clauses
  - If `.low` → returns only low-risk clauses
- [ ] Segmented control binds to `$viewModel.selectedFilter`
- [ ] Clause list updates automatically when filter changes
- [ ] Empty state shown if filtered list is empty:
  - Icon: `checkmark.circle` (Gray 300, 80pt)
  - Text: "No [risk level] clauses found"
  - Subtext: "Try selecting a different filter"
- [ ] Default sort order within each risk level: alphabetical by clause title
- [ ] Filter selection persists during session (resets on new scan)

**Effort:** 2 hours  
**Dependencies:** 4.1

---

### Story 4.5: Save Lease Flow (Name Prompt & SwiftData Save)

**Description:**  
Implement "Save" button action that prompts user for lease name and saves `LeaseScan` with flagged clauses to SwiftData.

**Acceptance Criteria:**
- [ ] "Save" button in `ClauseResultsView` triggers alert:
  - Title: "Save Lease"
  - Message: "Enter a name for this lease (e.g., apartment address)"
  - Text field with placeholder: "123 Main St Apt 4B"
  - Actions: "Save" / "Cancel"
- [ ] On "Save":
  - Create `Lease(address: userInput)` SwiftData object
  - Create `LeaseScan(extractedText: viewModel.extractedText)` object
  - Set `scan.flaggedClauses = viewModel.flaggedClauses`
  - Establish relationship: `lease.scans.append(scan)`
  - Insert `lease` into SwiftData `modelContext`
  - Save context
- [ ] Post-save:
  - Haptic feedback (success)
  - Toast notification: "✓ Lease saved to My Leases"
  - "Save" button changes to "Saved" (checkmark icon, green tint, disabled)
- [ ] Error handling:
  - Empty name → show error "Please enter a lease name"
  - SwiftData save failure → show alert "Failed to save lease, try again"
- [ ] Lease appears in "My Leases" list immediately (no refresh needed)
- [ ] Unit test: Save creates Lease and LeaseScan objects with correct relationships

**Effort:** 2 hours  
**Dependencies:** 1.2 (SwiftData models), 4.1

---

### Story 4.6: Share Report Button (Pro Feature Gate)

**Description:**  
Implement "Share Report" button that shows paywall for free users or generates PDF for Pro users.

**Acceptance Criteria:**
- [ ] "Share Report" button in `ClauseResultsView`:
  - Icon: `square.and.arrow.up` (free tier) OR `lock` (if free tier and not purchased)
  - Text: "Share Report"
  - Background: Blue 600 (full 48% width)
- [ ] Button action checks `PaywallService.shared.isPro`:
  - **If `isPro == false`:** Present paywall modal (Story 7.1)
  - **If `isPro == true`:** Generate PDF → open share sheet (Story 7.6)
- [ ] Free tier button shows lock icon overlay (subtle indicator)
- [ ] Tap on free tier button:
  - Brief scale animation (0.96 scale, 100ms)
  - Haptic feedback (light impact)
  - Paywall appears immediately
- [ ] Pro tier button:
  - Shows loading spinner during PDF generation
  - Disabled during generation
  - Opens share sheet when ready
- [ ] VoiceOver label:
  - Free tier: "Share Report, requires Pro upgrade"
  - Pro tier: "Share Report, exports PDF"

**Effort:** 1 hour  
**Dependencies:** 4.1, 1.3 (PaywallService), 7.1 (Paywall), 7.6 (PDF generation)

---

### Story 4.7: Empty State (No Clauses Flagged)

**Description:**  
Handle edge case where AI analysis returns zero flagged clauses with positive empty state UI.

**Acceptance Criteria:**
- [ ] `ClauseResultsView` checks `viewModel.flaggedClauses.isEmpty`
- [ ] If empty, show centered empty state instead of list:
  - Icon: `checkmark.seal.fill` (Green 600, 100pt)
  - Headline: "All Clear!" (Title 2, Gray 900)
  - Subtext: "This page doesn't contain any clauses that require attention. Your lease looks standard for these sections."
  - Background: Green 50 (subtle full-screen tint)
- [ ] Risk summary card updates:
  - Headline: "Risk Assessment"
  - Text: "✅ No significant issues found"
  - Background: Green 50
  - No risk badges shown
- [ ] Bottom action bar still visible:
  - "Save" button enabled (user can save scan even with no flags)
  - "Share Report" button disabled (gray, "No issues to report")
- [ ] More menu includes "Scan Another Page" option (suggest scanning additional pages)
- [ ] VoiceOver: "No risky clauses found on this page. This is a positive result."

**Effort:** 1 hour  
**Dependencies:** 4.1

---

### Story 4.8: Network Error Handling & Retry

**Description:**  
Handle network failures during AI analysis with clear error messaging and retry option.

**Acceptance Criteria:**
- [ ] `AnalysisService` throws `AnalysisError.networkFailure` on:
  - URLSession timeout (30 seconds)
  - No internet connection
  - HTTP 5xx server errors
- [ ] `ScanViewModel` catches network errors during `analyzeText()`
- [ ] Error alert shown in `AnalysisLoadingView`:
  - Title: "Analysis Failed"
  - Message: "We couldn't analyze this page. Check your connection and try again."
  - Actions: "Try Again" / "Cancel"
- [ ] "Try Again" action:
  - Retries `analyzeText()` with same extracted text (no re-OCR)
  - Shows loading view again
  - Tracks retry count (max 3 attempts)
  - After 3 failures → "Contact Support" button appears in alert
- [ ] "Cancel" action:
  - Returns to scan preview screen
  - Extracted text still available (user can save raw text or retry later)
- [ ] Offline detection:
  - Network reachability check before analysis
  - If offline → alert: "No internet connection. Connect to Wi-Fi or cellular and try again."
- [ ] VoiceOver announces error and available actions

**Effort:** 2 hours  
**Dependencies:** 3.6, 1.4 (AnalysisService)

---

## Epic 5: Scan History

**Goal:** Implement "My Leases" list, detail view, and lease management (save, delete).

**Dependencies:** Epic 4 (save flow), Epic 1 (SwiftData models)

---

### Story 5.1: My Leases List Screen (Empty State)

**Description:**  
Create "My Leases" list view with empty state shown when no leases saved.

**Design References:**
- UX Design mockup: `12-my-leases-empty.png`
- Screen 5.1 in ux-design.md

**Acceptance Criteria:**
- [ ] `Views/Lease/LeaseListView.swift` created with navigation bar:
  - Title: "My Leases"
  - Leading: Back button (returns to Home)
  - Trailing: More menu (ellipsis) → action sheet: "Sort by Date", "Sort by Address", "Cancel"
- [ ] Empty state (centered, shown if `@Query var leases: [Lease]` is empty):
  - Icon: `folder` (Gray 300, 100pt)
  - Headline: "No Saved Leases" (Title 2, Gray 900, 16pt below icon)
  - Subheadline: "Scan a lease and tap Save to keep it here" (Body, Gray 500, centered, max width 260pt)
- [ ] Empty state respects safe area insets
- [ ] VoiceOver: "No saved leases. Scan a lease and tap Save to add one here."
- [ ] Home screen "My Leases" button (navigation stack push)

**Effort:** 1 hour  
**Dependencies:** 1.1, 1.2 (SwiftData models)

---

### Story 5.2: LeaseRowCard Component & Populated List

**Description:**  
Create LeaseRowCard component and display saved leases in scrollable list sorted by date.

**Design References:**
- UX Design mockup: `13-my-leases-list.png`
- Screen 5.2, Components Library → LeaseRowCard

**Acceptance Criteria:**
- [ ] `Components/LeaseRowCard.swift` created with:
  - `struct LeaseRowCard: View`
  - Parameter: `lease: Lease`
- [ ] Card layout:
  - White background, 1pt Gray 200 border, 12pt corner radius
  - Padding: 16pt
  - Shadow: 0 1pt 4pt rgba(0,0,0,0.04)
- [ ] Content:
  - **Icon** (leading, top aligned):
    - SF Symbol: `doc.text.fill` (Blue 600, 32pt)
    - Circular background: Blue 50 fill, 48pt diameter
  - **Text stack** (beside icon, 12pt spacing):
    - **Address:** `lease.address` (Headline, Gray 900, max 2 lines)
    - **Metadata:** "Scanned [date] • [X] pages" (Callout, Gray 500)
    - **Risk summary:** "3 High • 5 Medium" (Footnote, color-coded, only non-zero counts)
  - **Chevron** (trailing): `chevron.right` (Gray 400, 16pt)
- [ ] `LeaseListView` populated list:
  - `@Query(sort: \Lease.createdAt, order: .reverse) var leases: [Lease]`
  - ForEach leases → `LeaseRowCard(lease: lease)`
  - 12pt spacing between cards
  - 16pt horizontal padding
- [ ] Tap navigation → `LeaseDetailView(lease: lease)`
- [ ] Accessibility: "Lease for [address], scanned on [date], [risk summary]"

**Effort:** 2 hours  
**Dependencies:** 1.2, 5.1

---

### Story 5.3: Swipe-to-Delete Lease

**Description:**  
Implement swipe-to-delete action on lease rows with confirmation alert.

**Acceptance Criteria:**
- [ ] `LeaseListView` ForEach rows support `.swipeActions(edge: .trailing)`:
  - Red background
  - Icon: `trash` (White, 20pt)
  - Label: "Delete"
- [ ] Swipe reveals delete button
- [ ] Tap delete → confirmation alert:
  - Title: "Delete Lease?"
  - Message: "This will permanently delete '[lease.address]' and all scanned pages. This cannot be undone."
  - Actions: "Delete" (destructive) / "Cancel"
- [ ] On "Delete" confirm:
  - Remove `lease` from SwiftData `modelContext`
  - SwiftData cascade delete removes all related `LeaseScan` objects
  - CloudKit sync (Pro users) deletes from iCloud
  - Haptic feedback (success)
  - Toast: "Lease deleted"
- [ ] Cancel dismisses alert (no action)
- [ ] If deleting last lease → empty state appears immediately
- [ ] VoiceOver: "Swipe left to delete, requires confirmation"

**Effort:** 2 hours  
**Dependencies:** 5.2

---

### Story 5.4: Lease Detail View (Individual Lease)

**Description:**  
Create detail screen showing lease metadata, risk summary, and all flagged clauses from scanned pages.

**Design References:**
- UX Design mockup: `14-lease-detail.png`
- Screen 5.3 in ux-design.md

**Acceptance Criteria:**
- [ ] `Views/Lease/LeaseDetailView.swift` created with navigation bar:
  - Title: `lease.address`
  - Leading: Back button (returns to My Leases)
  - Trailing: Share button (`square.and.arrow.up`) → shares PDF report (Pro only)
- [ ] Lease Info Card (top of scroll view):
  - White background, 2pt gray border, 16pt corner radius, 20pt padding
  - Margin: 16pt horizontal, 16pt top
  - **Address:** `lease.address` (Title 2, Gray 900)
  - **Metadata** (8pt below address):
    - Icon: `calendar` + Text: "Scanned [date]" (Callout, Gray 600)
    - Icon: `doc.text` + Text: "[X] pages scanned" (Callout, Gray 600)
    - 8pt spacing between items
  - **Risk summary** (16pt below metadata):
    - Horizontal stack: "3 High • 5 Medium • 2 Low" (small risk badges)
- [ ] Section header: "Flagged Clauses" (Title 3, Gray 900, 24pt below card)
- [ ] Clause list (scrollable):
  - Flatten all clauses from `lease.scans.flatMap { $0.flaggedClauses }`
  - Each item: `ClauseCard` component
  - Sorted by risk level (High → Medium → Low)
  - 12pt spacing, 16pt horizontal padding
- [ ] Bottom action bar (fixed, 80pt height):
  - "Share Report" button (full width, Blue 600, share icon)
  - Pro gate: Shows paywall if free tier (Story 7.1)
- [ ] Tap clause card → opens `ClauseDetailView` modal (Story 4.3)

**Effort:** 2 hours  
**Dependencies:** 5.2, 4.2 (ClauseCard)

---

### Story 5.5: Sort Leases (Date vs Address)

**Description:**  
Implement sorting options for lease list (sort by date or address alphabetically).

**Acceptance Criteria:**
- [ ] `LeaseListViewModel` created with:
  - `@Published var sortOption: SortOption = .date`
  - `enum SortOption { case date, address }`
- [ ] More menu (ellipsis) in `LeaseListView` shows action sheet:
  - "Sort by Date" (checkmark if selected)
  - "Sort by Address" (checkmark if selected)
  - "Cancel"
- [ ] Selecting option updates `viewModel.sortOption`
- [ ] `@Query` descriptor updates based on sort option:
  - `.date` → `sort: \Lease.createdAt, order: .reverse` (newest first)
  - `.address` → `sort: \Lease.address, order: .forward` (A-Z)
- [ ] List re-renders automatically when sort changes
- [ ] Sort preference persists during session (UserDefaults optional for Phase 2)
- [ ] VoiceOver announces: "Sort option changed to [Date/Address]"

**Effort:** 2 hours  
**Dependencies:** 5.2

---

### Story 5.6: Home Screen with Saved Leases

**Description:**  
Update Home screen to show scan summary card and quick access to recent leases when user has saved data.

**Design References:**
- UX Design mockup: `06-home-with-leases.png`
- Screen 2.2 in ux-design.md

**Acceptance Criteria:**
- [ ] `Views/Home/HomeView.swift` checks `@Query var leases: [Lease]` count
- [ ] If `leases.isEmpty` → show empty state (Story 2.1 design)
- [ ] If `!leases.isEmpty` → show populated state:
  - **Scan Summary Card** (top, below nav bar):
    - Gradient background (Blue 600 → Blue 700)
    - 20pt corner radius, 20pt padding, 16pt margin
    - Icon: `doc.text.viewfinder` (White, 32pt, leading)
    - Text stack:
      - Title: "Free Scans Remaining" (Callout, White/80%)
      - Value: "[X] of 5" (Title 1, White, bold)
    - "Go Pro" button (trailing):
      - Small button (36pt height)
      - Background: White/20% opacity
      - Text: "Go Pro" (White)
      - Action: Opens paywall
  - **Section header:** "My Leases" (Title 3, Gray 900, 24pt top padding)
  - **Lease list preview:**
    - First 3 recent leases shown (sorted by date, newest first)
    - Each: `LeaseRowCard` component (12pt spacing)
    - "View All" button (bottom) → navigates to full `LeaseListView`
- [ ] Floating Action Button (FAB, bottom right):
  - Icon: `plus.circle.fill` (32pt)
  - Background: Blue 600
  - Size: 64pt diameter
  - Shadow: 0 4pt 12pt rgba(37,99,235,0.3)
  - Position: Trailing 24pt, bottom 32pt from safe area
  - Action: Opens camera scan view
- [ ] Settings gear icon (trailing nav bar) → opens Settings modal

**Effort:** 3 hours  
**Dependencies:** 5.2, 6.1 (scan count tracking)

---

## Epic 6: Free Tier

**Goal:** Implement scan count tracking and free tier limit enforcement (5 scans).

**Dependencies:** Epic 3 (scanning), Epic 1 (PaywallService)

---

### Story 6.1: Scan Count Tracking (UserDefaults)

**Description:**  
Track scan count in UserDefaults, increment on each successful scan, and display remaining scans to user.

**Acceptance Criteria:**
- [ ] `Models/UserDefaultsKey.swift` enum extended with:
  - `static let scanCount = "scanCount"`
- [ ] `Services/ScanCountManager.swift` created with:
  - `@Observable final class ScanCountManager`
  - `var scanCount: Int` (bound to UserDefaults)
  - `var scansRemaining: Int` computed property: `max(0, 5 - scanCount)`
  - `var hasReachedLimit: Bool` computed property: `scanCount >= 5`
  - `func incrementScanCount()`
  - `func resetScanCount()` (for testing or Pro unlock)
- [ ] `incrementScanCount()` called after successful OCR extraction (Story 3.4)
- [ ] `scanCount` increments on:
  - Camera capture + OCR complete (Story 3.6)
  - Photo import + OCR complete (Story 3.2)
- [ ] Does NOT increment on:
  - Retake photo (before OCR)
  - Analysis failure (OCR succeeded but API failed)
  - Duplicate scan (same lease page scanned twice) — acceptable for MVP
- [ ] Home screen scan summary card shows: "[scansRemaining] of 5" scans left
- [ ] Unit test: `incrementScanCount()` updates UserDefaults correctly

**Effort:** 2 hours  
**Dependencies:** 1.1, 3.4

---

### Story 6.2: Free Tier Limit Enforcement (Blocking Paywall)

**Description:**  
Block scanning after 5th scan with non-dismissible paywall until user upgrades to Pro.

**Acceptance Criteria:**
- [ ] Before opening camera (Story 3.1), check `ScanCountManager.shared.hasReachedLimit`
- [ ] If `hasReachedLimit == true`:
  - Do NOT open camera
  - Present paywall modal immediately (Story 7.1)
  - Paywall presented with `.fullScreenCover`, non-dismissible (no close button)
  - Paywall headline: "You've Reached Your Free Scan Limit"
  - Paywall subheadline: "Upgrade to Pro for unlimited scanning"
- [ ] If `hasReachedLimit == false`:
  - Open camera normally
  - Continue scan flow
- [ ] After successful Pro purchase:
  - `ScanCountManager.resetScanCount()` called
  - OR `hasReachedLimit` check ignores count if `PaywallService.isPro == true`
- [ ] Free tier limit applies to:
  - Camera scans (Story 3.1)
  - Photo imports (Story 3.2)
- [ ] Pro users bypass limit check entirely (infinite scans)
- [ ] VoiceOver announces: "Free scan limit reached. Upgrade to Pro to continue scanning."

**Effort:** 1 hour  
**Dependencies:** 6.1, 1.3 (PaywallService), 7.1 (Paywall)

---

### Story 6.3: Debug Scan Count Reset (DEBUG Builds Only)

**Description:**  
Add debug-only button in Settings to reset scan count for testing without purchasing Pro.

**Acceptance Criteria:**
- [ ] `Views/Settings/SettingsView.swift` includes debug section:
  - `#if DEBUG` conditional compilation
  - Section header: "Developer" (Footnote, Gray 500)
  - Row: "🔓 Reset Scan Count" button
  - Action: `ScanCountManager.shared.resetScanCount()`
  - Haptic feedback + toast: "Scan count reset to 0"
- [ ] Debug section appears ONLY in DEBUG builds (not production)
- [ ] Row style: Standard iOS settings row (white bg, gray border, 16pt padding)
- [ ] Reset action:
  - Sets `scanCount = 0` in UserDefaults
  - Updates UI immediately (Home screen summary card refreshes)
- [ ] Does NOT unlock Pro features (use separate Pro debug bypass for that)
- [ ] VoiceOver: "Reset scan count, developer tool"

**Effort:** 30 minutes  
**Dependencies:** 6.1, 8.1 (Settings view)

---

## Epic 7: Paywall & Pro Features

**Goal:** Implement StoreKit 2 paywall, purchase flow, PDF export, and iCloud sync.

**Dependencies:** Epic 1 (PaywallService), Epic 4 (analysis results)

---

### Story 7.1: Paywall UI (3-Tier Pricing)

**Description:**  
Create paywall modal with 3 pricing tiers (Annual, Monthly, Lifetime) displayed as cards with feature lists.

**Design References:**
- UX Design mockup: `15-paywall.png`
- Screen 6.1 in ux-design.md

**Acceptance Criteria:**
- [ ] `Views/Paywall/PaywallView.swift` created (presented as full-screen modal)
- [ ] Header:
  - Close button (top leading, only if non-blocking context, otherwise hidden)
  - Title: "Unlock Unlimited Scans" (Large Title, Gray 900, 48pt top padding)
  - Subtitle: "Choose the plan that works for you" (Body, Gray 600, 8pt below title)
- [ ] Pricing cards (vertical stack, scrollable, 16pt spacing):
  - **Card 1: Annual (Hero)**
    - "BEST VALUE" badge (Amber 500 bg, White text, top right corner)
    - Gradient background (Blue 600 → Blue 700)
    - 3pt Amber 400 border (highlighted)
    - 20pt corner radius, 24pt padding
    - Shadow: 0 8pt 24pt rgba(37,99,235,0.25)
    - Content:
      - Plan name: "Annual" (Title 2, White)
      - Price: "$19.99/year" (Title 1, White, 34pt)
      - Equivalent: "$1.67/month" (Callout, White/80%)
      - Badge: ⭐ "Most popular" (Amber 200 text)
      - CTA: "Start Annual Plan" button (White bg, Blue text, 56pt height)
  - **Card 2: Monthly**
    - White bg, 2pt Gray 200 border, 20pt corner radius
    - Plan: "Monthly", Price: "$3.99/month"
    - Description: "Billed monthly, cancel anytime"
    - CTA: "Start Monthly Plan" (Gray 100 bg, Gray 700 text)
  - **Card 3: Lifetime**
    - White bg, 2pt Gray 200 border
    - Plan: "Lifetime", Price: "$29.99"
    - Description: "One-time purchase, yours forever"
    - Label: ✓ "Best for frequent movers" (Green 600 icon)
    - CTA: "Buy Lifetime Access"
- [ ] Feature list (below cards, 32pt spacing):
  - Header: "All plans include:" (Headline, Gray 900)
  - Items (vertical stack, 12pt spacing):
    - ✓ "Unlimited lease scans"
    - ✓ "Save unlimited leases"
    - ✓ "iCloud sync across devices"
    - ✓ "Export full reports as PDF"
    - ✓ "Early access to new features"
  - Each item: Checkmark icon (Blue, 20pt) + text (Body, Gray 700)
- [ ] Footer (bottom, 32pt spacing):
  - "Restore Purchases" button (Callout, Blue, centered, 44pt tap target)
  - Legal links: "Terms of Service • Privacy Policy" (Footnote, Gray 500)

**Effort:** 3 hours  
**Dependencies:** 1.3 (PaywallService)

---

### Story 7.2: StoreKit 2 Purchase Flow

**Description:**  
Implement purchase action for all 3 tiers with loading states, error handling, and success feedback.

**Acceptance Criteria:**
- [ ] `PaywallService` extended with:
  - `func purchase(_ product: Product) async throws -> Bool`
- [ ] `purchase()` method:
  - Calls `product.purchase()`
  - Handles `PurchaseResult`:
    - `.success(let verification)` → verify transaction, set `isPro = true`, call `tx.finish()`
    - `.userCancelled` → return false (no error)
    - `.pending` → show "Purchase pending parental approval" message, return false
  - Throws error on verification failure or unknown result
- [ ] Paywall view button actions:
  - "Start Annual Plan" → `purchase(annualProduct)`
  - "Start Monthly Plan" → `purchase(monthlyProduct)`
  - "Buy Lifetime Access" → `purchase(lifetimeProduct)`
- [ ] Loading state during purchase:
  - Button shows spinner, text "Processing..."
  - Button disabled
  - No other buttons tappable
- [ ] Success:
  - Dismiss paywall automatically
  - Haptic feedback (success)
  - Toast: "🎉 Pro unlocked!"
  - Unlock features immediately (no app restart required)
- [ ] Error handling:
  - Alert: "Purchase Failed" / "Unable to complete purchase. Please try again."
  - Actions: "Try Again" / "Cancel"
- [ ] VoiceOver announces purchase status changes

**Effort:** 3 hours  
**Dependencies:** 7.1, 1.3

---

### Story 7.3: Restore Purchases Flow

**Description:**  
Implement "Restore Purchases" button with StoreKit 2 sync and entitlement re-check.

**Acceptance Criteria:**
- [ ] `PaywallService` extended with:
  - `func restorePurchases() async throws`
- [ ] `restorePurchases()` method:
  - Calls `AppStore.sync()`
  - Calls `await checkEntitlements()`
  - Updates `isPro` state based on verified transactions
- [ ] "Restore Purchases" button (footer of paywall):
  - Action: `Task { await paywallService.restorePurchases() }`
  - Loading state: Shows spinner during restore
  - Disabled during restore
- [ ] Success (prior purchase found):
  - `isPro = true` updated
  - Dismiss paywall
  - Haptic feedback + toast: "✓ Purchases restored"
- [ ] Success (no prior purchase found):
  - Alert: "No Purchases Found" / "You haven't purchased MoveProof Pro yet."
  - Action: "OK"
- [ ] Error handling:
  - Alert: "Restore Failed" / "Unable to restore purchases. Check your internet connection and try again."
  - Actions: "Try Again" / "Cancel"
- [ ] VoiceOver: "Restore purchases button, checks App Store for prior purchases"

**Effort:** 2 hours  
**Dependencies:** 7.1, 1.3

---

### Story 7.4: Pro Status UI & Debug Bypass

**Description:**  
Display Pro status in Settings and add debug bypass for testing Pro features without purchasing.

**Acceptance Criteria:**
- [ ] Settings screen (Story 8.1) "Account" section shows:
  - **If Pro:**
    - Gradient card (Blue 600 → Blue 700, 16pt corner radius, 20pt padding)
    - Icon: `star.circle.fill` (White, 32pt, leading)
    - Text: "MoveProof Pro" (Title 3, White)
    - Subtext: "Active" (Callout, White/80%)
    - Badge: "PRO" (White/20% bg, White text, trailing)
  - **If Free:**
    - White bg row
    - Icon: `person.circle` (Gray 500, 28pt, leading)
    - Text: "Free Plan" (Body, Gray 900)
    - "Upgrade" button (trailing, 32pt height, Blue bg, White text)
    - Action: Opens paywall
- [ ] Debug bypass (DEBUG builds only):
  - Settings "Developer" section row: "🔓 Unlock Pro (Debug)"
  - Action: `PaywallService.shared.bypassPaywall()`
  - `bypassPaywall()` method: `isPro = true` (memory only, resets on app restart)
  - UserDefaults key: `UserDefaultsKey.debugProUnlocked` (optional persistence)
  - Haptic feedback + toast: "Pro unlocked (debug mode)"
- [ ] Pro status updates immediately in UI after purchase or debug bypass
- [ ] VoiceOver: "MoveProof Pro, active subscription" / "Free plan, tap Upgrade"

**Effort:** 2 hours  
**Dependencies:** 1.3, 8.1 (Settings)

---

### Story 7.5: iCloud Sync Toggle (Pro Feature)

**Description:**  
Add iCloud sync toggle in Settings (Pro-only) that enables/disables CloudKit sync.

**Acceptance Criteria:**
- [ ] Settings "Storage" section includes:
  - "iCloud Sync" toggle row
  - Subtitle: "Sync leases across devices"
  - Disabled if `isPro == false` (gray, non-interactive)
  - Enabled if `isPro == true`
- [ ] Toggle state bound to UserDefaults: `iCloudSyncEnabled`
- [ ] When toggled ON:
  - Initialize `NSPersistentCloudKitContainer` if not already
  - SwiftData models start syncing to CloudKit
  - Toast: "iCloud sync enabled"
- [ ] When toggled OFF:
  - Stop CloudKit sync (keep local data)
  - Toast: "iCloud sync disabled"
- [ ] If user not signed into iCloud:
  - Toggle disabled
  - Subtitle: "Sign in to iCloud in Settings to enable sync"
  - Alert on tap: "iCloud Required" / "Sign in to iCloud to sync your leases across devices."
- [ ] CloudKit sync status (optional, Phase 2):
  - Label below toggle: "Last synced 2 minutes ago" (gray text)
  - Updates automatically when sync completes
  - Error state: "Sync failed — tap to retry" (red text)
- [ ] VoiceOver: "iCloud sync, toggle, currently enabled, syncs leases across devices"

**Effort:** 2 hours  
**Dependencies:** 7.4, 1.2 (SwiftData models), 8.1 (Settings)

---

### Story 7.6: PDF Report Generation (Pro Feature)

**Description:**  
Generate PDF report from lease data using UIGraphicsPDFRenderer with formatted layout, risk-coded clauses, and legal disclaimer.

**Acceptance Criteria:**
- [ ] `Services/PDFExportService.swift` created with:
  - `static func generatePDF(for lease: Lease) async -> Data`
- [ ] PDF layout (US Letter: 612 × 792pt):
  - **Header** (every page):
    - Title: "MoveProof Lease Analysis Report" (Title 1, Gray 900)
    - Lease address (Title 2, Gray 700)
    - Scan date: "Analyzed: [date]" (Subheadline, Gray 500)
  - **Flagged clauses** (grouped by risk level):
    - Section headers: "High Risk Issues" (Red 700), "Medium Risk Issues" (Amber 700), "Low Risk Issues" (Green 700)
    - Each clause rendered as card:
      - Risk badge (colored background, icon, label)
      - Original text (monospaced font, gray box)
      - Summary (body text)
      - Negotiation guidance (bullet points or numbered list)
    - 20pt spacing between clauses
  - **Footer** (every page):
    - Text: "Generated by MoveProof — Educational purposes only, not legal advice"
    - Font: Footnote (11pt), Gray 500
    - Position: Bottom 24pt margin
- [ ] `generatePDF()` implementation:
  - Create `UIGraphicsPDFRenderer(bounds: pageRect)`
  - Render `pdfData { context in ... }`
  - For each clause: Draw text and shapes using Core Graphics
  - Handle pagination (start new page if content exceeds 792pt height)
- [ ] Return PDF as `Data` object
- [ ] Share sheet integration:
  - "Share Report" button (Stories 4.6, 5.4) calls `generatePDF()`
  - Shows loading spinner during generation
  - Opens `UIActivityViewController` with PDF data
  - Suggested filename: "[Lease Address] - MoveProof Report.pdf"
- [ ] Error handling:
  - PDF generation failure → alert "Failed to generate PDF, try again"
- [ ] Performance: <2 seconds for typical 25-page lease (50 clauses)

**Effort:** 3 hours  
**Dependencies:** 1.2 (Lease model), 7.4 (Pro gate)

---

### Story 7.7: Share Sheet Integration

**Description:**  
Implement native iOS share sheet for PDF export with common sharing destinations (Messages, Mail, AirDrop).

**Acceptance Criteria:**
- [ ] `Components/ShareSheet.swift` created:
  - `struct ShareSheet: UIViewControllerRepresentable`
  - Parameters: `items: [Any]` (PDF data), `onDismiss: () -> Void`
- [ ] `UIActivityViewController` wrapped with:
  - `activityItems: items` (array of Data objects)
  - `applicationActivities: nil` (default system activities only)
- [ ] Share sheet presentation:
  - Triggered by "Share Report" button (Stories 4.6, 5.4)
  - Presents modally (sheet style on iPhone, popover on iPad)
  - Default activities: Messages, Mail, AirDrop, Save to Files, Print
  - Suggested filename included in share metadata
- [ ] Dismissal:
  - User selects activity → share sheet dismisses → calls `onDismiss()`
  - User cancels → sheet dismisses → no action
- [ ] Haptic feedback on share completion (light impact)
- [ ] VoiceOver: "Share report, opens share sheet with PDF"
- [ ] Unit test: Mock PDF data generates valid UIActivityViewController

**Effort:** 1 hour  
**Dependencies:** 7.6

---

### Story 7.8: Pro Feature Unlock Flow

**Description:**  
Ensure all Pro features unlock immediately after successful purchase without app restart.

**Acceptance Criteria:**
- [ ] After `PaywallService.isPro` changes to `true`:
  - Home screen scan summary card updates: "Unlimited scans" (no "X of 5")
  - "Share Report" buttons show unlock icon (no lock)
  - Settings shows Pro status card (gradient, "Active")
  - iCloud Sync toggle becomes enabled
- [ ] Pro features accessible immediately:
  - Scan limit check bypasses count (`hasReachedLimit` returns false for Pro users)
  - PDF generation enabled (no paywall on "Share Report")
  - iCloud sync toggle interactive
- [ ] No app restart required for feature unlock
- [ ] Pro status persists across app restarts (StoreKit 2 entitlements verified on launch)
- [ ] UI updates use `@Published` or `@Observable` reactive state (SwiftUI auto-refreshes)
- [ ] Unit test: Setting `isPro = true` unlocks all Pro-gated UI elements

**Effort:** 1 hour  
**Dependencies:** 7.2, 7.4, 7.5, 7.6

---

## Epic 8: Settings & Legal

**Goal:** Implement Settings screen with About, Privacy Policy, Terms of Service, and debug tools.

**Dependencies:** Epic 1 (foundation)

---

### Story 8.1: Settings Screen UI

**Description:**  
Create Settings modal with grouped sections (Account, Subscription, Storage, About, Advanced).

**Design References:**
- UX Design mockup: `16-settings.png`
- Screen 7.1 in ux-design.md

**Acceptance Criteria:**
- [ ] `Views/Settings/SettingsView.swift` created (presented as modal sheet)
- [ ] Navigation bar:
  - Title: "Settings"
  - Leading: Close button (`xmark`) → dismisses modal
- [ ] **Section: Account** (Pro status card or free tier row, see Story 7.4)
- [ ] **Section: Subscription** (Pro users only):
  - Header: "Subscription" (Footnote, Gray 500)
  - Row: "Manage Subscription" → opens App Store subscription management
    - Deep link: `URL(string: "https://apps.apple.com/account/subscriptions")`
  - Row: "Restore Purchases" → calls `restorePurchases()` (Story 7.3)
- [ ] **Section: Storage**:
  - Row: "iCloud Sync" toggle (Story 7.5)
  - Row: "Clear Cache" (destructive action)
    - Subtitle: "Frees up [X] MB" (dynamic size calculation)
    - Action: Confirmation alert → deletes temporary files
- [ ] **Section: About**:
  - Row: "Privacy Policy" → opens web view (placeholder URL)
  - Row: "Terms of Service" → opens web view (placeholder URL)
  - Row: "Contact Support" → opens mail compose sheet (mailto:support@moveproof.com)
  - Row: "Rate MoveProof" → triggers `SKStoreReviewController.requestReview()`
  - Row: "Version" → static text (non-tappable)
    - Value: "1.0.0 (Build 1)" (trailing, Gray 500)
- [ ] **Section: Advanced** (DEBUG only):
  - Row: "🔓 Unlock Pro (Debug)" (Story 7.4)
  - Row: "Reset Onboarding" → clears `hasSeenOnboarding` flag
  - Row: "Clear All Data" → confirmation alert → deletes all leases
- [ ] Row style (standard iOS settings):
  - White background, 1pt gray border bottom
  - 16pt horizontal padding, 44pt minimum height
  - Icon (leading, optional): 28pt, colored
  - Text: Body font, Gray 900
  - Subtitle (optional): Callout, Gray 500, below text
  - Accessory (trailing): Chevron / Toggle / Value text

**Effort:** 3 hours  
**Dependencies:** 7.4 (Pro status), 7.5 (iCloud toggle)

---

### Story 8.2: Legal Pages (Privacy Policy & Terms of Service)

**Description:**  
Create web view wrapper for displaying Privacy Policy and Terms of Service URLs.

**Acceptance Criteria:**
- [ ] `Views/Settings/WebView.swift` created:
  - `struct WebView: UIViewRepresentable`
  - Parameter: `url: URL`
  - Wraps `WKWebView` for displaying web content
- [ ] Navigation bar:
  - Title: "Privacy Policy" / "Terms of Service" (dynamic)
  - Leading: Back button (returns to Settings)
- [ ] Web view loads URL:
  - Privacy Policy: `https://moveproof.com/privacy` (placeholder)
  - Terms of Service: `https://moveproof.com/terms` (placeholder)
- [ ] Loading state: Shows spinner while web content loads
- [ ] Error handling:
  - Network failure → shows error view "Unable to load page"
  - Retry button → reloads web view
- [ ] Links within web view open in Safari (external links)
- [ ] VoiceOver: "Privacy Policy web view" / "Terms of Service web view"
- [ ] For MVP: Use placeholder URLs (PL to provide final URLs before launch)

**Effort:** 2 hours  
**Dependencies:** 8.1

---

### Story 8.3: Contact Support (Mail Compose)

**Description:**  
Implement "Contact Support" action that opens mail compose sheet with pre-filled template.

**Acceptance Criteria:**
- [ ] "Contact Support" row in Settings opens `MFMailComposeViewController`
- [ ] Pre-filled email template:
  - **To:** support@moveproof.com
  - **Subject:** "MoveProof Support Request"
  - **Body:**
    ```
    Describe your issue or question here:

    ---
    App Version: [1.0.0 (Build 1)]
    iOS Version: [iOS 18.0]
    Device: [iPhone 15 Pro]
    Pro Status: [Free/Pro]
    ```
  - System info auto-populated using `UIDevice` APIs
- [ ] If mail not configured on device:
  - Alert: "Mail Not Set Up" / "Please configure Mail app or email support@moveproof.com directly."
  - Action: "OK"
- [ ] Mail compose sheet presented modally
- [ ] User can edit body, add attachments, send or cancel
- [ ] On send → dismiss sheet, show toast "Email sent"
- [ ] On cancel → dismiss sheet, no action
- [ ] VoiceOver: "Contact Support, opens email compose with pre-filled template"

**Effort:** 1 hour  
**Dependencies:** 8.1

---

### Story 8.4: Rate MoveProof (SKStoreReviewController)

**Description:**  
Implement "Rate MoveProof" action using iOS native review prompt.

**Acceptance Criteria:**
- [ ] "Rate MoveProof" row in Settings triggers:
  - `SKStoreReviewController.requestReview()`
- [ ] iOS review prompt appears (system-managed):
  - Shows up to 3 times per year (Apple limit)
  - User can rate 1-5 stars, write review, or dismiss
- [ ] No custom UI (uses Apple's native prompt)
- [ ] Prompt only appears in production builds (not in simulator/DEBUG)
- [ ] If prompt already shown 3 times (Apple limit):
  - Fallback: Deep link to App Store review page
  - URL: `https://apps.apple.com/app/id[APP_ID]?action=write-review`
- [ ] VoiceOver: "Rate MoveProof, opens App Store review prompt"
- [ ] Unit test: Mock SKStoreReviewController call (verify method invoked)

**Effort:** 1 hour  
**Dependencies:** 8.1

---

### Story 8.5: Debug Tools (Reset Onboarding, Clear All Data)

**Description:**  
Implement debug-only actions for resetting onboarding and clearing all SwiftData.

**Acceptance Criteria:**
- [ ] Settings "Advanced" section (DEBUG only) includes:
  - Row: "Reset Onboarding"
    - Action: Sets `hasSeenOnboarding = false` in UserDefaults
    - Haptic feedback + toast: "Onboarding reset"
    - Next app launch shows onboarding flow
  - Row: "Clear All Data" (destructive)
    - Action: Confirmation alert:
      - Title: "Delete All Leases?"
      - Message: "This will permanently delete all scanned leases and data. This cannot be undone."
      - Actions: "Delete All" (destructive) / "Cancel"
    - On confirm:
      - Delete all `Lease` objects from SwiftData
      - SwiftData cascade delete removes all `LeaseScan` objects
      - CloudKit sync (Pro users) deletes from iCloud
      - Reset `scanCount` to 0
      - Haptic feedback + toast: "All data cleared"
- [ ] Debug section only appears in DEBUG builds:
  - `#if DEBUG ... #endif` conditional compilation
- [ ] Clear all data resets app to fresh install state (except onboarding flag)
- [ ] VoiceOver: "Reset onboarding, developer tool" / "Clear all data, requires confirmation"

**Effort:** 1 hour  
**Dependencies:** 8.1, 1.2 (SwiftData)

---

## Summary

**Total Stories:** 46  
**Estimated Hours:** 96 hours  
**Sprint Duration:** 6-8 weeks (40-50 stories target met)

**Readiness:**
- ✅ Story count reconciled (46 vs original 68, consolidated into larger slices)
- ✅ PDF generation approach documented (native UIGraphicsPDFRenderer)
- ✅ Scan history limits clarified (unlimited local storage, Pro adds sync)
- ✅ All stories follow `Story {N}.{M}: {Title}` format
- ✅ Acceptance criteria are testable checkboxes
- ✅ Effort estimates 1-3 hours per story
- ✅ Dependencies clearly specified

**Next Steps:**
1. ✅ PL reviews epics.md
2. ⏳ PL spawns Amelia (Implementation) → implements stories sequentially
3. ⏳ Murat (Test Writer) writes flow tests for critical paths
4. ⏳ Kelly (QA) runs checklist, files bugs
5. ⏳ Phil (Deployment) ships to TestFlight → App Store

---

**Story Writer:** Bob (Scrum Master, iOS Factory)  
**Date:** 2026-02-28  
**Status:** ✅ Ready for Implementation

**End of Epics Document**
