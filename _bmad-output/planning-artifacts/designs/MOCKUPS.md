# MoveProof - iOS Screen Mockups (PNG)

**Generated:** 2026-02-28  
**Designer:** Sally (UX Designer, iOS Factory)  
**Tool:** Nano Banana 3 (Gemini 3.1 Flash Image Preview)  
**Project:** moveproof

---

## Overview

This directory contains **7 high-quality PNG mockups** of key iOS screens for the MoveProof app, generated using Nano Banana 3 (Gemini's native image generation). These mockups provide production-quality visual references for Winston (Architect) and Bob (Story Writer) to use during development.

All mockups follow the detailed specifications from `../ux-design.md` and adhere to iOS 18 design patterns, SF Pro typography, and the MoveProof color system.

---

## Generated Mockups

### 1. Onboarding Welcome Screen
**File:** `mockup-01-onboarding-welcome.png` (1.0 MB)

**Description:**
- Hero section with gradient background (#2563EB → #1E40AF)
- Friendly illustration of person scanning lease document
- Value proposition: "Understand Your Lease Before You Sign"
- "Get Started" CTA button
- Page indicator (1 of 4 dots)
- Legal disclaimer footer

**Key Features:**
- Gradient hero image (top 40%)
- Rounded white content area (bottom 60%)
- iOS 18 native button styles
- Proper safe area handling

---

### 2. Onboarding Camera Permission Screen
**File:** `mockup-02-onboarding-camera-permission.png` (959 KB)

**Description:**
- Large camera icon (80pt, centered)
- Permission request headline
- Privacy-focused messaging: "Your photos are never uploaded — OCR happens on-device"
- 🔒 Privacy badge
- "Allow Camera Access" button

**Key Features:**
- Centered vertical layout
- Clear privacy messaging
- iOS native permission flow pattern
- Ample whitespace for readability

---

### 3. Home Screen (Empty State)
**File:** `mockup-03-home-empty-state.png` (853 KB)

**Description:**
- Navigation bar with "MoveProof" large title
- Settings gear icon (top right)
- Empty state illustration: Folder with magnifying glass
- "Scan Your First Lease" headline
- Dual CTAs: "Scan Lease" (primary) + "Import from Photos" (secondary)

**Key Features:**
- Clean empty state design
- Prominent primary action button with shadow
- Secondary action clearly differentiated
- Friendly, approachable messaging

---

### 4. Camera/Scan Interface
**File:** `mockup-04-camera-scan-interface.png` (1.4 MB)

**Description:**
- Full-screen camera viewfinder (realistic document scan view)
- Semi-transparent top bar (close, page counter, flash toggle)
- Document frame guide with corner brackets
- Green edge detection overlay
- "Tap to capture" instruction text
- Bottom controls: Library thumbnail, shutter button, Auto/Manual toggle

**Key Features:**
- Professional camera UI with overlays
- Visual feedback for document detection
- Large circular shutter button (80pt)
- Auto-capture mode indication

---

### 5. Clause Analysis Results Screen
**File:** `mockup-05-clause-analysis-results.png` (1.1 MB)

**Description:**
- Risk summary card with badge counts (3 High, 5 Medium, 2 Low)
- Color-coded risk system (red/amber/green)
- Overall assessment callout: "⚠️ This lease has several clauses worth negotiating..."
- Scrollable clause cards with risk indicators
- Bottom action bar: "Save" + "Share Report" buttons

**Key Features:**
- Clear visual risk hierarchy
- Color + icon indicators (accessible)
- Swipeable clause cards
- Prominent action buttons

---

### 6. Scan History Screen
**File:** `mockup-06-scan-history.png` (1.0 MB)

**Description:**
- "My Leases" navigation title
- List of saved leases (3 visible cards)
- Each card shows:
  - Document icon with blue circular background
  - Address (e.g., "123 Main St Apt 4B")
  - Metadata (scan date, page count)
  - Color-coded risk summary
  - Right chevron for navigation

**Key Features:**
- Clean list design with cards
- Consistent spacing (12pt between cards)
- Visual hierarchy: Address → Metadata → Risk
- Easy scanning of lease history

---

### 7. Paywall Screen (3-Tier Pricing)
**File:** `mockup-07-paywall-screen.png` (1.0 MB)

**Description:**
- "Unlock Unlimited Scans" headline
- **Annual Plan** (hero card):
  - "BEST VALUE" badge
  - Gradient background (#2563EB → #1E40AF)
  - $19.99/year pricing
  - "Most popular" label
  - Prominent white CTA button
- **Monthly Plan**:
  - White card with border
  - $3.99/month pricing
  - "Billed monthly, cancel anytime"
- **Lifetime Plan**:
  - One-time $29.99 purchase
  - "Best for frequent movers" label
- Feature list below: "All plans include..."

**Key Features:**
- Clear visual hierarchy (gradient hero card)
- 3 distinct pricing tiers
- Feature comparison list
- Premium feel with shadows and gradients

---

## Design Specifications

### Device
- **Model:** iPhone 15 Pro (6.1" display)
- **Resolution:** Variable (AI-generated, high-fidelity)
- **Format:** PNG with sRGB color profile
- **File size:** ~850KB - 1.4MB per image

### Color System
- **Brand Primary:** #2563EB (Blue 600)
- **Brand Secondary:** #1E40AF (Blue 700)
- **High Risk:** #DC2626 (Red 600) / #FEF2F2 (background) / #B91C1C (text)
- **Medium Risk:** #F59E0B (Amber 500) / #FFFBEB (background) / #B45309 (text)
- **Low Risk:** #059669 (Emerald 600) / #F0FDF4 (background) / #15803D (text)
- **Background:** #FFFFFF (White) / #F9FAFB (Gray 50)
- **Text:** #111827 (Gray 900) / #6B7280 (Gray 500)
- **Borders:** #E5E7EB (Gray 200)

### Typography
All mockups use iOS native SF Pro font family:
- **Large Title:** 34pt Bold
- **Title 1:** 28pt Bold
- **Title 2:** 22pt Bold
- **Headline:** 17pt Semibold
- **Body:** 17pt Regular
- **Callout:** 16pt Regular
- **Footnote:** 13pt Regular

### Spacing & Layout
- **Base unit:** 4pt
- **Card padding:** 16-24pt
- **Horizontal margins:** 16pt minimum
- **Button height:** 56pt (large), 64pt (extra large)
- **Corner radius:** 8-20pt (contextual)
- **Safe area:** Dynamic Island, home indicator respected

---

## How to View Mockups

### Option 1: macOS Preview
```bash
cd /Users/austenallred/clawd/bmad-factory/projects/moveproof/_bmad-output/planning-artifacts/designs
open mockup-*.png
```

### Option 2: VS Code / Image Viewer
Simply double-click any PNG file to open in your preferred image viewer.

### Option 3: Web Browser
Drag and drop PNG files into Chrome/Safari for viewing.

---

## Generation Details

### Tool Used
**Nano Banana 3** (Gemini 3.1 Flash Image Preview)
- Model: `gemini-3.1-flash-image-preview`
- API Endpoint: `https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-flash-image-preview:generateContent`
- Configuration: `responseModalities: ["IMAGE", "TEXT"]`

### Prompts
Each mockup was generated with a detailed prompt specifying:
- Exact layout structure (navigation, content, actions)
- Color codes for all elements
- Typography specs (size, weight, color)
- Spacing and padding values
- iOS design patterns and conventions
- SF Symbol icons by name

### Generation Script
The mockups were generated using `generate_mockup.sh`:
```bash
#!/bin/bash
# Generate iOS mockup using Gemini API (Nano Banana 3)
# Usage: ./generate_mockup.sh "<prompt>" output-file.png
```

Full script available in this directory.

---

## Comparison with HTML Prototypes

This directory also contains HTML prototypes (from earlier work):
- `01-onboarding-welcome.html`
- `06-home-with-leases.html`
- `07-camera-scan.html`
- `10-clause-results.html`
- `15-paywall.html`

### HTML vs PNG Mockups

**HTML Prototypes:**
✅ Interactive (clickable buttons, hover states)  
✅ Responsive (adapts to window size)  
✅ Easy to edit (change colors, text, layout with code)  
❌ Requires browser to view  
❌ Not production-ready visuals  

**PNG Mockups (Nano Banana 3):**
✅ Production-quality visuals  
✅ Realistic iOS rendering  
✅ Easy to share and embed in docs  
✅ Can be used in presentations, Figma, etc.  
❌ Static (no interactivity)  
❌ Harder to edit (requires regeneration)  

**Recommendation:** Use **PNG mockups** for visual references, client presentations, and documentation. Use **HTML prototypes** for interactive demos and rapid iteration.

---

## Notes for Winston (Architect)

### Technical Implementation Guidance

1. **Navigation Patterns:**
   - Standard iOS navigation stack (push/pop)
   - Modal sheets for: Settings, Paywall, Clause Detail
   - Full-screen modals for: Camera interface

2. **Camera Interface (Mockup 04):**
   - Use `AVFoundation` for camera capture
   - Implement document edge detection with `Vision` framework
   - Support both auto-capture (timer-based) and manual modes
   - Overlay UI should respect safe areas

3. **Risk Visualization (Mockup 05, 06):**
   - Risk levels: `.high`, `.medium`, `.low` enum
   - Color mapping in theme system
   - Icons: `exclamationmark.triangle.fill`, `exclamationmark.circle.fill`, `checkmark.circle.fill`
   - Use `HStack` with badges for risk summary

4. **Paywall Layout (Mockup 07):**
   - Annual plan card uses `LinearGradient` with `shadow(radius:)`
   - Cards in `ScrollView` with `VStack(spacing: 16)`
   - "BEST VALUE" badge positioned with `.overlay()` modifier

---

## Notes for Bob (Story Writer)

### User Stories Derived from Mockups

Each mockup corresponds to user stories. Example acceptance criteria format:

**Example: Story 2.1 - Home Screen Empty State**

```
Story 2.1: Display Home Screen Empty State

Description:
When user has not scanned any leases yet, they see an empty state with a folder illustration, headline, and two action buttons.

Acceptance Criteria:
- [ ] Large title "MoveProof" displays in navigation bar
- [ ] Settings gear icon appears in top right
- [ ] Empty state illustration (folder with magnifying glass) displays centered
- [ ] Headline "Scan Your First Lease" displays below illustration (22pt Bold)
- [ ] Subheadline "Get instant AI analysis of risky clauses" displays below (17pt Regular, gray)
- [ ] Primary button "Scan Lease" displays with camera icon (blue, 64pt height)
- [ ] Secondary button "Import from Photos" displays above primary (gray, 56pt height)
- [ ] Buttons have 12pt spacing between them, 32pt from bottom safe area
- [ ] Tapping "Scan Lease" opens camera interface (Screen 3.1)
- [ ] Tapping "Import from Photos" opens photo picker
- [ ] Tapping settings icon presents Settings modal sheet

Effort: 1.5 hours

Visual Reference: mockup-03-home-empty-state.png
```

---

## Quality Assurance Checklist

Use these mockups to verify implementation:

### Visual Accuracy
- [ ] Colors match exactly (use Digital Color Meter on macOS)
- [ ] Typography sizes match (compare with scale tool)
- [ ] Spacing matches (use ruler overlay in design tools)
- [ ] Shadows and effects match visual weight
- [ ] Icons match SF Symbol names specified in UX doc

### iOS Compliance
- [ ] Safe area insets respected (notch, home indicator)
- [ ] Navigation patterns follow iOS HIG
- [ ] Button sizes meet 44pt minimum tap target
- [ ] Text supports Dynamic Type scaling
- [ ] Color contrast meets WCAG AA (4.5:1 minimum)

### Interaction Design
- [ ] Visual hierarchy guides eye correctly
- [ ] Primary actions are prominent (color, size, position)
- [ ] Destructive actions use red appropriately
- [ ] Empty states are friendly and actionable
- [ ] Loading states have clear progress indicators

---

## Version History

**v1.0 (2026-02-28):**
- Generated 7 PNG mockups using Nano Banana 3
- Covers key screens from UX design document
- Production-quality visuals for reference

---

## Questions?

For questions about these mockups or the UX design:
- **UX Design Document:** `../ux-design.md`
- **Product Requirements:** `../prd.md`
- **Architecture:** `../architecture.md`

**Designer:** Sally (UX Designer, iOS Factory)  
**Date:** 2026-02-28

---

**End of Mockups Documentation**
