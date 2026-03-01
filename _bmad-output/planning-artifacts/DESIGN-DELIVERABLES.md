# MoveProof — Design Deliverables Summary

**Project:** moveproof  
**Platform:** iOS 18.0+  
**Designer:** Sally (UX Designer, iOS Factory)  
**Delivered:** 2026-02-28

---

## 📦 Deliverables

### 1. UX Design Document
**File:** `ux-design.md`  
**Size:** 60,570 bytes (~60 KB)  
**Pages:** ~150 (formatted)

**Contents:**
- Design philosophy and visual language
- Color system and typography specifications
- Complete navigation structure
- 16 detailed screen designs with wireframe-level detail
- Reusable component library (ClauseCard, LeaseRowCard, RiskBadge)
- Responsive design and accessibility guidelines
- Animation and micro-interaction specifications
- Error states and edge case handling
- Legal disclaimers and compliance requirements
- Handoff notes for Winston (Architect) and Bob (Story Writer)

**Key Sections:**
1. Onboarding flow (4 screens)
2. Home screen (empty + populated states)
3. Camera & scanning interface (3 screens)
4. Clause analysis results (2 screens)
5. Scan history & organization (3 screens)
6. Paywall (3-tier pricing)
7. Settings & legal screens
8. Components library (3 reusable components)

---

### 2. Visual Mockups (HTML)
**Directory:** `designs/`  
**Format:** Interactive HTML files (viewable in any browser)

**Files:**
1. `01-onboarding-welcome.html` — Onboarding welcome screen
2. `06-home-with-leases.html` — Home screen with saved leases
3. `07-camera-scan.html` — Camera scan interface
4. `10-clause-results.html` — Clause analysis results
5. `15-paywall.html` — Paywall (3-tier pricing)

**Device Frame:** iPhone 15 Pro (393×852 logical pixels)  
**Visual Style:** iOS-native with SF system font, proper spacing, shadows

**See:** `designs/README.md` for viewing instructions and design specifications

---

## 🎯 Design Highlights

### Camera-First UX
- **Zero-friction scanning:** Tap "Scan Lease" → camera opens immediately
- **Auto-capture mode:** Detects document edges, captures automatically when stable
- **Visual guidance:** Rounded rectangle frame with corner indicators
- **Instruction overlays:** "Position document within frame" → "Hold steady..." → "Tap to capture"

### Risk Visualization System
- **Color-coded hierarchy:** Red (high) → Amber (medium) → Green (low)
- **Multi-modal indicators:** Color + icon + text label (accessibility compliant)
- **Badge system:** Compact badges for inline display (risk counts, summaries)
- **Card design:** Clause cards with risk-appropriate borders and icons

### Frictionless Onboarding
- **4-screen flow:** Welcome → How It Works → Pricing → Permission
- **Skippable (except camera permission):** User can skip to home screen from screens 1-3
- **Clear value proposition:** "Understand Your Lease Before You Sign" (headline)
- **Pricing transparency:** Free vs Pro comparison upfront (screen 3)

### Paywall Strategy
- **3-tier pricing:** Annual (hero) → Monthly → Lifetime
- **Visual hierarchy:** Annual plan elevated with gradient, shadow, and "BEST VALUE" badge
- **Trigger points:** After 5th scan (blocking), "Share Report" button (soft), Settings "Go Pro"
- **Feature parity:** All tiers include same features (differentiated by billing frequency)

---

## 📐 Design System Quick Reference

### Colors
| Purpose | Hex | Name |
|---------|-----|------|
| Brand Primary | `#2563EB` | Blue 600 |
| High Risk | `#DC2626` | Red 600 |
| Medium Risk | `#F59E0B` | Amber 500 |
| Low Risk | `#059669` | Emerald 600 |
| Background | `#FFFFFF` | White |
| Secondary BG | `#F9FAFB` | Gray 50 |
| Text Primary | `#111827` | Gray 900 |
| Text Secondary | `#6B7280` | Gray 500 |

### Typography (SF Pro)
| Style | Size | Weight | Usage |
|-------|------|--------|-------|
| Large Title | 34pt | Bold | Screen titles |
| Title 1 | 28pt | Bold | Section headers |
| Title 2 | 22pt | Bold | Card titles |
| Headline | 17pt | Semibold | Emphasized body |
| Body | 17pt | Regular | Primary content |
| Callout | 16pt | Regular | Secondary content |
| Footnote | 13pt | Regular | Legal disclaimers |

### Spacing Scale
- **Small:** 8pt
- **Medium:** 16pt
- **Large:** 24pt
- **XL:** 32pt

### Corner Radius
- **Buttons:** 12pt
- **Cards:** 16pt
- **Badges:** 6-8pt
- **Modals:** 20pt (top corners)

---

## 🔄 Handoff Instructions

### For Winston (Architect)

**Read Next:** `ux-design.md` → Focus on "Handoff Notes for Winston"

**Key Technical Decisions Needed:**
1. **Edge Function Provider:** Vercel Edge vs. Cloudflare Worker
   - UX expectation: Analysis completes in <5 seconds per page
   - See Screen 3.3 (Analysis Loading) for progress indicators

2. **OCR Implementation:** Apple Vision framework (client-side)
   - See Screen 3.1 (Camera Scan) for UI/UX requirements
   - Text extraction step shown in loading sequence (Screen 3.3)

3. **CloudKit Sync:** NSPersistentCloudKitContainer (Pro tier)
   - See Screen 7.1 (Settings) for iCloud Sync toggle UI
   - Settings row disabled if user not signed into iCloud

4. **StoreKit 2 Products:** 3 IAP products (annual, monthly, lifetime)
   - See Screen 6.1 (Paywall) for exact pricing and UI layout
   - "Restore Purchases" button required (App Store policy)

5. **PDF Generation:** SwiftUI → PDF rendering (Pro feature)
   - See Screen 4.1 bottom bar "Share Report" button
   - Must include risk color coding in PDF output

**API Contract (Edge Function):**
```json
// Request
{
  "text": "Extracted OCR text (500-2000 words typical)"
}

// Response
{
  "clauses": [
    {
      "id": "uuid",
      "originalText": "Clause text from lease",
      "summary": "Plain-English explanation",
      "riskLevel": "high" | "medium" | "low",
      "negotiationGuidance": "What to ask landlord..."
    }
  ]
}
```

**Data Model Validation:**
Confirm SwiftData models support:
- Lease → LeaseScan one-to-many relationship
- LeaseScan embeds FlaggedClause array (not separate models)
- CloudKit sync compatibility (NSPersistentCloudKitContainer requirements)

---

### For Bob (Story Writer)

**Read Next:** `ux-design.md` → Focus on "Handoff Notes for Bob"

**Epic Structure (Suggested):**
1. **Epic 1:** Onboarding Flow (8 stories) — Screens 1.1-1.4
2. **Epic 2:** Camera Scanning & OCR (10 stories) — Screens 3.1-3.3
3. **Epic 3:** Clause Analysis (12 stories) — Screens 4.1-4.2
4. **Epic 4:** Scan History (8 stories) — Screens 5.1-5.3
5. **Epic 5:** Home Screen (6 stories) — Screens 2.1-2.2
6. **Epic 6:** Paywall & IAP (10 stories) — Screen 6.1
7. **Epic 7:** Pro Features (8 stories) — CloudKit, PDF export, share
8. **Epic 8:** Settings & Legal (6 stories) — Screen 7.1

**Total Estimated:** ~68 stories

**Story Format (Sacred):**
```
Story X.Y: [Title]

Description:
[What the user does and sees]

Acceptance Criteria:
- [ ] Specific, testable criteria (not vague goals)
- [ ] UI states covered (empty, loading, error, success)
- [ ] Edge cases handled

Effort: [1-3 hours]
```

**Visual Reference:**
Use the HTML mockups in `designs/` for visual acceptance criteria. Example:

**Story 4.1 Reference:** `designs/10-clause-results.html`
- Risk summary card layout (badge counts, overall assessment)
- Clause card design (border color, risk badge, summary text)
- Bottom action bar (Save, Share Report buttons)

---

### For Murat (QA Test Writer, Future)

**Critical User Flows (Priority 1):**
1. Onboarding → First Scan → Save Lease (happy path)
2. Free Tier Limit → Paywall → Purchase → Pro Features Unlocked
3. Camera Permission Denied → Settings Prompt → Re-enable
4. Scan → Analysis → View Clause Detail → Share Report (Pro)

**Edge Cases (Priority 2):**
- OCR failure (poor lighting, skewed page)
- Network failure during analysis
- StoreKit 2 purchase failure
- iCloud sync unavailable (not signed in)

---

## ✅ Design Checklist

**Completed:**
- [x] Comprehensive UX design document (60+ pages)
- [x] 16 screen designs with wireframe-level detail
- [x] 5 HTML mockups (key screens)
- [x] Component library (3 reusable components)
- [x] Color system and typography specifications
- [x] Accessibility guidelines (VoiceOver, Dynamic Type, WCAG AA)
- [x] Animation and micro-interaction specs
- [x] Error state handling
- [x] Legal disclaimers and compliance requirements
- [x] Handoff notes for Winston and Bob

**Out of Scope (Future Phases):**
- [ ] App icon design (logo designer's responsibility)
- [ ] Dark mode color variants (Phase 2)
- [ ] Additional screen mockups (11 screens documented but not visualized)
- [ ] Animated prototypes (Figma/Principle, not required for MVP)
- [ ] App Store screenshots (marketing deliverable, post-development)

---

## 📊 Design Metrics

### Screens Designed
- **Total screens documented:** 16
- **Visual mockups created:** 5 (31% coverage — key screens only)
- **Reusable components:** 3 (ClauseCard, LeaseRowCard, RiskBadge)

### Content Statistics
- **UX design document:** ~60 KB, ~150 pages formatted
- **HTML mockups:** 5 files, ~35 KB total
- **Design specifications:** 8 color definitions, 7 typography styles, 4 spacing scales

### Accessibility Compliance
- **Color contrast:** WCAG AA (4.5:1 minimum for body text)
- **VoiceOver:** All interactive elements labeled
- **Dynamic Type:** Full support (layouts adapt to user font size)
- **Reduce Motion:** Respects system setting (crossfade transitions)

---

## 🚀 Next Steps

1. **Winston (Architect):**
   - Read `ux-design.md` (focus on technical handoff notes)
   - Create `architecture.md` with:
     - ADRs (edge function provider, OCR integration, CloudKit setup)
     - Data flow diagrams (scan → OCR → analysis → storage)
     - SwiftData model definitions
     - API specifications (edge function contract)
     - Third-party dependencies (StoreKit 2, Vision, CloudKit)

2. **Bob (Story Writer):**
   - Wait for Winston's `architecture.md` to complete
   - Read `prd.md` + `ux-design.md` + `architecture.md`
   - Create `epics.md` with:
     - 8 epics (as outlined above)
     - ~68 user stories (1-3 hours each)
     - Acceptance criteria (reference visual mockups)
     - Effort estimates (total ~100-150 dev hours)

3. **Amelia (Developer, Future):**
   - After Bob completes `epics.md`
   - Implement stories sequentially
   - Reference `ux-design.md` for visual specs and `designs/` for mockups

4. **Murat (QA, Future):**
   - After Amelia completes implementation
   - Write flow tests based on critical user flows
   - Reference `ux-design.md` error state handling section

---

## 📞 Contact

**Designer:** Sally (UX Designer, iOS Factory)  
**Project Lead:** John (PM, iOS Factory)  
**Delivery Date:** 2026-02-28

**Files Delivered:**
- `ux-design.md` (this directory)
- `designs/` (HTML mockups + README)
- `DESIGN-DELIVERABLES.md` (this file)

**For questions or clarifications:**
- Review `ux-design.md` first (comprehensive documentation)
- Check `designs/README.md` for mockup viewing instructions
- Refer to `prd.md` for product requirements context

---

**End of Design Deliverables Summary**
