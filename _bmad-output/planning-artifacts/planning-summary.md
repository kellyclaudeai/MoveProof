# MoveProof — Planning Summary

**Project ID:** moveproof
**Platform:** iOS
**Phase:** Planning Complete
**Date:** 2026-02-28

---

## Planning Artifacts

| Artifact | Status | Location |
|----------|--------|----------|
| Product Brief | ✅ Complete | `intake.md` |
| PRD | ✅ Complete | `_bmad-output/planning-artifacts/prd.md` |
| UX Design | ✅ Complete | `_bmad-output/planning-artifacts/ux-design.md` |
| UX Mockups | ✅ Complete | `_bmad-output/planning-artifacts/designs/` (7 PNG mockups + 5 HTML prototypes) |
| Architecture | ✅ Complete | `_bmad-output/planning-artifacts/architecture.md` |
| Readiness Gate | ✅ PASS (concerns resolved) | `_bmad-output/planning-artifacts/readiness-gate.md` |
| Epics & Stories | ✅ Complete | `_bmad-output/planning-artifacts/epics.md` |

---

## Project Overview

**What It Does:**
MoveProof is an iOS app for renters. Photograph any section of your lease → AI flags risky, unusual, or landlord-favorable clauses in plain English and tells you what to push back on before signing.

**Target Users:**
- Young renters (22-35) signing apartment leases in new cities
- First-time renters without parental guidance
- Serial renters burned by surprise lease terms
- Remote signers who can't tour properties

**Business Model:**
- **Free tier:** 5 total scans (covers 1 full lease review)
- **Paid tier:** $19.99 Annual (hero), $3.99 Monthly, $29.99 Lifetime
- **Features:** Unlimited scans, PDF export, iCloud sync

---

## Technical Stack

**Platform:** iOS 18.0+
**Architecture:** SwiftUI + MVVM + SwiftData + CloudKit
**Core Tech:**
- Apple Vision framework (on-device OCR)
- Edge function for AI analysis (stateless)
- StoreKit 2 (3-tier paywall)
- CloudKit (Pro tier sync only)

**Key Decisions:**
- No Supabase backend (local-first + CloudKit)
- Native PDFKit for PDF export (zero dependencies)
- Unlimited local storage for all users (Pro adds sync)

---

## Sprint Scope

**Total Stories:** 46 (consolidated from 68 UX estimate)
**Estimated Hours:** 96 hours
**Sprint Duration:** 6-8 weeks
**Epics:** 8 (Foundation, Onboarding, Scanning, Analysis, History, Free Tier, Paywall, Settings)

**Story Format:** Story {N}.{M}: {Title}
**Story Size:** 1-3 hours each (vertical slices)

---

## Readiness Gate

**Decision:** ⚠️ CONCERNS → ✅ RESOLVED

**Concerns Addressed:**
1. ✅ Story count mismatch (68 → 46 vertical slices)
2. ✅ PDF generation library decided (native UIGraphicsPDFRenderer)
3. ✅ Scan history limits clarified (unlimited local storage, Pro adds sync)

**Quality Score:** 9.25/10

---

## Implementation Readiness

**Ready for Implementation:** ✅ YES

**Next Steps:**
1. Spawn Amelia (Dev) for parallel story implementation
2. Track story state: CREATED → IN_DEV → IN_REVIEW → DONE | BLOCKED
3. Spawn Quinn (QA) for test automation after core features
4. Generate implementation summary after all stories complete

**Dependencies Mapped:** ✅ All stories have clear prerequisites
**Architecture Validated:** ✅ Zero tech stack deviations
**UX Validated:** ✅ All screens designed with mockups

---

## Key Risks & Mitigations

**Risk:** OCR quality on poor-quality lease photos
**Mitigation:** Apple Vision framework + edge detection + user guidance UI

**Risk:** AI analysis accuracy on unusual clause phrasing
**Mitigation:** Common clause library + structured prompt engineering

**Risk:** CloudKit sync reliability
**Mitigation:** Pro tier only, graceful degradation, local-first architecture

---

**Planning phase complete. Ready to begin implementation.**
