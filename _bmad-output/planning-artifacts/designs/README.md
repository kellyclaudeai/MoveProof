# MoveProof - Design Mockups

**Designer:** Sally (UX Designer, iOS Factory)  
**Created:** 2026-02-28  
**Project:** moveproof

---

## Overview

This directory contains high-quality iOS screen mockups for the MoveProof app. These mockups complement the detailed UX design document (`ux-design.md`) and provide visual references for Winston (Architect) and Bob (Story Writer).

---

## Mockup Files

### HTML Mockups (Interactive)

The following HTML files can be opened in any modern browser to view the mockups:

1. **`01-onboarding-welcome.html`** — Onboarding welcome screen
   - Hero illustration with gradient background
   - Value proposition headline
   - "Get Started" CTA button
   - Page indicator (1 of 4)
   - Legal disclaimer footer

2. **`06-home-with-leases.html`** — Home screen with saved leases
   - Navigation bar with settings icon
   - Scan summary card (free tier usage indicator)
   - "My Leases" section with lease cards
   - Floating action button (FAB) for new scan
   - Risk summary badges per lease

3. **`07-camera-scan.html`** — Camera scan interface
   - Full-screen camera view simulation
   - Document frame guide with corner indicators
   - Top bar (close, page counter, flash toggle)
   - Bottom controls (library, shutter, mode toggle)
   - Instruction text overlay

4. **`10-clause-results.html`** — Clause analysis results
   - Risk summary card with badge counts
   - Overall assessment callout
   - Clause cards sorted by risk level
   - Bottom action bar (Save, Share Report)
   - High/medium risk visual differentiation

5. **`15-paywall.html`** — Paywall (3-tier pricing)
   - Annual plan (hero, best value badge)
   - Monthly plan (standard card)
   - Lifetime plan (one-time purchase)
   - Feature list (all plans include)
   - Restore purchases footer

---

## How to View

### Option 1: Open in Browser (Recommended)
```bash
# Navigate to this directory
cd _bmad-output/planning-artifacts/designs/

# Open any HTML file in your default browser
open 01-onboarding-welcome.html
open 10-clause-results.html
open 15-paywall.html
```

### Option 2: Use a Local Server
```bash
# If you prefer a local server (optional)
python3 -m http.server 8000

# Then visit in browser:
# http://localhost:8000/01-onboarding-welcome.html
```

### Option 3: Convert to PNG (For Documentation)

If you need static PNG screenshots for documentation, use a browser screenshot tool:

**Using browser DevTools:**
1. Open HTML file in Chrome/Safari
2. Open DevTools (Cmd+Option+I)
3. Click "Toggle device toolbar" (Cmd+Shift+M)
4. Select "iPhone 15 Pro" (393×852)
5. Right-click on page → "Capture screenshot"

**Using command-line tools (macOS):**
```bash
# Install Playwright (if not already installed)
npm install -D @playwright/test

# Create screenshot script (example):
npx playwright screenshot 01-onboarding-welcome.html 01-onboarding-welcome.png
```

---

## Design Specifications

### Device Frame
- **Model:** iPhone 15 Pro (6.1" display)
- **Resolution:** 393×852 logical pixels (design size)
- **Scale:** @3x for production assets
- **Notch:** Dynamic Island simulation
- **Corner radius:** 55px (device frame), 45px (screen)

### Color System
- **Brand Primary:** #2563EB (Blue 600)
- **Brand Secondary:** #1E40AF (Blue 700)
- **High Risk:** #DC2626 (Red 600)
- **Medium Risk:** #F59E0B (Amber 500)
- **Low Risk:** #059669 (Emerald 600)
- **Background:** #F9FAFB (Gray 50)
- **Text Primary:** #111827 (Gray 900)
- **Text Secondary:** #6B7280 (Gray 500)

### Typography
- **Font:** -apple-system, SF Pro Display (system font)
- **Large Title:** 34px bold
- **Title 1:** 28px bold
- **Title 2:** 22px bold
- **Headline:** 17px semibold
- **Body:** 17px regular
- **Callout:** 16px regular
- **Footnote:** 13px regular

---

## Missing Mockups (Not Critical for MVP)

The following screens are documented in `ux-design.md` but do not have HTML mockups (low priority for visual reference):

- **02-onboarding-how-it-works.html** — 3-step illustration
- **03-onboarding-pricing.html** — Free vs Pro comparison
- **04-onboarding-permission.html** — Camera permission request
- **05-home-empty.html** — Home empty state
- **08-scan-preview.html** — Scan preview confirmation
- **09-analysis-loading.html** — Loading spinner
- **11-clause-detail.html** — Clause detail modal
- **12-my-leases-empty.html** — My Leases empty state
- **13-my-leases-list.html** — My Leases list view
- **14-lease-detail.html** — Individual lease detail
- **16-settings.html** — Settings screen

**Reason:** These screens follow standard iOS patterns (empty states, loading spinners, modals) that are well-documented in the UX design document. The 5 included mockups cover the most unique/custom UI patterns in the app.

---

## Notes for Winston (Architect)

### Key Technical Considerations

1. **Camera Interface (07-camera-scan.html):**
   - Requires AVFoundation camera integration
   - Document edge detection via Vision framework
   - Auto-capture vs. manual mode toggle

2. **Risk Visualization (10-clause-results.html):**
   - Color-coded borders and badges (red/amber/green)
   - Segmented control for filtering (All/High/Medium/Low)
   - Dynamic risk counts based on analysis results

3. **Paywall Layout (15-paywall.html):**
   - Annual card elevated (gradient + shadow + border)
   - StoreKit 2 purchase buttons
   - "Best Value" badge positioning

4. **Home Screen State Management (06-home-with-leases.html):**
   - Scan count tracking (3 of 5 free scans)
   - Dynamic lease list (empty state not shown here)
   - FAB button for quick scan access

---

## Notes for Bob (Story Writer)

### User Stories Implied by Mockups

Each mockup corresponds to multiple user stories. Reference these visuals when writing acceptance criteria:

**Example: Story based on `10-clause-results.html`:**
```
Story 4.1: Display Clause Analysis Results

Description:
After scan analysis completes, user sees a list of flagged clauses sorted by risk level, with a summary card showing risk counts.

Acceptance Criteria:
- [ ] Risk summary card displays at top with badge counts (X High, Y Medium, Z Low)
- [ ] Overall assessment text matches analysis results (warning if high-risk clauses found)
- [ ] Clause cards display with risk-appropriate border colors (red/amber/green)
- [ ] Each clause card shows: risk badge, title, and plain-English summary
- [ ] Clause cards sorted by risk level (High → Medium → Low)
- [ ] Tapping clause card opens detail modal (Screen 4.2)
- [ ] Bottom bar shows "Save" and "Share Report" buttons
- [ ] "Share Report" shows lock icon if free tier (paywall trigger)

Effort: 2 hours
```

---

## Design System Compliance

All mockups follow iOS Human Interface Guidelines (HIG):

✅ **Navigation:** Standard nav bars, back buttons, modal sheets  
✅ **Typography:** San Francisco system font, dynamic type support  
✅ **Color:** Semantic colors (destructive red, caution amber, success green)  
✅ **Layout:** Safe area insets, 16pt minimum padding, 44pt tap targets  
✅ **Accessibility:** Color + icon indicators (not color-only), WCAG AA contrast

---

## Version History

**v1.0 (2026-02-28):**
- Initial 5 HTML mockups created
- iPhone 15 Pro frame design
- iOS-native visual style

---

## Questions?

For questions about these mockups or the overall UX design, refer to:
- **`../ux-design.md`** — Full UX design document (60+ pages)
- **`../prd.md`** — Product requirements document

**Designer:** Sally (UX Designer, iOS Factory)  
**Date:** 2026-02-28
