# MoveProof — Architecture Document

**Project ID:** moveproof-2026-02-24  
**Platform:** iOS  
**Min OS:** iOS 18.0  
**Architect:** Winston  
**Created:** 2026-02-28

---

## Executive Summary

MoveProof is a local-first iOS app that uses on-device OCR (Apple Vision framework) to extract text from lease documents, then sends that text to a stateless edge function for AI-powered clause analysis. All user data lives on-device (SwiftData) with optional iCloud sync for Pro users (CloudKit). No traditional backend required — just a single stateless edge function for AI analysis.

**Key Architecture Decisions:**
- **No Supabase backend** — PRD explicitly states local-first with CloudKit sync
- **Apple Vision OCR** — On-device, free, privacy-preserving
- **Stateless Edge Function** — Single endpoint for AI analysis (text in, JSON out)
- **StoreKit 2 Native** — No RevenueCat, direct Apple IAP integration
- **CloudKit for Sync** — Free, Apple-native, E2E encrypted

---

## 1. Tech Stack

All choices follow `docs/core/platform/ios/tech-stack.md` with zero deviations.

### Core Framework
| Layer | Choice | Rationale |
|-------|--------|-----------|
| **Language** | Swift 6.0 | Strict concurrency enabled, latest stable |
| **Framework** | SwiftUI | Declarative UI, native iOS components |
| **Min OS** | iOS 18.0 | Vision framework improvements, @Observable support |
| **Package Manager** | SPM | Swift Package Manager (no CocoaPods) |
| **Project Gen** | XcodeGen | `project.yml` → `.xcodeproj`, version-controllable |

### Local Data & Sync
| Layer | Choice | Rationale |
|-------|--------|-----------|
| **Persistence** | SwiftData | `@Model` classes, iOS 17+ modern API |
| **Cloud Sync** | CloudKit | Free, Apple-native, Pro tier only |
| **Simple Prefs** | UserDefaults | Scan count, `hasSeenOnboarding`, feature flags |
| **Secrets** | Keychain | Not needed for MVP (no user auth tokens) |

**ADR: SwiftData + CloudKit Instead of Supabase**
- **Context:** PRD specifies "No Supabase backend" and "local-first data + CloudKit Pro sync"
- **Decision:** Use SwiftData for local storage, CloudKit for cross-device sync (Pro tier)
- **Rationale:**
  - No server-side user accounts required (free tier = local only, Pro = iCloud sync)
  - Eliminates ongoing backend costs (CloudKit is free for reasonable usage)
  - Reduces API surface area (no REST endpoints to secure)
  - Aligns with Apple ecosystem (Sign in with Apple + iCloud = seamless UX)
- **Consequences:**
  - No web version without adding Supabase later (acceptable for MVP)
  - Free tier limits enforced client-side (acceptable fraud risk for $9.99 product)
  - CloudKit requires user to be signed into iCloud (99%+ of iOS users)

### Backend Services
| Layer | Choice | Rationale |
|-------|--------|-----------|
| **AI Analysis** | Vercel/Cloudflare Edge Function | Stateless, single endpoint, sub-100ms cold start |
| **Payments** | StoreKit 2 (native) | Direct Apple IAP, no 3rd-party SDK |
| **Analytics** | None (MVP) | Add post-launch if needed |

**ADR: Edge Function (Not Full Backend)**
- **Context:** AI clause analysis requires sending text to GPT-4/Claude API with secret key
- **Decision:** Deploy single stateless edge function (Vercel or Cloudflare)
- **Rationale:**
  - Analysis is stateless (text in, JSON out, no database writes)
  - No user accounts or authentication needed (app is the only client)
  - Cheaper than Supabase project ($0 at low volume, vs. $25/mo)
  - Faster cold starts (sub-100ms vs. Supabase function spin-up)
  - Simplifies deployment (single file, environment variables for API key)
- **Consequences:**
  - No built-in rate limiting (acceptable for MVP; implement if abused)
  - No user-specific analysis history server-side (stored locally via SwiftData)
  - Must implement basic input validation (text length limits, sanitization)

### Testing
| Layer | Choice | Rationale |
|-------|--------|-----------|
| **Unit Tests** | Swift Testing | `@Test`, `@Suite`, modern API (not XCTest) |
| **UI Tests** | XCUITest | Native framework, accessibility-focused |
| **Test Runner** | `xcodebuild test` | CLI-first, CI-friendly |

### OCR & AI
| Layer | Choice | Rationale |
|-------|--------|-----------|
| **OCR Engine** | Apple Vision Framework | On-device, free, no API costs, privacy-preserving |
| **AI Model** | GPT-4 Turbo or Claude 3.5 Sonnet | Via edge function, cost-optimized (text-only) |

**ADR: Apple Vision (Not Google ML Kit or Tesseract)**
- **Context:** Need high-accuracy OCR for typed lease text
- **Decision:** Use Apple Vision framework (`VNRecognizeTextRequest`)
- **Rationale:**
  - Native iOS framework (no 3rd-party SDK)
  - On-device processing (no network calls, privacy-friendly)
  - Free (no per-scan API costs)
  - High accuracy on typed text (>95% per PRD requirement)
  - Handles perspective correction and document edge detection
- **Consequences:**
  - iOS-only (not portable to Android)
  - Requires iOS 13+ (met by 18.0 min OS)
  - Best performance on A12+ chips (iPhone XS and newer)

**ADR: GPT-4 Turbo vs. Claude 3.5 Sonnet**
- **Context:** Edge function needs to call AI API for clause analysis
- **Decision:** Choose GPT-4 Turbo (pending cost/latency testing in Winston phase)
- **Rationale (Provisional):**
  - GPT-4 Turbo: $0.01/1K input tokens, 3-5 sec latency for 1K tokens
  - Claude 3.5 Sonnet: $0.003/1K input tokens, 2-4 sec latency
  - Typical lease page = 500-1000 tokens → $0.005-0.01 per scan
  - Both meet <5 sec latency requirement
- **Final Selection Criteria:**
  - Run side-by-side test with 10 sample leases
  - Measure: accuracy (clause identification), latency, cost
  - Document final choice in edge function README
- **Consequences:**
  - Vendor lock-in mitigated by edge function abstraction (swap model without app changes)

**ADR: PDF Generation — UIGraphicsPDFRenderer (Native)**
- **Context:** Users need to export analyzed lease results as PDF for sharing/printing
- **Decision:** Use native `UIGraphicsPDFRenderer` with SwiftUI views rendered as UIKit
- **Rationale:**
  - **Zero third-party dependencies** — No external libraries to maintain or security-audit
  - **Full layout control** — Native UIKit/Core Graphics API for precise positioning
  - **Standard iOS pattern** — Apple-recommended approach for PDF generation from views
  - **No licensing concerns** — No GPL/LGPL libraries that complicate App Store submission
  - **Proven reliability** — System framework with OS-level bug fixes and updates
- **Alternatives Considered:**
  - **PDFKit** — Read-only/viewer framework, no programmatic document creation
  - **Third-party libs (SwiftPDF, TPPDF)** — Adds dependency bloat, unclear maintenance
  - **WebView → PDF** — Clunky, requires HTML templating, larger memory footprint
- **Consequences:**
  - **Pro:** Native performance, no external dependencies, full Apple ecosystem integration
  - **Con:** Requires manual layout code (acceptable trade-off for PDF-once-per-lease use case)
  - **Implementation complexity:** Moderate (SwiftUI → UIHostingController → UIGraphicsPDFRenderer)
- **Performance Target:** <2 seconds to generate PDF for 25-page lease with 50 flagged clauses

---

## 2. Data Models

All models use SwiftData `@Model` macro. CloudKit sync enabled via `NSPersistentCloudKitContainer` for Pro users.

### Lease
```swift
import SwiftData
import Foundation

@Model
final class Lease {
    var id: UUID
    var address: String              // User-entered name (e.g., "123 Main St Apt 4B")
    var createdAt: Date
    
    @Relationship(deleteRule: .cascade)
    var scans: [LeaseScan] = []      // One-to-many relationship
    
    init(address: String) {
        self.id = UUID()
        self.address = address
        self.createdAt = Date()
    }
}
```

**CloudKit Sync Behavior:**
- Free tier: Local storage only (no `NSPersistentCloudKitContainer`)
- Pro tier: Automatic sync via CloudKit (Apple handles conflict resolution)
- Deleted leases purged from CloudKit when deleted locally

### LeaseScan
```swift
@Model
final class LeaseScan {
    var id: UUID
    var pageNumber: Int?             // Optional (user may not scan in order)
    var imageData: Data?             // Original photo (optional, for review)
    var extractedText: String        // OCR output (Vision framework)
    var analyzedAt: Date
    var flaggedClauses: [FlaggedClause] = []  // Embedded Codable structs
    
    @Relationship(inverse: \Lease.scans)
    var lease: Lease?                // Parent relationship
    
    init(extractedText: String, imageData: Data? = nil, pageNumber: Int? = nil) {
        self.id = UUID()
        self.extractedText = extractedText
        self.imageData = imageData
        self.pageNumber = pageNumber
        self.analyzedAt = Date()
    }
}
```

**Storage Considerations:**
- `imageData` is optional (user can choose to discard photo after OCR)
- If kept, images stored as JPEG (compressed to ~200KB per page)
- Typical lease (25 pages) = ~5MB with photos, ~50KB text-only
- CloudKit free tier: 1GB storage (enough for 200 leases with photos)

### FlaggedClause (Codable Struct)
```swift
struct FlaggedClause: Codable, Identifiable {
    var id: UUID
    var originalText: String         // Exact clause text from lease
    var summary: String              // Plain-English explanation (AI-generated)
    var riskLevel: RiskLevel         // .high, .medium, .low
    var negotiationGuidance: String  // "Ask your landlord to..." (AI-generated)
    
    enum RiskLevel: String, Codable {
        case high, medium, low
        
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
    }
}
```

**Why Embedded Struct (Not Separate `@Model`):**
- Clauses are tightly coupled to scans (no independent lifecycle)
- Simplifies CloudKit schema (fewer entities to sync)
- Reduces query complexity (no joins needed)

### UserDefaults Keys
```swift
enum UserDefaultsKey {
    static let hasSeenOnboarding = "hasSeenOnboarding"
    static let scanCount = "scanCount"              // Free tier tracking
    static let debugProUnlocked = "debugProUnlocked" // Debug bypass
}
```

---

## 3. State Management

**Architecture Pattern:** MVVM with `@Observable` ViewModels (iOS 17+)

### Global Services (Injected via `@Environment`)

```swift
// MoveProofApp.swift
@main
struct MoveProofApp: App {
    @State private var paywallService = PaywallService()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(paywallService)
                .modelContainer(for: [Lease.self, LeaseScan.self])
        }
    }
}
```

### PaywallService (Global State)
```swift
import SwiftUI
import StoreKit

@Observable
final class PaywallService {
    var isPro = false
    var availableProducts: [Product] = []
    var isLoading = false
    
    init() {
        Task { await checkEntitlements() }
    }
    
    func checkEntitlements() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let tx) = result {
                if tx.productID.contains("annual") || 
                   tx.productID.contains("monthly") || 
                   tx.productID.contains("lifetime") {
                    isPro = true
                    return
                }
            }
        }
        isPro = false
    }
    
    func loadProducts() async throws {
        let ids = [
            "com.kellyclaudeai.moveproof.annual",
            "com.kellyclaudeai.moveproof.monthly",
            "com.kellyclaudeai.moveproof.lifetime"
        ]
        availableProducts = try await Product.products(for: ids)
    }
    
    func purchase(_ product: Product) async throws -> Bool {
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            if case .verified(let tx) = verification {
                await tx.finish()
                isPro = true
                return true
            }
        case .userCancelled:
            return false
        case .pending:
            return false
        @unknown default:
            return false
        }
        return false
    }
    
    func restorePurchases() async throws {
        try await AppStore.sync()
        await checkEntitlements()
    }
    
    #if DEBUG
    func bypassPaywall() {
        isPro = true
        UserDefaults.standard.set(true, forKey: UserDefaultsKey.debugProUnlocked)
    }
    #endif
}
```

### ScanViewModel (Feature-Level State)
```swift
import SwiftUI
import Vision
import SwiftData

@Observable
final class ScanViewModel {
    var extractedText: String?
    var isAnalyzing = false
    var analysisError: Error?
    var flaggedClauses: [FlaggedClause] = []
    
    private let analysisService = AnalysisService()
    
    // Step 1: OCR with Vision Framework
    func extractText(from image: UIImage) async throws -> String {
        guard let cgImage = image.cgImage else {
            throw ScanError.invalidImage
        }
        
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        try handler.perform([request])
        
        guard let observations = request.results else {
            throw ScanError.ocrFailed
        }
        
        let text = observations
            .compactMap { $0.topCandidates(1).first?.string }
            .joined(separator: "\n")
        
        guard !text.isEmpty else {
            throw ScanError.noTextFound
        }
        
        extractedText = text
        return text
    }
    
    // Step 2: Send text to edge function for AI analysis
    func analyzeText(_ text: String) async throws {
        isAnalyzing = true
        analysisError = nil
        defer { isAnalyzing = false }
        
        do {
            flaggedClauses = try await analysisService.analyzeLeaseText(text)
        } catch {
            analysisError = error
            throw error
        }
    }
    
    // Combined: OCR + Analysis
    func scanAndAnalyze(image: UIImage) async throws -> [FlaggedClause] {
        let text = try await extractText(from: image)
        try await analyzeText(text)
        return flaggedClauses
    }
}

enum ScanError: LocalizedError {
    case invalidImage
    case ocrFailed
    case noTextFound
    
    var errorDescription: String? {
        switch self {
        case .invalidImage: return "Invalid image format"
        case .ocrFailed: return "OCR processing failed"
        case .noTextFound: return "No text found in image"
        }
    }
}
```

### AnalysisService (Edge Function Client)
```swift
import Foundation

struct AnalysisService {
    private let edgeURL = URL(string: Config.aiProxyURL)!
    
    func analyzeLeaseText(_ text: String) async throws -> [FlaggedClause] {
        var request = URLRequest(url: edgeURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = ["text": text]
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw AnalysisError.serverError
        }
        
        let result = try JSONDecoder().decode(AnalysisResponse.self, from: data)
        return result.clauses
    }
}

struct AnalysisResponse: Codable {
    let clauses: [FlaggedClause]
}

enum AnalysisError: LocalizedError {
    case serverError
    case invalidResponse
    
    var errorDescription: String? {
        switch self {
        case .serverError: return "Analysis server error"
        case .invalidResponse: return "Invalid server response"
        }
    }
}
```

---

## 4. Data Export (PDF Generation)

### Overview

Users can export analyzed lease results as PDF for printing, emailing, or archival. The PDF includes:
- Lease address and scan date
- All flagged clauses with risk levels
- Plain-English summaries and negotiation guidance
- Formatted for readability (color-coded risk badges, clear typography)

### Implementation Approach

**Pattern:** SwiftUI View → UIHostingController → UIGraphicsPDFRenderer → PDF Data

```swift
import SwiftUI
import UIKit

struct PDFExportService {
    /// Generates PDF from lease data
    /// - Parameter lease: Lease with analyzed scans
    /// - Returns: PDF data ready for sharing
    static func generatePDF(for lease: Lease) async -> Data {
        // 1. Create SwiftUI view with lease data
        let pdfView = PDFLeaseReportView(lease: lease)
        
        // 2. Wrap in UIHostingController
        let hostingController = UIHostingController(rootView: pdfView)
        
        // 3. Size for US Letter (8.5" x 11" at 72 DPI)
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)
        hostingController.view.frame = pageRect
        
        // 4. Render to PDF
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        let data = renderer.pdfData { context in
            context.beginPage()
            hostingController.view.layer.render(in: context.cgContext)
        }
        
        return data
    }
}
```

### PDF Layout Structure

```swift
struct PDFLeaseReportView: View {
    let lease: Lease
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            VStack(alignment: .leading, spacing: 8) {
                Text("MoveProof Lease Analysis Report")
                    .font(.title)
                    .bold()
                
                Text(lease.address)
                    .font(.title2)
                
                Text("Analyzed: \(lease.createdAt.formatted(date: .long, time: .omitted))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom, 20)
            
            Divider()
            
            // Flagged Clauses (grouped by risk level)
            ForEach([RiskLevel.high, .medium, .low], id: \.self) { riskLevel in
                let clauses = getAllClauses(for: lease)
                    .filter { $0.riskLevel == riskLevel }
                
                if !clauses.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Circle()
                                .fill(riskLevel.color)
                                .frame(width: 12, height: 12)
                            Text("\(riskLevel.label) Issues")
                                .font(.headline)
                        }
                        
                        ForEach(clauses) { clause in
                            PDFClauseCard(clause: clause)
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            
            Spacer()
            
            // Footer
            Text("This report is for informational purposes only and does not constitute legal advice. Consult a qualified attorney for legal guidance.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 20)
        }
        .padding(40) // Page margins
        .frame(width: 612, height: 792) // US Letter size
    }
    
    private func getAllClauses(for lease: Lease) -> [FlaggedClause] {
        lease.scans.flatMap { $0.flaggedClauses }
    }
}

struct PDFClauseCard: View {
    let clause: FlaggedClause
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Original clause text
            Text("Original Clause:")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(clause.originalText)
                .font(.body)
                .padding(12)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
            
            // Summary
            Text("Plain English:")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(clause.summary)
                .font(.body)
            
            // Negotiation guidance
            Text("What to Do:")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(clause.negotiationGuidance)
                .font(.body)
        }
        .padding(.vertical, 8)
    }
}
```

### Integration in UI

**Share Button in Lease Detail View:**

```swift
struct LeaseDetailView: View {
    let lease: Lease
    @State private var isGeneratingPDF = false
    @State private var pdfToShare: Data?
    @State private var showShareSheet = false
    
    var body: some View {
        ScrollView {
            // ... existing lease detail UI ...
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    Task {
                        await generateAndSharePDF()
                    }
                } label: {
                    Label("Export PDF", systemImage: "square.and.arrow.up")
                }
                .disabled(isGeneratingPDF)
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let data = pdfToShare {
                ShareSheet(items: [data])
            }
        }
    }
    
    private func generateAndSharePDF() async {
        isGeneratingPDF = true
        defer { isGeneratingPDF = false }
        
        let pdfData = await PDFExportService.generatePDF(for: lease)
        pdfToShare = pdfData
        showShareSheet = true
    }
}

// UIViewControllerRepresentable for Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
```

### Multi-Page PDF Support (Future Enhancement)

For leases with many clauses (50+), paginate across multiple PDF pages:

```swift
extension PDFExportService {
    static func generatePaginatedPDF(for lease: Lease) async -> Data {
        let clauses = lease.scans.flatMap { $0.flaggedClauses }
        let clausesPerPage = 5 // Adjust based on testing
        
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        
        return renderer.pdfData { context in
            for (index, clauseChunk) in clauses.chunked(into: clausesPerPage).enumerated() {
                context.beginPage()
                
                let pageView = PDFPageView(
                    lease: lease,
                    clauses: clauseChunk,
                    pageNumber: index + 1,
                    totalPages: Int(ceil(Double(clauses.count) / Double(clausesPerPage)))
                )
                
                let hostingController = UIHostingController(rootView: pageView)
                hostingController.view.frame = pageRect
                hostingController.view.layer.render(in: context.cgContext)
            }
        }
    }
}

extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}
```

### Error Handling

| Scenario | Handling |
|----------|----------|
| No flagged clauses | Show alert: "No analysis results to export" |
| PDF generation fails | Log error, show toast: "PDF export failed, try again" |
| Memory pressure (large PDF) | Chunk into smaller pages, use autoreleasepool |
| Share sheet dismissed | No action (user cancelled) |

### Performance Considerations

- **Target:** <2 seconds for typical lease (25 pages, 50 clauses)
- **Optimization:** Render SwiftUI view once, cache layout if re-exporting
- **Memory:** Use `autoreleasepool` for multi-page PDFs to prevent memory spikes
- **Background processing:** Generate PDF on background thread (already async)

### Testing Strategy

**Unit Tests:**
- Verify PDF data is valid (non-zero size, correct header bytes)
- Test multi-page pagination logic (clause chunking)
- Verify all clauses appear in PDF output

**UI Tests:**
- Tap "Export PDF" → Share sheet appears
- Verify PDF filename includes lease address and date

---

## 5. File Structure

Following `docs/core/platform/ios/tech-stack.md` conventions:

```
MoveProof/
├── project.yml                    # XcodeGen spec (source of truth)
├── .gitignore
├── README.md
├── MoveProof/
│   ├── MoveProofApp.swift         # @main entry point
│   ├── ContentView.swift          # Root navigation
│   │
│   ├── Models/
│   │   ├── Lease.swift            # @Model SwiftData
│   │   ├── LeaseScan.swift        # @Model SwiftData
│   │   └── FlaggedClause.swift    # Codable struct
│   │
│   ├── ViewModels/
│   │   ├── ScanViewModel.swift    # OCR + analysis logic
│   │   ├── LeaseListViewModel.swift
│   │   └── OnboardingViewModel.swift
│   │
│   ├── Views/
│   │   ├── Onboarding/
│   │   │   ├── OnboardingView.swift
│   │   │   ├── WelcomeScreen.swift
│   │   │   ├── HowItWorksScreen.swift
│   │   │   ├── TierComparisonScreen.swift
│   │   │   └── PermissionsScreen.swift
│   │   │
│   │   ├── Scan/
│   │   │   ├── ScanView.swift              # Camera interface
│   │   │   ├── ScanResultView.swift        # OCR preview
│   │   │   └── ClauseListView.swift        # Analysis results
│   │   │
│   │   ├── Lease/
│   │   │   ├── LeaseListView.swift         # "My Leases"
│   │   │   ├── LeaseDetailView.swift       # Individual lease view
│   │   │   └── ClauseDetailView.swift      # Single clause drill-down
│   │   │
│   │   ├── Paywall/
│   │   │   ├── PaywallView.swift           # 3-tier pricing
│   │   │   └── TierCard.swift              # Reusable pricing card
│   │   │
│   │   └── Settings/
│   │       ├── SettingsView.swift
│   │       ├── AboutView.swift
│   │       └── LegalDisclaimerView.swift
│   │
│   ├── Services/
│   │   ├── PaywallService.swift   # StoreKit 2 wrapper
│   │   ├── AnalysisService.swift  # Edge function client
│   │   ├── PDFExportService.swift # PDF generation (UIGraphicsPDFRenderer)
│   │   └── Config.swift           # Environment constants
│   │
│   ├── Components/
│   │   ├── RiskBadge.swift        # Color-coded risk level
│   │   ├── LoadingView.swift
│   │   ├── ErrorView.swift
│   │   ├── ShareSheet.swift       # UIActivityViewController wrapper
│   │   ├── PDFLeaseReportView.swift  # PDF layout (SwiftUI)
│   │   └── PDFClauseCard.swift    # PDF clause formatting
│   │
│   └── Resources/
│       ├── Assets.xcassets
│       ├── Info.plist
│       └── MoveProof.entitlements
│
├── MoveProofTests/
│   ├── ScanViewModelTests.swift
│   ├── AnalysisServiceTests.swift
│   └── PaywallServiceTests.swift
│
├── MoveProofUITests/
│   ├── OnboardingFlowTests.swift
│   ├── ScanFlowTests.swift
│   └── PaywallFlowTests.swift
│
├── _bmad-output/
│   ├── planning-artifacts/
│   │   ├── prd.md
│   │   ├── architecture.md         # This file
│   │   ├── ux-design.md            # Sally's output
│   │   └── epics.md                # Bob's output
│   └── design/
│       └── figma-link.txt
│
├── platform.yaml
└── project-state.json
```

---

## 5. Integration Dependency Map

All cross-service interactions documented here.

### On-Device Integrations

#### 1. Vision Framework (OCR)
**Flow:** User Photo → Vision → Extracted Text → ScanViewModel

```
┌─────────────┐
│   Camera    │
│   (SwiftUI) │
└──────┬──────┘
       │ UIImage
       ▼
┌─────────────────────┐
│   ScanViewModel     │
│ extractText(image)  │
└──────┬──────────────┘
       │ VNRecognizeTextRequest
       ▼
┌─────────────────────┐
│  Vision Framework   │
│ (on-device OCR)     │
└──────┬──────────────┘
       │ String (extracted text)
       ▼
┌─────────────────────┐
│  ScanViewModel      │
│  extractedText      │
└─────────────────────┘
```

**Error Handling:**
- Invalid image format → `ScanError.invalidImage`
- OCR fails → `ScanError.ocrFailed`
- No text detected → `ScanError.noTextFound`

**Performance SLA:**
- Target: <3 seconds per page (iPhone 15+)
- Fallback: Show "Processing..." spinner after 2 seconds

#### 2. StoreKit 2 (Payments)
**Flow:** Paywall → StoreKit → Transaction Verification → PaywallService

```
┌─────────────┐
│ PaywallView │
└──────┬──────┘
       │ user taps "Subscribe"
       ▼
┌─────────────────────┐
│  PaywallService     │
│  purchase(product)  │
└──────┬──────────────┘
       │ Product.purchase()
       ▼
┌─────────────────────┐
│   StoreKit 2        │
│ (Apple IAP system)  │
└──────┬──────────────┘
       │ Transaction (verified)
       ▼
┌─────────────────────┐
│  PaywallService     │
│  isPro = true       │
└─────────────────────┘
```

**Product IDs (App Store Connect Setup Required):**
- `com.kellyclaudeai.moveproof.annual` — $19.99/year (auto-renewable)
- `com.kellyclaudeai.moveproof.monthly` — $3.99/month (auto-renewable)
- `com.kellyclaudeai.moveproof.lifetime` — $29.99 (non-consumable)

**Transaction States:**
- `.success` → Finish transaction, set `isPro = true`
- `.userCancelled` → No action
- `.pending` → Show "Purchase pending..." (parental approval)
- `.unknown` → Log error, show generic error message

**Restore Purchases:**
- Call `AppStore.sync()` → re-checks `Transaction.currentEntitlements`
- Updates `isPro` state based on verified transactions

#### 3. CloudKit (Pro Sync)
**Flow:** SwiftData Model Changes → CloudKit Sync (automatic)

```
┌─────────────────────┐
│   User (Pro tier)   │
│ Edits/Adds Lease    │
└──────┬──────────────┘
       │ SwiftData save
       ▼
┌──────────────────────────────┐
│ NSPersistentCloudKitContainer│
│ (automatic sync)             │
└──────┬───────────────────────┘
       │ iCloud sync
       ▼
┌─────────────────────┐
│    CloudKit DB      │
│ (user's private DB) │
└──────┬──────────────┘
       │ sync to other devices
       ▼
┌─────────────────────┐
│ Other Devices       │
│ (Pro user's iPad)   │
└─────────────────────┘
```

**Sync Behavior:**
- Free tier: `NSPersistentCloudKitContainer` NOT initialized (local-only)
- Pro tier: Container initialized on first Pro purchase
- Conflict resolution: CloudKit's automatic merge (last-write-wins)
- Network offline: Changes queued locally, sync when online

**Error Handling:**
- iCloud account not signed in → Show alert: "Sign in to iCloud in Settings"
- Sync fails → Retry with exponential backoff (handled by CloudKit)
- Storage quota exceeded → Show alert: "iCloud storage full"

### Network Integrations

#### 4. Edge Function (AI Analysis)
**Flow:** Extracted Text → Edge Function → AI API → Parsed JSON → ScanViewModel

```
┌─────────────────────┐
│  ScanViewModel      │
│ analyzeText(text)   │
└──────┬──────────────┘
       │ POST /api/analyze
       │ { "text": "..." }
       ▼
┌─────────────────────┐
│  Edge Function      │
│ (Vercel/Cloudflare) │
└──────┬──────────────┘
       │ API call (OpenAI/Anthropic)
       ▼
┌─────────────────────┐
│   AI Model          │
│ (GPT-4 / Claude)    │
└──────┬──────────────┘
       │ JSON response
       ▼
┌─────────────────────┐
│  Edge Function      │
│ Parse & return      │
└──────┬──────────────┘
       │ { "clauses": [...] }
       ▼
┌─────────────────────┐
│  AnalysisService    │
│  Decode JSON        │
└──────┬──────────────┘
       │ [FlaggedClause]
       ▼
┌─────────────────────┐
│  ScanViewModel      │
│  flaggedClauses     │
└─────────────────────┘
```

**Endpoint:** `POST https://your-worker.your-name.workers.dev/api/analyze`

**Request Schema:**
```json
{
  "text": "string (max 10,000 chars)"
}
```

**Response Schema:**
```json
{
  "clauses": [
    {
      "id": "uuid",
      "originalText": "string",
      "summary": "string",
      "riskLevel": "high" | "medium" | "low",
      "negotiationGuidance": "string"
    }
  ]
}
```

**Error Handling:**
- Network timeout (30s) → `AnalysisError.serverError`
- 4xx/5xx response → `AnalysisError.serverError`
- Invalid JSON → `AnalysisError.invalidResponse`
- Text too long (>10K chars) → Split into chunks or truncate with warning

**Rate Limiting (Phase 2):**
- Not implemented in MVP (acceptable risk for $9.99 product)
- If abused: Add Cloudflare rate limit (10 requests/min per IP)

**Security:**
- Edge function validates input (sanitize text, length limits)
- API key stored in edge function environment variables (never in app)
- No user authentication required (app is sole client)

---

## 6. Security & Performance

### Security

#### Data Privacy
- **On-Device Processing:** OCR happens entirely on-device (Vision framework)
- **No Image Upload:** Photos never leave device (only extracted text sent to edge function)
- **No User PII:** Edge function receives lease text only (no names, addresses, user IDs)
- **E2E Encryption:** CloudKit data encrypted in transit and at rest (Apple-managed keys)

#### API Security
- **API Key Protection:** OpenAI/Anthropic key stored in edge function env vars (not in app)
- **Input Validation:** Edge function sanitizes text input (remove scripts, limit length)
- **No Authentication:** Edge function accepts all requests (acceptable for MVP; add Cloudflare access in Phase 2 if abused)

#### App Transport Security (ATS)
- Edge function must use HTTPS (no HTTP allowed)
- Certificate pinning not required (edge function is public API)

#### Keychain (Not Used in MVP)
- No user auth tokens stored
- If Phase 2 adds user accounts, store tokens in Keychain with `.whenUnlockedThisDeviceOnly` accessibility

### Performance

#### Launch Time
- **Target:** <2 seconds (cold start, iPhone 15)
- **Optimizations:**
  - Lazy-load PaywallService (check entitlements async)
  - Defer CloudKit sync until after first screen renders
  - No large assets in main bundle (all images in Assets.xcassets)

#### OCR Performance
- **Target:** <3 seconds per page (iPhone 15+)
- **Factors:**
  - Image resolution (Vision auto-scales to optimal size)
  - Text density (500-1000 words per page typical)
  - Device chip (A12+ recommended)
- **Fallback:** Show progress spinner after 2 seconds

#### AI Analysis Performance
- **Target:** <5 seconds per page (500-1000 words)
- **Factors:**
  - Network latency (edge function cold start + AI API call)
  - Token count (typical page = 500-1000 tokens)
  - AI model choice (GPT-4 Turbo vs. Claude)
- **Optimizations:**
  - Cache edge function (reduce cold starts)
  - Stream AI response (show clauses as they're identified, not all at once)

#### Memory Management
- **Image Storage:** JPEG compression (original photo → 200KB per page)
- **Lease Storage:** Typical lease (25 pages) = ~5MB with photos, ~50KB text-only
- **CloudKit Limits:** 1GB free tier (enough for 200 leases with photos)
- **Memory Footprint:** SwiftData lazy-loads scans (not all in memory at once)

#### Network Efficiency
- **Batch Uploads (Pro Sync):** CloudKit batches changes (not per-keystroke)
- **Offline Queue:** CloudKit queues changes when offline, syncs when online
- **Compression:** CloudKit automatically compresses data in transit

---

## 7. Setup & Deployment

### Development Setup

#### Prerequisites
```bash
# Install Xcode 15+ (from Mac App Store)
# Install Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install XcodeGen
brew install xcodegen

# Install SwiftLint
brew install swiftlint
```

#### Project Generation
```bash
cd MoveProof
xcodegen generate  # Creates MoveProof.xcodeproj from project.yml
open MoveProof.xcodeproj
```

#### Environment Configuration
```swift
// Services/Config.swift
enum Config {
    static let aiProxyURL = "https://your-worker.your-name.workers.dev/api/analyze"
    
    #if DEBUG
    static let isDebugBuild = true
    #else
    static let isDebugBuild = false
    #endif
}
```

**Edge Function Setup:**
```bash
# Option 1: Vercel Edge Function
cd edge-functions
vercel deploy

# Option 2: Cloudflare Worker
wrangler deploy
```

**Edge Function Environment Variables:**
```bash
# Set in Vercel/Cloudflare dashboard
OPENAI_API_KEY=sk-...
# OR
ANTHROPIC_API_KEY=sk-ant-...
```

### App Store Connect Setup

#### Step 1: Create App Listing
```bash
# Use App Store Connect web UI or fastlane
fastlane produce create \
  --app_identifier "com.kellyclaudeai.moveproof" \
  --app_name "MoveProof" \
  --language "English"
```

#### Step 2: Configure Subscriptions
1. Go to App Store Connect → MoveProof → Features → In-App Purchases
2. Create Subscription Group: "MoveProof Pro"
3. Add Products:
   - **Annual:** `com.kellyclaudeai.moveproof.annual` — $19.99/year
   - **Monthly:** `com.kellyclaudeai.moveproof.monthly` — $3.99/month
   - **Lifetime:** `com.kellyclaudeai.moveproof.lifetime` — $29.99 (non-consumable)

#### Step 3: Enable CloudKit
1. Xcode → MoveProof target → Signing & Capabilities
2. Add "iCloud" capability
3. Check "CloudKit"
4. Container: `iCloud.com.kellyclaudeai.moveproof` (auto-created)

#### Step 4: Configure Entitlements
```xml
<!-- MoveProof.entitlements -->
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.developer.icloud-container-identifiers</key>
    <array>
        <string>iCloud.com.kellyclaudeai.moveproof</string>
    </array>
    <key>com.apple.developer.icloud-services</key>
    <array>
        <string>CloudKit</string>
    </array>
</dict>
</plist>
```

### Testing

#### Unit Tests
```bash
xcodebuild test \
  -scheme MoveProof \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=18.0'
```

#### UI Tests
```bash
xcodebuild test \
  -scheme MoveProofUITests \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=18.0'
```

#### Test Account Setup
- **Apple ID:** kellyclaude.mps@gmail.com
- **Sandbox Tester:** Create in App Store Connect → Users & Access → Sandbox Testers
- Use sandbox account in Settings app for IAP testing

### Deployment

#### TestFlight (Internal)
```bash
# Archive build
xcodebuild archive \
  -scheme MoveProof \
  -archivePath ./build/MoveProof.xcarchive

# Export for TestFlight
xcodebuild -exportArchive \
  -archivePath ./build/MoveProof.xcarchive \
  -exportPath ./build \
  -exportOptionsPlist ExportOptions.plist

# Upload to App Store Connect
xcrun altool --upload-app \
  --file ./build/MoveProof.ipa \
  --username kellyclaude.mps@gmail.com \
  --password @keychain:AC_PASSWORD
```

#### App Store Submission
1. App Store Connect → MoveProof → App Store → Prepare for Submission
2. Upload screenshots (1290x2796 for iPhone 17 Pro Max)
3. Write description (copy from PRD)
4. Add Privacy Policy URL (host on moveproof.com/privacy)
5. Submit for review

**Privacy Nutrition Label:**
- **Data Not Collected:** Check this box (no analytics, no server-side user data)

---

## 8. Edge Cases & Error Handling

### OCR Edge Cases
| Scenario | Handling |
|----------|----------|
| Poor lighting | Show on-screen hint: "Move to brighter area" |
| Skewed page | Vision auto-corrects perspective (no user action) |
| Handwritten notes | Ignored (Vision focuses on typed text) |
| Multi-column layout | Vision preserves reading order (acceptable) |
| Non-English text | Vision supports 10+ languages (detect automatically) |

### Network Edge Cases
| Scenario | Handling |
|----------|----------|
| Offline during scan | OCR succeeds, analysis deferred (show "Analysis pending" badge) |
| Edge function timeout | Retry once, then show error: "Analysis failed, try again" |
| Invalid JSON response | Log error, show generic error message |
| API rate limit (future) | Show error: "Too many scans, try again in 1 minute" |

### Payment Edge Cases
| Scenario | Handling |
|----------|----------|
| Purchase pending (parental approval) | Show "Purchase pending..." message, recheck on app launch |
| Transaction verification fails | Don't unlock Pro, show error: "Purchase verification failed" |
| Restore purchases (no prior purchase) | Show toast: "No purchases found" |
| Subscription expired | CloudKit sync continues (Apple retains data for 60 days) |

### CloudKit Edge Cases
| Scenario | Handling |
|----------|----------|
| Not signed into iCloud | Show alert: "Sign in to iCloud in Settings to enable sync" |
| iCloud storage full | Show alert: "iCloud storage full, sync paused" |
| Sync conflict | CloudKit auto-merges (last-write-wins) |
| Network offline | Queue changes locally, sync when online |

---

## 9. Testing Strategy

### Unit Test Coverage (Target: 80%+)

**Priority Test Targets:**
- `PaywallService`: Purchase flow, entitlement checking, restore
- `ScanViewModel`: OCR extraction, analysis state management
- `AnalysisService`: Edge function request/response parsing
- `FlaggedClause`: Risk level logic, color mapping

**Example Test:**
```swift
import Testing
@testable import MoveProof

@Suite struct PaywallServiceTests {
    @Test func testEntitlementCheckingWithActiveSubscription() async {
        let service = PaywallService()
        await service.checkEntitlements()
        // Mock Transaction.currentEntitlements to return verified transaction
        #expect(service.isPro == true)
    }
    
    @Test func testPurchaseFlow() async throws {
        let service = PaywallService()
        let product = /* mock Product */
        let success = try await service.purchase(product)
        #expect(success == true)
        #expect(service.isPro == true)
    }
}
```

### UI Test Coverage

**Critical Flows:**
1. Onboarding → Home (all 4 screens)
2. Scan → OCR → Analysis → Results
3. Save Lease → View in "My Leases"
4. Paywall → Purchase → Unlock Pro
5. Export PDF → Share sheet

**Example UI Test:**
```swift
import XCTest

final class OnboardingFlowTests: XCTestCase {
    func testCompleteOnboardingFlow() {
        let app = XCUIApplication()
        app.launch()
        
        // Screen 1: Welcome
        XCTAssertTrue(app.staticTexts["Understand Your Lease Before You Sign"].exists)
        app.buttons["Get Started"].tap()
        
        // Screen 2: How It Works
        XCTAssertTrue(app.staticTexts["Scan"].exists)
        app.buttons["Continue"].tap()
        
        // Screen 3: Tier Comparison
        XCTAssertTrue(app.staticTexts["Free"].exists)
        app.buttons["Start with Free Tier"].tap()
        
        // Screen 4: Camera Permission
        app.buttons["Allow Camera Access"].tap()
        // System permission alert appears (handled by test setup)
        
        // Home screen
        XCTAssertTrue(app.buttons["Scan Your First Lease"].exists)
    }
}
```

---

## 10. Monitoring & Observability (Post-Launch)

**MVP: No analytics or crash reporting** (per tech-stack.md)

**Phase 2 (Post-Launch):**
- **Crash Reporting:** Xcode Organizer (free for TestFlight builds)
- **Analytics:** TelemetryDeck (privacy-focused, free tier)
- **Metrics to Track:**
  - Scan success rate (OCR + analysis completion)
  - Paywall conversion rate (free → Pro)
  - Average scans per lease
  - CloudKit sync errors (if any)

---

## 11. Future Architecture Considerations

### Phase 2: Web Version (Requires Supabase)
- Add Supabase backend for cross-platform user accounts
- Migrate CloudKit data to Supabase Postgres
- Add web frontend (Next.js + Supabase Auth)
- ADR: Why add Supabase for web (justifies deviation from local-first iOS)

### Phase 3: State-Specific Analysis
- Add state selector in app (user picks state before scanning)
- Edge function includes state-specific tenant law context in AI prompt
- Example: "In California, late fees cannot exceed 6% of monthly rent" (vs. Texas: no limit)

### Phase 4: Collaborative Lease Review
- Multiple users (roommates) can scan and annotate same lease
- Requires shared CloudKit records (public database)
- Add user accounts (Sign in with Apple + CloudKit user discovery)

---

## Summary

MoveProof is architected as a **local-first iOS app** with minimal backend dependencies:
- **On-Device OCR** (Apple Vision) — fast, private, free
- **Stateless Edge Function** (AI analysis) — single endpoint, no user data
- **SwiftData + CloudKit** (Pro sync) — Apple-native, E2E encrypted
- **StoreKit 2** (payments) — direct IAP, no 3rd-party fees

**Zero deviations** from `docs/core/platform/ios/tech-stack.md`. Ready for Bob (Story Writer) to generate detailed implementation stories.

---

**Next Steps:**
1. ✅ Winston complete → signal PL
2. ⏳ PL spawns Sally (UX Design) → `ux-design.md`
3. ⏳ PL spawns Bob (Story Writer) → `epics.md` with 40-50 stories
4. ⏳ Amelia implements stories sequentially
5. ⏳ Murat writes flow tests
6. ⏳ Kelly runs QA checklist
7. ⏳ Phil ships to TestFlight → App Store

**Architecture sign-off:** Winston, 2026-02-28
