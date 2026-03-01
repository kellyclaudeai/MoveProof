# MoveProof — Implementation Readiness Gate

**Project:** moveproof  
**Platform:** iOS  
**Reviewed By:** John (PM, iOS Factory)  
**Date:** 2026-02-28  
**Decision:** ⚠️ **CONCERNS** (Address before story generation)

---

## Executive Summary

The planning artifacts (PRD, Architecture, UX Design) are **high quality and 85% ready** for implementation. All core features are covered, architecture is sound, and UX design is comprehensive. However, **three clarifications are needed** before Bob (Story Writer) generates epics to ensure smooth implementation.

**Recommendation:** Address concerns below (est. 3 hours total), then proceed to story generation.

---

## ✅ Strengths - Excellent Planning

### 1. Complete Requirements Coverage
- ✅ All PRD features mapped to Architecture (Vision OCR, edge function AI, SwiftData, CloudKit, StoreKit 2)
- ✅ All user flows represented in UX Design (scan → analyze → save → export)
- ✅ Onboarding + Paywall included as factory defaults (correctly scoped)
- ✅ iOS 18.0 deployment target correctly specified (no iOS 26 confusion)

### 2. Architecture Alignment with PRD
- ✅ **Zero tech-stack.md deviations** verified (SwiftUI, SwiftData, CloudKit, StoreKit 2 native)
- ✅ **ADRs document all key decisions:**
  - No Supabase backend (local-first + CloudKit Pro sync)
  - Apple Vision OCR (on-device, privacy-preserving, free)
  - Edge function for AI analysis (stateless, cost-effective)
  - StoreKit 2 native (no RevenueCat)
- ✅ **Integration dependency map** thorough (Vision, StoreKit, CloudKit, edge function)
- ✅ **Data models** well-defined (Lease, LeaseScan, FlaggedClause with CloudKit sync)

### 3. UX Design Completeness
- ✅ **16 screens fully specified** (layouts, measurements, interactions, accessibility)
- ✅ **Component library defined** (ClauseCard, LeaseRowCard, RiskBadge with variants)
- ✅ **Error states covered** (camera permission, network failure, OCR failure, paywall errors)
- ✅ **Accessibility extensively documented** (VoiceOver, Dynamic Type, WCAG AA contrast, Reduce Motion)
- ✅ **Handoff notes for Bob** (epic structure, story format reminders, testing guidance)

### 4. Technical Feasibility
- ✅ SwiftData + CloudKit Pro sync is proven iOS pattern
- ✅ StoreKit 2 integration well-documented (Product IDs, entitlement checking, restore)
- ✅ Vision framework OCR mature and reliable (iOS 13+)
- ✅ Edge function approach validated (stateless, scales, low cost)

---

## ⚠️ Concerns - Address Before Story Generation

### 1. Story Count Mismatch (Medium Priority) ⏱️ 1 hour

**Issue:**
- **PRD estimate:** 40-50 stories (6-8 week sprint, 60-150 dev hours)
- **UX estimate:** ~68 stories (8 epics, detailed in UX handoff notes)
- **Gap:** 35% over estimate (18-28 extra stories)

**Impact:**
- Could extend timeline from 6-8 weeks to 8-10 weeks
- Or require descoping optional features

**Root Cause:**
- Likely difference in story granularity assumptions (PRD assumes 2-3 hour stories, UX broke down to 1 hour units)

**Resolution Required:**
- **PL + Bob:** Review UX epic estimates before generating stories
- **Options:**
  - A) **Validate 68 is accurate** (adjust timeline estimate in PRD to 8-10 weeks)
  - B) **Combine stories into larger vertical slices** (align with 40-50, 2-3 hours each)
  - C) **Descope optional features** (e.g., camera auto-mode → manual-only for MVP, defer sync status UI to Phase 2)

**Recommendation:** Option B (combine stories). Many UX stories can merge:
- Example: "Camera scan interface" + "Auto-edge detection" + "Flash toggle" → Single 3-hour story
- Epic 2 (Camera/OCR): 10 stories → consolidate to 6-7 stories
- Epic 3 (Clause Analysis): 12 stories → consolidate to 8-9 stories
- **Realistic total:** 45-50 stories (aligns with PRD)

**Action:** Bob validates story consolidation approach with PL before writing epics.md.

---

### 2. PDF Generation Library Not Decided (Medium Priority) ⏱️ 2 hours

**Issue:**
- **Architecture says:** "SwiftUI → PDF or third-party lib (consider rendering performance)"
- **UX expectation:** "Formatted report with risk color coding, shareable via share sheet"
- **Missing:** Final implementation approach

**Impact:**
- Affects Epic 7 (Pro Features) story complexity
- PDF generation story could be 1 hour (native PDFKit) or 3 hours (third-party integration)

**Options:**
1. **Native PDFKit** (UIGraphicsPDFRenderer)
   - Render ClauseCard SwiftUI views → snapshot images → add to PDF pages
   - Pros: No dependencies, full control, free
   - Cons: Requires manual layout (headers, footers, page breaks)
   - **Estimated complexity:** 2-3 hours (one story)

2. **Third-Party (e.g., SwiftUIPrint, PDFGenerator)**
   - Declarative SwiftUI → PDF conversion
   - Pros: Less code, automatic pagination
   - Cons: Dependency, potential maintenance issues
   - **Estimated complexity:** 1-2 hours (one story)

**Recommendation:** **Native PDFKit** (option 1) for MVP.
- Reasons:
  - No external dependencies (aligns with tech-stack.md "minimize dependencies" principle)
  - Full control over formatting (risk color coding, headers, disclaimers)
  - Performance acceptable for 20-30 page reports
  - Proven approach (many iOS apps use UIGraphicsPDFRenderer)

**Action:** Winston documents PDF generation approach in architecture.md (update section 7) before Bob writes stories. Include code snippet or pseudocode for rendering approach.

**Suggested Architecture Update:**
```markdown
## PDF Generation (Pro Feature)

**Approach:** Native UIGraphicsPDFRenderer (PDFKit)

**Implementation:**
1. Create `PDFReportGenerator` service
2. Render ClauseCard views as UIImage snapshots (UIHostingController)
3. Add images to PDF pages with headers/footers
4. Include risk summary table, legal disclaimer footer
5. Return PDF Data → share via UIActivityViewController

**Acceptance Criteria:**
- PDF includes all flagged clauses (sorted by risk)
- Risk badges rendered with correct colors
- Legal disclaimer on every page footer
- File size <5MB for typical 20-page report
```

---

### 3. Scan History Limits Clarification (Low Priority) ⏱️ 15 min

**Issue:**
- PRD says "Free: local storage only, Pro: iCloud sync" but doesn't specify if free tier has a **storage limit**
- **Options:**
  - A) **Unlimited local storage** (free tier can save 100+ leases locally, Pro adds sync only)
  - B) **Limited local storage** (e.g., max 5 saved leases for free, Pro = unlimited + sync)

**Current State:**
- UX Design shows "My Leases" screen with no free tier limits mentioned
- Architecture uses SwiftData (no built-in row limits)
- PRD "Free Tier" section lists "5 total scans" but doesn't mention saved lease limits

**Impact:**
- If limited (option B), UX needs "Upgrade to save more leases" prompt (1 additional story)
- If unlimited (option A), no UX changes needed

**Business Model Consideration:**
- **Unlimited local storage (A)** aligns with PRD's "one-time $9.99 purchase" model (value prop is sync + PDF export, not storage)
- **Limited storage (B)** feels artificially restrictive (users scanning one lease don't need Pro)

**Recommendation:** **Unlimited local storage (option A)** for free tier.
- Free tier limits: **5 scans** (covers one full lease review)
- Free tier can **save unlimited leases locally** (no sync, no PDF export)
- Pro tier adds: **Unlimited scans + iCloud sync + PDF export**

**Action:** John (PM) updates PRD "Free Tier" section to clarify:
```markdown
### Free Tier
- **5 total scans** (typically covers one full lease review: ~20–30 pages)
- **Save unlimited leases locally** (no cloud sync)
- Full clause analysis and risk flagging
- No account required
- Scan history stored locally (not synced)
```

**No UX changes needed** (current design already supports this).

---

## 📋 Optional Improvements (Can Address During Implementation)

These won't block story generation but would strengthen the final product:

### 4. CloudKit Sync Status UI (Phase 2 Candidate)

**Current State:**
- Architecture: Detailed CloudKit integration (NSPersistentCloudKitContainer, conflict resolution)
- UX Design: Settings toggle exists, but no sync status indicator

**Missing:** Visual feedback for Pro users (e.g., "Syncing...", "Last synced 2 min ago", sync error alerts)

**Impact:** Pro users won't know if sync is working (could cause "Why isn't my lease on my iPad?" support tickets)

**Recommendation:** Add 1 story to Epic 7 (Pro Features):
- **Story 7.X:** CloudKit Sync Status Indicator
  - Label below "iCloud Sync" toggle: "Last synced 2 minutes ago" (gray text)
  - Updates automatically when CloudKit sync completes
  - Error state: "Sync failed — tap to retry" (red text, tappable)
  - Effort: 2 hours

**Alternatively:** Defer to Phase 2 if CloudKit "just works" silently (Apple handles retries, conflict resolution automatically). Monitor support tickets post-launch.

**Action:** Bob includes this story in epics.md with "Optional (Phase 2 candidate)" label. Amelia can skip if timeline tight.

---

### 5. Edge Function Provider Selection (Non-Blocking)

**Current State:**
- Architecture says: "Choose GPT-4 Turbo (pending cost/latency testing)" and "Vercel Edge vs Cloudflare Worker"

**Impact:** Minimal — both options work, API contract defined, app code unchanged regardless

**Recommendation:** Winston finalizes during implementation (doesn't block Amelia from starting other epics).
- Suggested approach: Deploy minimal edge function to both Vercel and Cloudflare, test with 10 sample leases, measure latency + cost
- Document final choice in edge function README when deployed
- Expected decision: **Cloudflare Worker** (faster cold starts, $0 at low volume, simpler deployment)

**Action:** No PRD/UX changes needed. Winston documents choice in architecture.md when finalized.

---

### 6. Camera Auto-Capture Refinement Flag

**Current State:**
- UX Design specifies ambitious camera interface:
  - Auto-edge detection with green overlay
  - 1.5 second hold timer → auto-capture
  - Auto/manual mode toggle
  - Circular progress animation on shutter button

**Risk:** Edge detection + auto-capture timing might need UX iteration beyond initial 2-3 hour story estimates.

**Recommendation:** Flag Epic 2 (Camera/OCR) stories as "May require UX refinement iteration."
- Consider **manual-only mode for MVP** if auto-capture proves finicky (defer auto-mode to 1.1 update)
- Auto-edge detection (green box overlay) is standard iOS VisionKit behavior (low risk)
- Auto-capture timer might need tweaking based on user testing (e.g., 1.5s too fast? 2.5s too slow?)

**Action:** Bob notes in Epic 2 description: "Camera auto-capture may require iteration during QA. Fallback: Manual-only mode for MVP."

---

### 7. Legal Policy URLs (Pre-Launch Blocker, Not Planning Blocker)

**Current State:**
- PRD says "Host policy pages (e.g., moveproof.com/privacy)"
- Architecture doesn't specify who creates these
- UX Design links to Privacy Policy and Terms of Service (web views)

**Impact:** Required for App Store submission (Phase 4), but doesn't block implementation (Phase 2-3)

**Recommendation:** Confirm PL has legal policy URLs ready before TestFlight Beta (Phase 3).
- Temporary solution: Use placeholder localhost URLs for internal testing
- Final URLs needed before public TestFlight or App Store submission
- Suggested provider: Termly.io (free tier, generates compliant policies)

**Action:** PL adds to pre-launch checklist (not a planning concern for Bob).

---

## 🎯 Summary: Required Actions Before Story Generation

| # | Action | Owner | Time | Blocking? |
|---|--------|-------|------|-----------|
| 1 | **Story count reconciliation** | PL + Bob | 1 hour | ✅ Yes |
| 2 | **PDF generation approach decision** | Winston | 2 hours | ✅ Yes |
| 3 | **Scan history limits clarification** | John (PM) | 15 min | ✅ Yes |
| 4 | CloudKit sync status UI (optional) | Bob | 0 min (note in epics) | ❌ No |
| 5 | Edge function provider selection | Winston | 0 min (defer to implementation) | ❌ No |
| 6 | Camera auto-capture refinement flag | Bob | 0 min (note in epics) | ❌ No |

**Total Required Time:** ~3 hours (Actions 1-3 only)

---

## ✅ Approval Criteria

Once the 3 required actions above are complete, this planning is **READY FOR STORY GENERATION**.

Bob (Story Writer) can proceed to create `epics.md` with confidence that:
- All features are well-defined and aligned across PRD, Architecture, and UX
- Technical implementation is feasible with specified tools
- Story estimates are realistic (40-50 stories, 2-3 hours each)
- No missing requirements or conflicting specifications

---

## 🚦 Final Recommendation

**Decision:** ⚠️ **CONCERNS** (not FAIL, not PASS)

**Next Steps:**
1. **John (PM):** Update PRD Free Tier section (scan history limits clarification) — 15 min
2. **Winston:** Document PDF generation approach in architecture.md — 2 hours
3. **PL + Bob:** Validate story count consolidation approach — 1 hour
4. **Once complete:** PL spawns Bob → generates `epics.md` with 40-50 detailed stories

**Timeline Impact:** +1 day (3 hours of work, spread across team)

**Expected Outcome:** Clean story generation, smooth handoff to Amelia (Implementation), no mid-sprint surprises.

---

**Reviewed By:** John (PM, iOS Factory)  
**Date:** 2026-02-28  
**Status:** ⚠️ CONCERNS — Address 3 items above, then proceed

---

## Appendix: Planning Quality Scorecard

| Category | Score | Notes |
|----------|-------|-------|
| **Requirements Coverage** | 10/10 | All PRD features mapped to Architecture + UX |
| **Architecture Alignment** | 9/10 | Excellent ADRs, minor gaps (PDF lib, edge function) |
| **UX Completeness** | 10/10 | 16 screens, components, accessibility, error states |
| **Technical Feasibility** | 10/10 | Proven iOS patterns, no risky dependencies |
| **Story Readiness** | 7/10 | Story count mismatch needs reconciliation |
| **Consistency** | 9/10 | Minor gaps (scan limits, sync status UI) |
| **Testability** | 9/10 | Error states covered, flow tests identified |
| **Documentation Quality** | 10/10 | Clear, detailed, well-structured |

**Overall Score:** 9.25/10 — Excellent planning, minor clarifications needed.

---

**End of Readiness Gate Document**
