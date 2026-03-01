# MoveProof — Product Requirements Document

**Project ID:** moveproof-2026-02-24  
**Platform:** iOS  
**Min OS:** iOS 18.0  
**Created:** 2026-02-28  
**PM:** John (iOS Factory)

---

## Overview

MoveProof is an iOS app that helps renters understand their lease agreements before signing. Users photograph lease pages, and AI analyzes the text to flag risky, unusual, or landlord-favorable clauses in plain English, with specific guidance on what to negotiate.

**Core Value Proposition:** Legal clarity for renters — turn opaque lease language into actionable insights in seconds.

---

## Target Users

### Primary Personas

1. **First-Time Renters (22–28)**
   - Signing their first apartment lease without parental guidance
   - Unfamiliar with legal language and standard lease terms
   - Anxious about making a costly mistake
   - Need: confidence that they're not missing something important

2. **Remote Movers (25–35)**
   - Relocating for work, signing a lease sight-unseen
   - No local knowledge of landlord practices
   - Time-constrained (need to decide quickly)
   - Need: risk assessment without hiring a lawyer

3. **Experienced Renters (28–40)**
   - Previously burned by surprise lease clauses (auto-renewal, move-out fees)
   - Actively seeking leverage in negotiations
   - Willing to push back on unfair terms
   - Need: specific talking points for landlord conversations

### User Journey (Critical Path)

1. User receives lease PDF or physical document (typically 20–30 pages)
2. Opens MoveProof, taps "Scan Lease"
3. Photographs each page (or subset of pages with specific clauses)
4. AI extracts text and analyzes clauses in real-time
5. Receives flagged clauses with risk levels and negotiation guidance
6. Screenshots or saves report to share with roommate/co-signer
7. Uses talking points to negotiate with landlord before signing

---

## Business Model

**Freemium → One-Time Purchase**

### Free Tier
- **5 total scans** (typically covers one full lease review: ~20–30 pages, but users often scan selectively)
- Full clause analysis and risk flagging
- No account required for free tier
- **Unlimited local storage** for all scanned leases (stored on device, not synced across devices)

### Pro Tier — $9.99 One-Time Purchase
- **Unlimited scans**
- **Unlimited local storage** for all leases (same as Free tier)
- **iCloud sync via CloudKit** — sync your lease history across all your devices
- **Export full report as PDF** (shareable with roommates, co-signers)
- **Early access to new features** (future: employment contract analysis)

### Alternative Model (Phase 2 Consideration)
- **$3.99/month subscription** — for professional property managers or frequent movers
- Not in MVP scope; validate one-time purchase demand first

### Revenue Thesis
- **Addressable market:** 44M renters in US, ~10M sign new lease annually
- **Seasonal spike:** May–August (peak moving season)
- **Viral loop:** Shared reports → roommate installs app
- **Expansion:** Employment contracts, HOA agreements (same tech, new verticals)

---

## Core Features (MVP)

### 1. Lease Scanning & OCR

**User Flow:**
1. Tap "Scan Lease" from home screen
2. Camera opens with document scan mode (auto-edge detection)
3. User photographs page → AI extracts text in real-time
4. Progress indicator shows "Analyzing..." (typically 2–4 seconds per page)
5. Results appear immediately; user can scan next page or view analysis

**Technical Requirements:**
- **OCR Engine:** Apple Vision framework (client-side, free, no API costs)
- **Input:** Camera photo or photo library import
- **Output:** Extracted plain text (stored temporarily for analysis)
- **Edge cases:**
  - Poor lighting → guide user to better lighting
  - Skewed/wrinkled page → use Vision's perspective correction
  - Multi-column layout → preserve reading order
  - Handwritten annotations → ignore (focus on typed text)

**Acceptance Criteria:**
- [ ] User can scan a lease page via camera
- [ ] User can import existing photo from library
- [ ] OCR accuracy >95% on standard typed lease text
- [ ] Scan completes in <5 seconds per page on iPhone 15 or newer
- [ ] Extracted text displayed for review before analysis (optional user action)

### 2. Clause Analysis & Flagging

**User Flow:**
1. After OCR completes, text sent to AI analysis edge function
2. AI identifies distinct clauses (e.g., "Security Deposit", "Early Termination", "Automatic Renewal")
3. Each clause receives:
   - **Plain-English summary** (1–2 sentences)
   - **Risk level** (High / Medium / Low)
   - **Landlord favorability score** (visual indicator)
   - **Negotiation guidance** ("Ask your landlord to...")
4. Clauses sorted by risk level (High first)
5. User can tap clause to see full original text + analysis

**Risk Level Definitions:**
- **High Risk (Red):** Clause likely violates tenant rights, imposes unusual financial burden, or creates liability trap
  - Examples: Waiving right to habitable premises, unlimited landlord entry, punitive late fees exceeding state limits
- **Medium Risk (Yellow):** Clause is landlord-favorable but common; worth negotiating
  - Examples: Auto-renewal without 60-day notice, no subletting clause, strict move-out cleaning requirements
- **Low Risk (Green):** Standard protective language or neutral clause
  - Examples: Standard security deposit terms (within state limits), normal notice periods

**Common Clause Library (Pre-Loaded):**
- Auto-renewal clauses
- Security deposit (amount, return timeline, deductions)
- Early termination fees
- Subletting restrictions
- Landlord entry rights
- Maintenance responsibility
- Late fees
- Pet deposits/fees
- Utilities (who pays what)
- Noise/quiet hours

**Technical Requirements:**
- **AI Model:** GPT-4 or Claude (via Vercel/Cloudflare edge function)
- **Prompt:** Includes state-specific tenant law context (future: user selects state)
- **Latency target:** <3 seconds for full-page analysis
- **Offline mode:** Not required for MVP (analysis requires API call)

**Acceptance Criteria:**
- [ ] Extracted text analyzed and clauses identified
- [ ] Each flagged clause includes summary, risk level, negotiation guidance
- [ ] Risk levels assigned according to definitions above
- [ ] High-risk clauses appear first in list
- [ ] User can tap clause to view original text alongside analysis
- [ ] Analysis completes in <5 seconds for typical page (~500 words)

### 3. Scan History & Organization

**User Flow:**
1. After scanning pages, user taps "Save Lease"
2. User prompted to name the lease (default: address, e.g. "123 Main St Apt 4B")
3. All scanned pages + analysis saved to "My Leases"
4. User can view past scans, grouped by lease
5. Each lease shows: address, scan date, total pages scanned, risk summary (X high-risk clauses)

**Storage:**
- **Free tier:** Unlimited local storage (SwiftData), no sync across devices
- **Pro tier:** Unlimited local storage + iCloud sync via CloudKit (NSPersistentCloudKitContainer)

**Acceptance Criteria:**
- [ ] User can save a set of scans as a named lease
- [ ] Scan history displays all saved leases with metadata (address, date, page count)
- [ ] User can view individual lease → see all scanned pages + analysis
- [ ] Free tier: local storage only (no sync)
- [ ] Pro tier: leases sync across devices via iCloud
- [ ] User can delete individual leases from history

### 4. Export & Sharing

**User Flow:**
1. From a saved lease, user taps "Share Report"
2. App generates PDF report with:
   - Lease address + scan date
   - Flagged clauses (sorted by risk)
   - Each clause: summary, risk level, negotiation guidance
   - Footer: "Generated by MoveProof — Educational purposes only, not legal advice"
3. User shares via native share sheet (Messages, email, AirDrop)

**Acceptance Criteria:**
- [ ] User can generate PDF report from saved lease
- [ ] PDF includes all flagged clauses with analysis
- [ ] PDF formatted for readability (clear headings, risk color coding)
- [ ] Share sheet allows export to Messages, email, Files, etc.
- [ ] Legal disclaimer included in footer

---

## Onboarding Flow

**Required for every iOS factory app — following ios-ui-onboarding defaults:**

### Screen 1: Welcome / Value Prop
- **Visual:** Hero image (person holding lease, looking confused → confident)
- **Headline:** "Understand Your Lease Before You Sign"
- **Subhead:** "AI-powered clause analysis in seconds"
- **CTA:** "Get Started" button

### Screen 2: How It Works
- **Visual:** 3-step illustration (Scan → Analyze → Negotiate)
- **Copy:**
  1. **Scan** — Photograph any lease page
  2. **Analyze** — AI flags risky clauses instantly
  3. **Negotiate** — Get talking points for your landlord
- **CTA:** "Continue" button

### Screen 3: Free & Pro Tiers
- **Visual:** Simple tier comparison card
- **Copy:**
  - **Free:** 5 scans (perfect for one lease)
  - **Pro ($9.99):** Unlimited scans + iCloud sync + PDF reports
- **CTA:** "Start with Free Tier" (primary), "Go Pro" (secondary)

### Screen 4: Permissions (Camera)
- **Visual:** Camera icon
- **Headline:** "MoveProof Needs Camera Access"
- **Copy:** "To scan your lease pages, we need permission to use your camera. Your photos are never uploaded — OCR happens on-device."
- **CTA:** "Allow Camera Access" (triggers iOS permission prompt)

**Post-Onboarding:**
- User lands on home screen (empty state: "Scan Your First Lease")
- Onboarding dismissible via "Skip" on screens 1–3 (not screen 4 — camera permission required for core functionality)
- Onboarding shown once (flag stored in UserDefaults: `hasSeenOnboarding`)

**Acceptance Criteria:**
- [ ] Onboarding screens display on first launch
- [ ] User can advance through screens via "Continue" / "Get Started"
- [ ] User can skip onboarding on screens 1–3 (goes directly to home)
- [ ] Camera permission prompt triggered on screen 4
- [ ] Onboarding dismissed after completion (never shown again unless user resets)
- [ ] `hasSeenOnboarding` flag persisted in UserDefaults

---

## Paywall

**Required for every iOS factory app — following ios-pay-paywall defaults:**

### Trigger Points
1. **After 5th scan** (free tier limit reached) → hard paywall (blocking)
2. **"Go Pro" button** (Settings, Onboarding screen 3) → user-initiated paywall
3. **Share Report button** (free tier) → soft paywall (can dismiss, but feature locked)

### Paywall UI

**3-Tier Pricing (Annual as Hero):**
- **Annual — $19.99/year** (BEST VALUE badge, hero tier)
  - $1.67/month equivalent
  - Unlimited scans + iCloud sync + PDF export
  - "Most popular" label
- **Monthly — $3.99/month**
  - Unlimited scans + iCloud sync + PDF export
- **Lifetime — $29.99 one-time**
  - All features forever
  - "Best for frequent movers" label

**Visual Design:**
- 3 cards, vertical stack
- Annual card elevated (shadow, highlighted border)
- Checkmark list of features (same for all tiers)
- "Restore Purchases" button (footer, small)
- "Terms & Privacy" links (footer)

**Copy (Feature List — Same for All Tiers):**
- ✓ Unlimited lease scans
- ✓ Save unlimited leases
- ✓ iCloud sync across devices
- ✓ Export full reports as PDF
- ✓ Early access to new features

**CTA Buttons:**
- Annual: "Start Free Trial" (if trial enabled) OR "Subscribe for $19.99/year"
- Monthly: "Subscribe for $3.99/month"
- Lifetime: "Buy for $29.99"

### Free Trial (Post-MVP)
- Not included in MVP (requires App Store Connect trial configuration)
- Phase 2: Add 7-day free trial for Annual tier
- Trial state managed via StoreKit 2 `Transaction.currentEntitlements`

### Paywall Bypass (Debug Only)

**#if DEBUG pattern:**
```swift
#if DEBUG
Button("🔓 Unlock Pro (Debug)") {
    PaywallService.shared.bypassPaywall()
}
#endif
```

- Debug button appears in Settings screen (hidden in production builds)
- Sets `isPro = true` in memory (reset on app restart)
- Used for testing pro features without purchasing

**Acceptance Criteria:**
- [ ] Paywall appears after 5th scan (free tier exhausted)
- [ ] Paywall displays 3 tiers (Annual hero, Monthly, Lifetime)
- [ ] User can purchase any tier via StoreKit 2
- [ ] Post-purchase, `isPro` state updated immediately
- [ ] Purchased tier persists via `Transaction.currentEntitlements` (survives app restart)
- [ ] "Restore Purchases" button restores prior purchase
- [ ] Debug bypass button appears in Settings (DEBUG builds only)
- [ ] All pro features (unlimited scans, iCloud sync, PDF export) unlock after purchase

### StoreKit 2 Implementation

**Products (App Store Connect Setup Required):**
- Product ID: `com.kellyclaudeai.moveproof.annual` — $19.99/year (auto-renewable)
- Product ID: `com.kellyclaudeai.moveproof.monthly` — $3.99/month (auto-renewable)
- Product ID: `com.kellyclaudeai.moveproof.lifetime` — $29.99 (non-consumable)

**Entitlement Checking:**
```swift
// PaywallService.swift
func checkEntitlements() async {
    for await result in Transaction.currentEntitlements {
        if case .verified(let tx) = result {
            if tx.productID.contains("annual") || tx.productID.contains("monthly") || tx.productID.contains("lifetime") {
                isPro = true
                return
            }
        }
    }
    isPro = false
}
```

**Purchase Flow:**
```swift
func purchase(_ product: Product) async throws -> Bool {
    let result = try await product.purchase()
    switch result {
    case .success(let verification):
        if case .verified(let tx) = verification {
            await tx.finish()
            isPro = true
            return true
        }
    default: break
    }
    return false
}
```

---

## Technical Architecture (Overview)

**See `architecture.md` (Winston's output) for full details. This section provides PM-level context.**

### Client-Side (iOS App)
- **Framework:** SwiftUI (iOS 18+)
- **Architecture:** MVVM with `@Observable` ViewModels
- **Local Storage:** SwiftData (lease scans, clause analysis results)
- **Cloud Sync:** CloudKit (Pro tier only) via NSPersistentCloudKitContainer
- **OCR:** Apple Vision framework (on-device, free)
- **Payments:** StoreKit 2 (native Apple IAP)

### Backend (Minimal — Edge Function Only)
- **AI Analysis:** Vercel Edge Function or Cloudflare Worker
  - Input: Extracted text (from Vision OCR)
  - Output: Array of flagged clauses (JSON: `{clause, summary, risk, guidance}`)
  - Model: GPT-4 or Claude (via API key stored in edge function env)
  - No user accounts, no database — stateless analysis

**Why Edge Function (Not Supabase Backend):**
- Single API call per scan (text in, analysis out)
- No user data storage on server
- No auth required (app is the client)
- Cheaper than full Supabase project for this use case
- Faster cold starts (sub-100ms vs. Supabase function spin-up)

**ADR: No Supabase Backend for MVP**
- Intake doesn't specify cross-platform sync or server-side user accounts
- Analysis is stateless (no persistent server-side data)
- Free tier enforced client-side (acceptable for MVP; conversion rate << fraud rate)
- Pro tier entitlements verified via StoreKit 2 (Apple's infrastructure, free)
- Phase 2 consideration: Add Supabase if web version ships or server-side fraud prevention needed

---

## Data Model

### Lease (SwiftData)
```swift
@Model
final class Lease {
    var id: UUID
    var address: String           // User-entered name (e.g., "123 Main St Apt 4B")
    var createdAt: Date
    var scans: [LeaseScan]        // One-to-many relationship
}
```

### LeaseScan (SwiftData)
```swift
@Model
final class LeaseScan {
    var id: UUID
    var pageNumber: Int?          // Optional (user may not scan in order)
    var imageData: Data?          // Original photo (optional, for review)
    var extractedText: String     // OCR output
    var analyzedAt: Date
    var flaggedClauses: [FlaggedClause]  // Embedded structs (not separate models)
}
```

### FlaggedClause (Codable Struct, Embedded in LeaseScan)
```swift
struct FlaggedClause: Codable {
    var id: UUID
    var originalText: String      // Exact clause text from lease
    var summary: String           // Plain-English explanation
    var riskLevel: RiskLevel      // .high, .medium, .low
    var negotiationGuidance: String  // "Ask your landlord to..."
}

enum RiskLevel: String, Codable {
    case high, medium, low
}
```

---

## User Stories (High-Level Epic Structure)

**Note:** Detailed stories will be generated by Bob (Story Writer) from this PRD + architecture.md + ux-design.md. This section provides epic-level grouping for planning.

### Epic 1: Onboarding & First-Run Experience
- Onboarding screens (4 screens, flow above)
- Camera permission request
- Home screen empty state

### Epic 2: Lease Scanning & OCR
- Camera scan interface with auto-edge detection
- Photo library import
- OCR text extraction (Vision framework)
- Progress indicators & error states

### Epic 3: Clause Analysis & Display
- Edge function integration (text → analysis)
- Clause list view (sorted by risk)
- Clause detail view (original text + analysis)
- Risk level badges & visual design

### Epic 4: Scan History & Organization
- Save lease flow (name, address)
- "My Leases" list view
- Individual lease detail view
- Delete lease

### Epic 5: Free Tier & Scan Limits
- Scan count tracking (local UserDefaults)
- Free tier limit enforcement (5 scans)
- "Upgrade to Pro" prompt after 5th scan

### Epic 6: Paywall & Subscriptions
- Paywall UI (3-tier pricing)
- StoreKit 2 purchase flow
- Entitlement checking
- Restore purchases
- Debug bypass (DEBUG builds only)

### Epic 7: Pro Features
- iCloud sync (CloudKit integration)
- PDF report generation
- Share sheet integration

### Epic 8: Settings & Legal
- Settings screen (About, Privacy Policy, Terms of Service)
- Legal disclaimer ("Not legal advice")
- Restore purchases button
- App version & build info

**Estimated Total Stories:** 40–50 (aligned with intake estimate)

---

## Non-Functional Requirements

### Performance
- **OCR:** <5 seconds per page (iPhone 15 or newer, typical lease page)
- **AI Analysis:** <5 seconds per page (500–1000 words)
- **Total Scan-to-Result:** <10 seconds per page
- **App Launch:** <2 seconds (cold start, iPhone 15)

### Reliability
- **OCR Accuracy:** >95% on clean typed text (standard lease documents)
- **Offline Functionality:** OCR works offline; analysis requires network
- **Crash Rate:** <1% (tracked post-launch via Xcode Organizer)

### Security
- **API Keys:** Edge function env vars (never in client app)
- **User Data:** All scans stored locally; Pro tier syncs via iCloud (E2E encrypted)
- **No Server-Side PII:** Edge function receives text only (no images, no user IDs)

### Accessibility
- **VoiceOver:** All interactive elements labeled
- **Dynamic Type:** Support for user font size preferences
- **Color Contrast:** WCAG AA compliance for risk level badges

### Localization (Post-MVP)
- MVP: English (US) only
- Phase 2: Spanish (US), targeting Hispanic renters (16% of US renters)

---

## Legal & Compliance

### Disclaimers (Required in App)
- **Onboarding Screen 1:** "MoveProof provides educational information only. Not a substitute for legal advice."
- **PDF Report Footer:** "This report is generated by AI for educational purposes. Consult a licensed attorney for legal advice."
- **Settings > About:** Full disclaimer text with link to Terms of Service

### Privacy Policy (Required Before Launch)
- **Data Collection:** None (no analytics in MVP)
- **Data Storage:** Local device + iCloud (user's own iCloud account, E2E encrypted)
- **Third-Party Services:** OpenAI or Anthropic (text analysis only, no PII)
- **User Rights:** Delete data via Settings > Delete All Leases

### Terms of Service (Required Before Launch)
- **Use Restrictions:** Educational purposes only
- **No Warranties:** AI may miss clauses or misinterpret language
- **Limitation of Liability:** User assumes all risk in lease negotiations

### App Store Review Considerations
- **Subscriptions:** Clearly disclose auto-renewal (App Store requirement)
- **In-App Purchase:** "Restore Purchases" button required
- **Privacy Nutrition Label:** "Data Not Collected" (no analytics, no server-side user data)

---

## Success Metrics (Post-Launch)

**Phase 1 (First 30 Days):**
- **Installs:** 1,000+ (organic via Product Hunt, Reddit r/legaladvice, moving subreddits)
- **Scans Completed:** 5,000+ (avg 5 scans per user = full lease review)
- **Conversion Rate:** 5% free → Pro ($9.99 one-time)
- **Retention:** 40% return within 7 days (re-scan or share with roommate)

**Phase 2 (60–90 Days):**
- **Viral Coefficient:** 0.3+ (shared reports → roommate installs)
- **Revenue:** $500+ (100 conversions × $9.99)
- **App Store Rating:** 4.5+ stars (focus on accuracy and speed)

**Long-Term (6 Months):**
- **MAU:** 10,000+ (seasonal spike in May–August)
- **Lifetime Value (LTV):** $9.99 (one-time purchase model)
- **Expansion:** Employment contract analysis (same tech, 2nd vertical)

---

## Dependencies & Blockers

### Pre-Development (Winston / Architecture Phase)
- [ ] Select AI model (GPT-4 vs. Claude) based on cost/latency/accuracy
- [ ] Provision Vercel/Cloudflare edge function
- [ ] Set up API key in edge function env
- [ ] Define edge function I/O schema (text in, JSON out)

### Pre-Launch (App Store Connect)
- [ ] Create App Store Connect app listing
- [ ] Set up subscription products (annual, monthly, lifetime)
- [ ] Upload app icon, screenshots (Sally's deliverable)
- [ ] Write App Store description (copy from intake + PRD)
- [ ] Submit Privacy Policy & Terms of Service URLs

### External Dependencies
- **OpenAI or Anthropic API:** Required for clause analysis (edge function calls this API)
- **Apple Developer Account:** Required for TestFlight & App Store submission
- **Domain for Privacy/Terms:** Host policy pages (e.g., moveproof.com/privacy)

---

## Out of Scope (MVP)

The following features are NOT in MVP. Document here for future phases:

### Phase 2 (Post-Launch Enhancements)
- **State-specific analysis:** User selects state → analysis includes state tenant law references
- **Clause comparison:** Compare your lease to "typical" leases in your city
- **Landlord negotiation templates:** Pre-written email templates for common requests
- **Employment contract analysis:** Same scanning + analysis, new vertical
- **Web version:** Cross-platform (requires Supabase backend for user accounts)

### Explicitly NOT Included
- **Live lawyer chat:** Out of scope (liability, cost)
- **Legal document generation:** Out of scope (requires licensed attorney oversight)
- **Lease signing/e-signature:** Out of scope (use DocuSign, HelloSign)
- **Renter's insurance recommendations:** Out of scope for MVP

---

## Timeline & Phasing

**This PRD covers MVP only.** Estimated sprint: 6–8 weeks (40–50 stories @ 1–3 hours each = 60–150 dev hours).

### Phase Breakdown (BMAD Factory Standard)
- **Phase 0 (Planning):** Project Lead spawns Sally (UX), Winston (Architecture), Bob (Stories) — 1 week
- **Phase 1 (Design):** Sally delivers `ux-design.md` with screens, flows, components — 1 week
- **Phase 2 (Build):** Amelia implements stories sequentially — 4–6 weeks
- **Phase 3 (Test):** Murat writes flow tests, runs full suite — 1 week
- **Phase 4 (QA):** Kelly runs QA checklist, files bugs — 3–5 days
- **Phase 5 (Ship):** TestFlight → App Store submission — 1 week (+ Apple review time)

**Total: 8–10 weeks from kickoff to App Store submission.**

---

## Appendix: Story Format & Acceptance Criteria Guidelines

**For Bob (Story Writer) — Reference when generating `epics.md`:**

### Story Format (Sacred)
All stories MUST use this format:
```
Story {N}.{M}: {Title}
```

Examples:
- Story 1.1: Onboarding Welcome Screen
- Story 2.3: OCR Text Extraction via Vision Framework
- Story 6.4: StoreKit 2 Purchase Flow

**Never use:** US-1, FOUND-001, AGENT-001, or any other format.

### Acceptance Criteria (Testable Checkboxes)
Each story must include:
- [ ] Specific, testable criteria (not vague goals)
- [ ] UI states covered (empty, loading, error, success)
- [ ] Edge cases handled (network failure, permission denied, etc.)

**Example (Good):**
```markdown
Story 2.1: Camera Scan Interface

Description: User can open camera to scan a lease page with auto-edge detection.

Acceptance Criteria:
- [ ] Tapping "Scan Lease" opens camera with document scan mode
- [ ] Camera displays edge detection overlay (green box around detected document)
- [ ] Tapping shutter button captures photo and dismisses camera
- [ ] Captured photo appears in preview screen with "Use Photo" / "Retake" buttons
- [ ] "Use Photo" triggers OCR extraction
- [ ] Permission denied → show alert with Settings link
- [ ] Camera unavailable (simulator) → show "Camera not available" error
```

**Example (Bad — Too Vague):**
```markdown
Story 2.1: Camera Scan

Description: Add camera scanning.

Acceptance Criteria:
- [ ] Camera works
- [ ] User can scan document
```

### Effort Estimation
- **1 hour:** Single screen, minimal logic (e.g., static onboarding screen)
- **2 hours:** Moderate complexity (e.g., ViewModel + API call + error handling)
- **3 hours:** Complex integration (e.g., StoreKit 2 purchase flow with restore)

Stories exceeding 3 hours should be split into smaller vertical slices.

---

## Sign-Off

This PRD is complete and ready for:
1. **Sally (UX Designer):** Read this PRD → create `ux-design.md` with screens, flows, components
2. **Winston (Architect):** Read this PRD → create `architecture.md` with ADRs, tech choices, data flow
3. **Bob (Story Writer):** Read PRD + UX + Architecture → create `epics.md` with detailed stories

**PM (John):** PRD approved 2026-02-28.

**Next Steps:**
- PL spawns Sally (UX design)
- PL spawns Winston (architecture)
- After both complete, PL spawns Bob (story generation)
