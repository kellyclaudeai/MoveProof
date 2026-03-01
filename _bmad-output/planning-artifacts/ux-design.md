# MoveProof — UX Design Document

**Project:** moveproof  
**Platform:** iOS 18.0+  
**Designer:** Sally (UX Designer, iOS Factory)  
**Created:** 2026-02-28  
**Version:** 1.0

---

## Design Philosophy

MoveProof is designed around three core principles:

1. **Immediate Clarity:** Users should understand value within 3 seconds of opening the app
2. **Frictionless Scanning:** Camera-first UX with zero steps between tap and scan
3. **Trustworthy Presentation:** Risk information presented clearly without alarmism

### Visual Language

- **Modern iOS Native:** SF Symbols, system fonts, platform conventions
- **Clean & Focused:** White backgrounds, ample spacing, content-first
- **Color-Coded Risk:** Intuitive red/yellow/green system with accessible alternatives
- **Confidence-Building:** Professional but friendly, legal clarity without intimidation

---

## Color System

### Primary Colors
- **Brand Primary:** #2563EB (Blue 600) — Trust, professionalism, clarity
- **Brand Secondary:** #1E40AF (Blue 700) — Depth, emphasis

### Semantic Colors (Risk Levels)
- **High Risk:** #DC2626 (Red 600) — Danger, urgent attention
- **Medium Risk:** #F59E0B (Amber 500) — Caution, worth reviewing
- **Low Risk:** #059669 (Emerald 600) — Safe, standard terms
- **Neutral:** #6B7280 (Gray 500) — Informational

### UI Colors
- **Background:** #FFFFFF (White) — Primary surface
- **Secondary Background:** #F9FAFB (Gray 50) — Cards, sections
- **Border:** #E5E7EB (Gray 200) — Dividers, outlines
- **Text Primary:** #111827 (Gray 900) — Body text
- **Text Secondary:** #6B7280 (Gray 500) — Supporting text

### Accessibility
- All color combinations meet WCAG AA standards (4.5:1 contrast minimum)
- Risk levels include icon indicators (not color-only)
- Supports system Dark Mode (Phase 2)

---

## Typography

### System Font (San Francisco)
- **Large Title:** 34pt Bold — Screen titles
- **Title 1:** 28pt Bold — Section headers
- **Title 2:** 22pt Bold — Subsection headers
- **Title 3:** 20pt Semibold — Card titles
- **Headline:** 17pt Semibold — Emphasized body
- **Body:** 17pt Regular — Primary content
- **Callout:** 16pt Regular — Secondary content
- **Subheadline:** 15pt Regular — Captions
- **Footnote:** 13pt Regular — Legal disclaimers

### Dynamic Type
- All text supports iOS Dynamic Type scaling
- Layouts adapt to user font size preferences (Accessibility > Display & Text Size)

---

## Iconography

### SF Symbols (iOS System Icons)
- `doc.text.viewfinder` — Scan lease (home screen CTA)
- `shield.checkmark` — Security, trustworthiness
- `exclamationmark.triangle.fill` — High risk warning
- `exclamationmark.circle.fill` — Medium risk caution
- `checkmark.circle.fill` — Low risk approval
- `square.and.arrow.up` — Export/share
- `folder` — Saved leases
- `gear` — Settings
- `camera` — Camera permission
- `icloud` — Cloud sync (Pro)
- `doc.richtext` — PDF export (Pro)
- `star.fill` — Pro badge

### Custom Illustrations
- Onboarding hero images (3 screens) — Simple, friendly, on-brand
- Empty state illustrations (no scans yet)
- Error state illustrations (camera permission, network failure)

---

## Navigation Structure

### Tab Bar (None — Single-Flow App)
MoveProof uses a navigation stack without tabs (appropriate for task-focused apps).

**Why no tabs:**
- Single primary action (scan lease)
- Scan history accessed via dedicated button
- Settings as modal sheet
- Reduces cognitive load for first-time users

### Navigation Hierarchy

```
Launch
├── Onboarding (first launch only)
│   ├── Welcome
│   ├── How It Works
│   ├── Pricing Tiers
│   └── Camera Permission
│
└── Home Screen
    ├── Scan New Lease → Camera Interface
    │   └── Scan Result → Clause Analysis
    │       ├── Clause Detail (modal sheet)
    │       └── Save Lease (prompt)
    │
    ├── My Leases (push)
    │   └── Lease Detail (push)
    │       ├── Page View (push)
    │       └── Share Report (sheet)
    │
    ├── Settings (modal sheet)
    │   ├── About
    │   ├── Privacy Policy (web view)
    │   ├── Terms of Service (web view)
    │   └── Restore Purchases
    │
    └── Paywall (modal sheet, blocking after 5 scans)
```

---

## Screen Designs

## 1. Onboarding Flow

### 1.1 Screen: Welcome / Value Prop
**[See mockup: `01-onboarding-welcome.png`]**

**Layout:**
- **Hero Image:** Top 40% of screen
  - Illustration: Person holding phone scanning a lease document
  - Visual transition from confused → confident expression
  - Soft gradient background (#2563EB → #1E40AF)
  - Image bleeds to edges (no padding)

- **Content Area:** Bottom 60%
  - White background
  - Rounded top corners (24pt radius)
  - Content padding: 24pt horizontal, 32pt top

- **Headline:** 
  - Text: "Understand Your Lease Before You Sign"
  - Style: Title 1 (28pt Bold)
  - Color: Gray 900
  - Max width: 300pt (centered)
  - Spacing: 16pt below headline

- **Subheadline:**
  - Text: "AI-powered clause analysis in seconds"
  - Style: Body (17pt Regular)
  - Color: Gray 500
  - Max width: 280pt (centered)
  - Spacing: 32pt below subheadline

- **CTA Button:**
  - Text: "Get Started"
  - Style: Large button (height 56pt)
  - Background: Brand Primary (#2563EB)
  - Text color: White
  - Corner radius: 12pt
  - Full width minus 48pt padding
  - Bottom spacing: 24pt from safe area

- **Page Indicator:**
  - Position: Below CTA button, centered
  - Style: iOS native page control (4 dots)
  - Current page: Blue, others: Gray 300
  - Spacing: 16pt below CTA

**Interaction:**
- Tapping "Get Started" advances to Screen 1.2
- Swipe left to advance (optional, page control indicates swipeability)

**Accessibility:**
- Hero image: Decorative (accessibility label = "")
- Headline: Accessibility label matches text
- Button: "Get Started button, advances to next screen"

---

### 1.2 Screen: How It Works
**[See mockup: `02-onboarding-how-it-works.png`]**

**Layout:**
- **Header:**
  - Title: "How It Works"
  - Style: Large Title (34pt Bold)
  - Color: Gray 900
  - Padding: 24pt horizontal, 48pt top

- **3-Step Illustration:**
  - Vertical stack, equal spacing (32pt between items)
  - Each step: Icon (left) + Text (right)

**Step 1:**
- **Icon:** `doc.text.viewfinder` (SF Symbol)
  - Size: 48pt
  - Color: Brand Primary (#2563EB)
  - Background: Circular fill (Gray 100), 72pt diameter
- **Title:** "Scan"
  - Style: Headline (17pt Semibold)
  - Color: Gray 900
- **Description:** "Photograph any lease page"
  - Style: Callout (16pt Regular)
  - Color: Gray 500

**Step 2:**
- **Icon:** `brain` (SF Symbol, or custom AI icon)
  - Size: 48pt
  - Color: Brand Primary (#2563EB)
  - Background: Circular fill (Gray 100), 72pt diameter
- **Title:** "Analyze"
  - Style: Headline (17pt Semibold)
  - Color: Gray 900
- **Description:** "AI flags risky clauses instantly"
  - Style: Callout (16pt Regular)
  - Color: Gray 500

**Step 3:**
- **Icon:** `bubble.left.and.bubble.right` (SF Symbol)
  - Size: 48pt
  - Color: Brand Primary (#2563EB)
  - Background: Circular fill (Gray 100), 72pt diameter
- **Title:** "Negotiate"
  - Style: Headline (17pt Semibold)
  - Color: Gray 900
- **Description:** "Get talking points for your landlord"
  - Style: Callout (16pt Regular)
  - Color: Gray 500

- **CTA Button:** (Bottom of screen)
  - Text: "Continue"
  - Style: Same as Screen 1.1
  - Background: Brand Primary
  - Full width minus 48pt padding
  - Bottom spacing: 24pt from safe area

- **Skip Button:** (Top right)
  - Text: "Skip"
  - Style: Callout (16pt Regular)
  - Color: Gray 500
  - Position: Trailing edge, 16pt from top safe area

**Interaction:**
- "Continue" → Advances to Screen 1.3
- "Skip" → Jumps to Home Screen (dismisses onboarding)

---

### 1.3 Screen: Free & Pro Tiers
**[See mockup: `03-onboarding-pricing.png`]**

**Layout:**
- **Header:**
  - Title: "Choose Your Plan"
  - Style: Large Title (34pt Bold)
  - Padding: 24pt horizontal, 48pt top

- **Tier Cards:** (Vertical stack, 16pt spacing)

**Free Tier Card:**
- Background: White
- Border: 2pt solid Gray 200
- Corner radius: 16pt
- Padding: 20pt
- Shadow: None

**Content:**
- **Badge:** "FREE" (top left)
  - Background: Gray 100
  - Text: Gray 700, Footnote (13pt Semibold)
  - Padding: 6pt horizontal, 4pt vertical
  - Corner radius: 6pt

- **Title:** "Free"
  - Style: Title 2 (22pt Bold)
  - Color: Gray 900
  - Spacing: 8pt below badge

- **Feature List:**
  - `checkmark.circle` icon (Gray 500, 16pt) + Text (Body, Gray 700)
  - Items:
    - "5 total scans"
    - "Full clause analysis"
    - "Risk flagging"
  - Spacing: 12pt between items

**Pro Tier Card:**
- Background: Linear gradient (#2563EB → #1E40AF)
- Border: None
- Corner radius: 16pt
- Padding: 20pt
- Shadow: 0 4pt 12pt rgba(37, 99, 235, 0.3)

**Content:**
- **Badge:** "PRO" (top left)
  - Background: White/20% opacity
  - Text: White, Footnote (13pt Semibold)
  - Padding: 6pt horizontal, 4pt vertical
  - Corner radius: 6pt

- **Title:** "Pro — $9.99"
  - Style: Title 2 (22pt Bold)
  - Color: White
  - Spacing: 8pt below badge

- **Subtitle:** "One-time purchase"
  - Style: Callout (16pt Regular)
  - Color: White/80% opacity
  - Spacing: 4pt below title

- **Feature List:**
  - `checkmark.circle.fill` icon (White, 16pt) + Text (Body, White)
  - Items:
    - "Unlimited scans"
    - "Save unlimited leases"
    - "iCloud sync"
    - "Export PDF reports"
  - Spacing: 12pt between items

- **CTA Button:** (Bottom of screen)
  - Text: "Start with Free Tier"
  - Style: Large button
  - Background: White
  - Text color: Brand Primary (#2563EB)
  - Full width minus 48pt padding
  - Bottom spacing: 80pt from safe area (room for secondary button)

- **Secondary Button:** (Below primary)
  - Text: "Go Pro — $9.99"
  - Style: Large button
  - Background: Transparent
  - Border: 2pt solid Gray 300
  - Text color: Gray 700
  - Full width minus 48pt padding
  - Bottom spacing: 24pt from safe area

**Interaction:**
- "Start with Free Tier" → Advances to Screen 1.4
- "Go Pro — $9.99" → Presents Paywall modal → then advances to Screen 1.4

---

### 1.4 Screen: Camera Permission
**[See mockup: `04-onboarding-permission.png`]**

**Layout:**
- **Icon:** (Centered, top 30%)
  - SF Symbol: `camera.fill`
  - Size: 80pt
  - Color: Brand Primary (#2563EB)
  - Background: Circular fill (Gray 100), 140pt diameter

- **Headline:**
  - Text: "MoveProof Needs Camera Access"
  - Style: Title 1 (28pt Bold)
  - Color: Gray 900
  - Max width: 300pt (centered)
  - Spacing: 24pt below icon

- **Explanation:**
  - Text: "To scan your lease pages, we need permission to use your camera. Your photos are never uploaded — OCR happens on-device."
  - Style: Body (17pt Regular)
  - Color: Gray 600
  - Max width: 320pt (centered)
  - Text alignment: Center
  - Spacing: 32pt below headline

- **Privacy Note:** (Small, bottom of explanation)
  - Text: "🔒 100% private — all processing on your device"
  - Style: Callout (16pt Regular)
  - Color: Gray 500
  - Max width: 300pt (centered)
  - Spacing: 24pt below explanation

- **CTA Button:** (Bottom of screen)
  - Text: "Allow Camera Access"
  - Style: Large button
  - Background: Brand Primary (#2563EB)
  - Text color: White
  - Full width minus 48pt padding
  - Bottom spacing: 24pt from safe area

**Interaction:**
- "Allow Camera Access" → Triggers iOS camera permission alert
  - **If granted:** Dismiss onboarding → navigate to Home Screen
  - **If denied:** Show inline error below button:
    - Text: "Camera access is required to scan leases. Please enable in Settings."
    - Color: Red 600
    - Button text changes to "Open Settings"
    - Tapping opens Settings app (deep link)

**Accessibility:**
- Icon: Decorative (accessibility label = "")
- Explanation text: Read as single paragraph by VoiceOver
- Button: "Allow camera access button, opens permission prompt"

---

## 2. Home Screen

### 2.1 Screen: Home (Empty State)
**[See mockup: `05-home-empty.png`]**

**Layout:**
- **Navigation Bar:**
  - Title: "MoveProof"
  - Style: Large Title (34pt Bold, inline style)
  - Trailing button: `gear` icon (Settings)
  - Background: White

- **Empty State Illustration:** (Centered vertically)
  - Custom illustration: Folder with magnifying glass
  - Size: 160pt × 160pt
  - Color: Gray 300 (subtle, not distracting)
  - Spacing: 24pt below navigation bar

- **Headline:**
  - Text: "Scan Your First Lease"
  - Style: Title 2 (22pt Bold)
  - Color: Gray 900
  - Max width: 280pt (centered)
  - Spacing: 16pt below illustration

- **Subheadline:**
  - Text: "Get instant AI analysis of risky clauses"
  - Style: Body (17pt Regular)
  - Color: Gray 500
  - Max width: 260pt (centered)
  - Text alignment: Center
  - Spacing: 32pt below headline

- **Primary CTA:** (Floating button, bottom of screen)
  - Text: "Scan Lease" with `camera` icon (leading)
  - Style: Extra large button (height 64pt)
  - Background: Brand Primary (#2563EB)
  - Text color: White
  - Corner radius: 16pt
  - Full width minus 32pt padding
  - Bottom spacing: 32pt from safe area
  - Shadow: 0 8pt 16pt rgba(37, 99, 235, 0.2)

- **Secondary Button:** (Above primary, 12pt spacing)
  - Text: "Import from Photos" with `photo.on.rectangle` icon
  - Style: Large button (height 56pt)
  - Background: Gray 100
  - Text color: Gray 700
  - Corner radius: 12pt
  - Full width minus 32pt padding

**Interaction:**
- "Scan Lease" → Opens camera interface (Screen 3.1)
- "Import from Photos" → Opens photo picker (system sheet)
- Settings icon → Presents Settings modal sheet (Screen 7.1)

**Accessibility:**
- Empty state illustration: "No leases scanned yet"
- Buttons: Label includes icon description

---

### 2.2 Screen: Home (With Saved Leases)
**[See mockup: `06-home-with-leases.png`]**

**Layout:**
- **Navigation Bar:**
  - Title: "MoveProof"
  - Trailing button: `gear` icon (Settings)

- **Scan Summary Card:** (Top of content, below nav)
  - Background: Gradient card (#2563EB → #1E40AF)
  - Corner radius: 20pt
  - Padding: 20pt
  - Margin: 16pt horizontal, 16pt top

**Content:**
- **Icon:** `doc.text.viewfinder` (White, 32pt, leading)
- **Text Stack:**
  - Title: "Free Scans Remaining"
  - Style: Callout (16pt Regular)
  - Color: White/80% opacity
  - Value: "3 of 5"
  - Style: Title 1 (28pt Bold)
  - Color: White
- **CTA:** (Trailing)
  - Text: "Go Pro"
  - Style: Small button (height 36pt)
  - Background: White/20% opacity
  - Text color: White
  - Corner radius: 8pt
  - Padding: 12pt horizontal

- **Section Header:**
  - Text: "My Leases"
  - Style: Title 3 (20pt Semibold)
  - Color: Gray 900
  - Padding: 24pt horizontal, 20pt top

- **Lease List:** (Scrollable, vertical stack)
  - Each item: LeaseRowCard component (see Components section)
  - Spacing: 12pt between cards
  - Padding: 16pt horizontal

- **Floating Scan Button:** (Bottom right, FAB style)
  - Icon: `plus.circle.fill` (32pt)
  - Background: Brand Primary (#2563EB)
  - Size: 64pt diameter
  - Shadow: 0 4pt 12pt rgba(37, 99, 235, 0.3)
  - Position: Trailing 24pt, bottom 32pt from safe area

**Interaction:**
- "Go Pro" → Presents Paywall modal (Screen 6.1)
- Lease row tap → Navigates to Lease Detail (Screen 5.1)
- FAB button → Opens camera interface (Screen 3.1)
- Settings icon → Presents Settings modal sheet (Screen 7.1)

---

## 3. Camera & Scanning

### 3.1 Screen: Camera Scan Interface
**[See mockup: `07-camera-scan.png`]**

**Layout:**
- **Full-Screen Camera View:**
  - Native iOS camera with document scan mode
  - Edge detection overlay (green box around detected document)
  - Corners highlighted with rounded indicators

- **Top Bar:** (Overlay on camera, safe area aware)
  - Background: Black/40% opacity blur
  - Height: 60pt
  - **Close Button:** (Leading)
    - Icon: `xmark` (White, 20pt)
    - Size: 44pt tap target
    - Position: 16pt from leading edge
  - **Page Counter:** (Center)
    - Text: "Page 1 of 1" (updates as user scans)
    - Style: Callout (16pt Semibold)
    - Color: White
  - **Flash Toggle:** (Trailing)
    - Icon: `bolt.slash` / `bolt` (toggles)
    - Color: White, 20pt
    - Position: 16pt from trailing edge

- **Document Frame Guide:** (Center overlay)
  - Rounded rectangle outline (White/60% opacity)
  - Corner brackets (White, 4pt thick)
  - Size: Adaptive (fills safe zone, maintains document aspect ratio)
  - Pulsing animation when no document detected

- **Instruction Text:** (Below frame guide)
  - Text: "Position document within frame"
  - Style: Callout (16pt Semibold)
  - Color: White
  - Background: Black/50% opacity pill
  - Padding: 8pt vertical, 16pt horizontal
  - Corner radius: 20pt
  - **Dynamic states:**
    - "Position document within frame" (no detection)
    - "Hold steady..." (detecting edges)
    - "Tap to capture" (edges detected, green box appears)

- **Bottom Control Bar:** (Overlay)
  - Background: Black/60% opacity blur
  - Height: 140pt (safe area aware)
  - **Shutter Button:** (Center)
    - Large circular button (80pt diameter)
    - Background: White
    - Inner circle: Brand Primary (#2563EB, 64pt diameter)
    - Icon: `camera.fill` (White, 28pt) when manual mode
    - **Auto-capture mode:** Fills progressively (circular progress) when edges held steady
  - **Library Button:** (Leading, 60pt from shutter)
    - Thumbnail of last photo (48pt square, rounded 8pt)
    - Border: 2pt White
    - Tap → Opens photo picker
  - **Mode Toggle:** (Trailing, 60pt from shutter)
    - Icon: `wand.and.stars` (Auto mode) / `hand.raised` (Manual)
    - Size: 44pt tap target
    - Color: White
    - Text below: "Auto" / "Manual" (Footnote, White/80%)

**Interaction:**
- **Auto mode (default):**
  - Detects document edges automatically
  - Holds for 1.5 seconds → captures automatically
  - Haptic feedback on capture
- **Manual mode:**
  - User taps shutter button to capture
  - No auto-capture timer
- **Post-capture:**
  - Brief flash animation
  - Shows captured image preview (Screen 3.2)

**States:**
- **Scanning:** Green edge overlay, instruction "Tap to capture"
- **Processing:** Shutter button disabled, spinner overlays button
- **Error:** Red edge overlay, instruction "Poor lighting — try moving closer to light"

**Accessibility:**
- Camera view: "Document scanner camera view"
- Shutter button: "Capture document photo"
- Close button: "Close scanner, returns to previous screen"
- VoiceOver provides audio cues for edge detection state

---

### 3.2 Screen: Scan Preview & Confirmation
**[See mockup: `08-scan-preview.png`]**

**Layout:**
- **Full-Screen Image Preview:**
  - Captured photo fills screen (maintains aspect ratio)
  - Background: Black
  - Pinch-to-zoom enabled
  - Pan gesture enabled when zoomed

- **Top Bar:** (Overlay, safe area aware)
  - Background: Black/60% opacity blur
  - **Close Button:** (Leading)
    - Icon: `xmark` (White, 20pt)
    - Label: "Cancel"
  - **Page Number:** (Center)
    - Text: "Page 1"
    - Style: Callout (16pt Semibold)
    - Color: White

- **Bottom Action Bar:** (Overlay)
  - Background: Black/80% opacity blur
  - Height: 120pt (safe area aware)
  - Padding: 20pt horizontal

**Buttons:** (Horizontal stack, equal widths)
- **Retake Button:** (Leading)
  - Icon: `arrow.counterclockwise` (above text)
  - Text: "Retake"
  - Style: Callout (16pt Regular)
  - Color: White
  - Size: 50% width minus 8pt spacing

- **Use Photo Button:** (Trailing)
  - Icon: `checkmark` (above text)
  - Text: "Use Photo"
  - Style: Callout (16pt Semibold)
  - Color: White
  - Background: Brand Primary (#2563EB)
  - Corner radius: 12pt
  - Size: 50% width minus 8pt spacing

**Interaction:**
- "Retake" → Returns to camera (Screen 3.1)
- "Use Photo" → Starts OCR processing → navigates to Analysis Loading (Screen 3.3)
- "Cancel" → Dismisses to Home Screen (discards photo)

**Accessibility:**
- Image preview: "Captured lease page, page 1"
- Buttons: Labels include action description

---

### 3.3 Screen: Analysis Loading
**[See mockup: `09-analysis-loading.png`]**

**Layout:**
- **Background:** White
- **Progress Indicator:** (Centered vertically)
  - Large circular progress spinner (iOS native, 60pt)
  - Color: Brand Primary (#2563EB)

- **Status Text:** (Below spinner, 24pt spacing)
  - **Primary:** "Analyzing your lease..."
    - Style: Title 2 (22pt Bold)
    - Color: Gray 900
    - Centered
  - **Secondary:** "This usually takes 3–5 seconds"
    - Style: Body (17pt Regular)
    - Color: Gray 500
    - Centered
    - Spacing: 8pt below primary

- **Progress Steps:** (Below text, 32pt spacing)
  - Vertical stack of step indicators
  - Each step: Checkmark (complete) or spinner (in progress) + label

**Steps:**
1. ✅ "Extracting text from image" (completes first)
2. 🔄 "Analyzing clauses..." (in progress)
3. ⚪ "Generating risk assessment" (pending)

**Step Style:**
- Complete: `checkmark.circle.fill` (Green, 20pt) + Text (Gray 700)
- In Progress: Spinner (Blue, 16pt) + Text (Gray 900, Semibold)
- Pending: `circle` (Gray 300, 20pt) + Text (Gray 400)
- Spacing: 16pt between steps

**Interaction:**
- No user interaction (non-dismissible)
- Auto-navigates to Clause Analysis Results (Screen 4.1) on completion
- **Error handling:** If analysis fails (network timeout, API error):
  - Alert appears: "Analysis Failed"
  - Message: "We couldn't analyze this page. Check your connection and try again."
  - Actions: "Try Again" / "Cancel"

**Accessibility:**
- Spinner: "Analyzing lease page"
- Status text: Read sequentially by VoiceOver
- Progress steps: Announce state changes ("Extracting text complete")

---

## 4. Clause Analysis Results

### 4.1 Screen: Clause Analysis Results
**[See mockup: `10-clause-results.png`]**

**Layout:**
- **Navigation Bar:**
  - Title: "Scan Results"
  - Leading button: `chevron.left` "Back"
  - Trailing button: `ellipsis.circle` (More menu)

- **Risk Summary Card:** (Top of scroll view)
  - Background: White
  - Border: 2pt solid Gray 200
  - Corner radius: 16pt
  - Padding: 20pt
  - Margin: 16pt horizontal, 16pt top
  - Shadow: 0 2pt 8pt rgba(0, 0, 0, 0.04)

**Content:**
- **Headline:** "Risk Assessment"
  - Style: Title 3 (20pt Semibold)
  - Color: Gray 900
- **Risk Counts:** (Horizontal stack, 12pt spacing below headline)
  - **High Risk Badge:**
    - Background: Red 50 (#FEF2F2)
    - Text: "3 High" (Callout Semibold)
    - Color: Red 700
    - Icon: `exclamationmark.triangle.fill` (Red 600, 16pt)
    - Padding: 8pt vertical, 12pt horizontal
    - Corner radius: 8pt
  - **Medium Risk Badge:** (Same style, Amber colors)
    - Text: "5 Medium"
  - **Low Risk Badge:** (Same style, Green colors)
    - Text: "2 Low"

- **Overall Assessment:** (Below badges, 16pt spacing)
  - Text: "⚠️ This lease has several clauses worth negotiating before signing."
  - Style: Body (17pt Regular)
  - Color: Gray 700
  - Background: Amber 50 (#FFFBEB)
  - Padding: 12pt
  - Corner radius: 8pt

- **Section Tabs:** (Below summary card, 20pt spacing)
  - Segmented control (iOS native style)
  - Options: "All" / "High Risk" / "Medium" / "Low"
  - Selected: Brand Primary background, White text
  - Unselected: Gray 100 background, Gray 700 text

- **Clause List:** (Scrollable)
  - Sorted by risk level (High → Medium → Low)
  - Each item: ClauseCard component (see Components section)
  - Spacing: 12pt between cards
  - Padding: 16pt horizontal

- **Bottom Action Bar:** (Fixed, above safe area)
  - Background: White
  - Border top: 1pt solid Gray 200
  - Height: 80pt
  - Padding: 16pt horizontal

**Buttons:** (Horizontal stack, equal widths)
- **Save Lease:**
  - Icon: `folder.badge.plus` (leading)
  - Text: "Save"
  - Style: Large button (height 56pt)
  - Background: Gray 100
  - Text color: Gray 700
  - Corner radius: 12pt
  - Width: 48% (minus spacing)

- **Share Report:** (Pro feature, shows lock icon if free tier)
  - Icon: `square.and.arrow.up` or `lock` (leading)
  - Text: "Share Report"
  - Style: Large button (height 56pt)
  - Background: Brand Primary (#2563EB)
  - Text color: White
  - Corner radius: 12pt
  - Width: 48% (minus spacing)

**Interaction:**
- Clause card tap → Opens Clause Detail modal (Screen 4.2)
- "Save" → Prompts for lease name (alert with text field) → saves to My Leases
- "Share Report" (Free tier) → Presents paywall (Screen 6.1)
- "Share Report" (Pro tier) → Generates PDF → opens share sheet
- More menu (ellipsis) → Action sheet:
  - "Scan Another Page"
  - "Delete This Scan"
  - "Cancel"

**States:**
- **Empty (no clauses flagged):**
  - Summary card shows: "✅ No significant issues found"
  - Background: Green 50
  - Text: "This page doesn't contain any clauses that require attention."

**Accessibility:**
- Risk badges: "3 high risk clauses, 5 medium risk clauses, 2 low risk clauses"
- Clause cards: Grouped by risk level for VoiceOver navigation
- Action buttons: Label includes state (locked/unlocked for Share)

---

### 4.2 Screen: Clause Detail (Modal)
**[See mockup: `11-clause-detail.png`]**

**Presentation:** Modal sheet (medium detent initially, expands to full height)

**Layout:**
- **Sheet Header:**
  - Drag handle (iOS native, Gray 300)
  - **Risk Badge:** (Leading, below handle, 16pt spacing)
    - Text: "High Risk"
    - Style: Callout (16pt Semibold)
    - Background: Red 50
    - Text color: Red 700
    - Icon: `exclamationmark.triangle.fill` (Red 600, 16pt)
    - Padding: 6pt vertical, 12pt horizontal
    - Corner radius: 6pt
  - **Close Button:** (Trailing, top)
    - Icon: `xmark.circle.fill` (Gray 400, 28pt)
    - Position: 16pt from trailing, 12pt from top

- **Clause Title:** (Below badge, 12pt spacing)
  - Text: "Automatic Lease Renewal"
  - Style: Title 2 (22pt Bold)
  - Color: Gray 900
  - Padding: 20pt horizontal

- **Content Sections:** (Scrollable, vertical stack)

**Section 1: Original Text**
- **Header:** "Original Clause"
  - Style: Headline (17pt Semibold)
  - Color: Gray 900
  - Padding: 20pt horizontal
  - Spacing: 12pt below header

- **Text Block:**
  - Background: Gray 50
  - Border: 1pt solid Gray 200
  - Corner radius: 12pt
  - Padding: 16pt
  - Margin: 16pt horizontal
  - **Content:**
    - Text: Full clause text from lease (e.g., "This lease shall automatically renew for successive one-year terms unless either party provides written notice of termination at least sixty (60) days prior to the expiration of the current term.")
    - Style: Body (17pt Regular)
    - Color: Gray 800
    - Font: Monospaced (SF Mono) for authenticity

**Section 2: Plain-English Summary**
- **Header:** "What This Means"
  - Style: Headline (17pt Semibold)
  - Color: Gray 900
  - Padding: 20pt horizontal, 24pt top
  - Spacing: 12pt below header

- **Text Block:**
  - Text: "Your lease will automatically renew for another full year unless you notify your landlord in writing 60 days before it ends. If you forget, you're locked in for another year even if you want to move."
  - Style: Body (17pt Regular)
  - Color: Gray 700
  - Line height: 1.4
  - Padding: 0 20pt

**Section 3: Why This Is Risky**
- **Header:** "Why This Is Risky"
  - Style: Headline (17pt Semibold)
  - Color: Red 700
  - Padding: 20pt horizontal, 24pt top
  - Spacing: 12pt below header

- **Callout Box:**
  - Background: Red 50
  - Border: 2pt solid Red 200
  - Corner radius: 12pt
  - Padding: 16pt
  - Margin: 0 20pt
  - Icon: `exclamationmark.triangle.fill` (Red 600, 20pt, leading)
  - **Text:**
    - "Auto-renewal clauses trap tenants who forget to give notice. You could face penalties or be forced to pay rent for an apartment you've already moved out of."
    - Style: Body (17pt Regular)
    - Color: Red 900

**Section 4: Negotiation Guidance**
- **Header:** "What to Negotiate"
  - Style: Headline (17pt Semibold)
  - Color: Brand Primary (#2563EB)
  - Padding: 20pt horizontal, 24pt top
  - Spacing: 12pt below header

- **Guidance Card:**
  - Background: Blue 50
  - Border: 2pt solid Blue 200
  - Corner radius: 12pt
  - Padding: 16pt
  - Margin: 0 20pt
  - **Numbered steps:**
    1. "Ask your landlord to switch to month-to-month after the first year."
    2. "If they refuse, request a 30-day notice period instead of 60 days."
    3. "At minimum, ask for an email/text reminder 90 days before renewal."
  - Style: Body (17pt Regular)
  - Color: Blue 900
  - Spacing: 12pt between items

- **Copy Template Button:** (Below guidance card, 16pt spacing)
  - Text: "Copy Email Template" with `doc.on.clipboard` icon
  - Style: Secondary button (height 48pt)
  - Background: White
  - Border: 2pt solid Blue 300
  - Text color: Brand Primary
  - Corner radius: 12pt
  - Width: Fill minus 40pt padding

**Bottom Safe Area:** (24pt spacing)

**Interaction:**
- Drag down → Dismisses sheet
- "Copy Email Template" → Copies pre-written email to clipboard → haptic feedback + toast "Copied to clipboard"
- Close button → Dismisses sheet

**Accessibility:**
- Risk badge: "High risk clause, Automatic Lease Renewal"
- Sections: Grouped with headers for VoiceOver navigation
- Copy button: "Copy negotiation email template to clipboard"

---

## 5. Scan History & Organization

### 5.1 Screen: My Leases (Empty State)
**[See mockup: `12-my-leases-empty.png`]**

**Layout:**
- **Navigation Bar:**
  - Title: "My Leases"
  - Leading button: `chevron.left` "Back"

- **Empty State:** (Centered vertically)
  - Icon: `folder` (Gray 300, 100pt)
  - Headline: "No Saved Leases"
    - Style: Title 2 (22pt Bold)
    - Color: Gray 900
    - Spacing: 16pt below icon
  - Subheadline: "Scan a lease and tap Save to keep it here"
    - Style: Body (17pt Regular)
    - Color: Gray 500
    - Text alignment: Center
    - Max width: 260pt

**Interaction:**
- Back button → Returns to Home Screen

---

### 5.2 Screen: My Leases (With Saved Leases)
**[See mockup: `13-my-leases-list.png`]**

**Layout:**
- **Navigation Bar:**
  - Title: "My Leases"
  - Leading button: `chevron.left` "Back"
  - Trailing button: `ellipsis.circle` (More menu)

- **List:** (Scrollable, vertical stack)
  - Each item: LeaseRowCard component (see Components section)
  - Sorted by date (most recent first)
  - Spacing: 12pt between cards
  - Padding: 16pt horizontal
  - Supports swipe-to-delete (trailing action)

**Swipe Actions:**
- **Trailing (left swipe):**
  - Red background: "Delete"
  - Icon: `trash` (White, 20pt)
  - Confirmation alert: "Delete this lease? This cannot be undone."

**More Menu (ellipsis):**
- Action sheet:
  - "Sort by Date" (default, checkmark)
  - "Sort by Address"
  - "Cancel"

**Interaction:**
- Lease row tap → Navigates to Lease Detail (Screen 5.3)
- Swipe left → Reveals delete action
- More menu → Sort options

**Accessibility:**
- List: "Saved leases list, X items"
- Each row: "Lease for [address], scanned on [date], X high risk clauses"
- Delete action: "Delete lease, requires confirmation"

---

### 5.3 Screen: Lease Detail
**[See mockup: `14-lease-detail.png`]**

**Layout:**
- **Navigation Bar:**
  - Title: "123 Main St Apt 4B"
  - Leading button: `chevron.left` "Back"
  - Trailing button: `square.and.arrow.up` (Share)

- **Lease Info Card:** (Top of scroll view)
  - Background: White
  - Border: 2pt solid Gray 200
  - Corner radius: 16pt
  - Padding: 20pt
  - Margin: 16pt horizontal, 16pt top

**Content:**
- **Address:** "123 Main St Apt 4B"
  - Style: Title 2 (22pt Bold)
  - Color: Gray 900
- **Metadata:** (Below address, 8pt spacing)
  - Icon: `calendar` (Gray 500, 16pt) + Text: "Scanned Feb 28, 2026"
  - Icon: `doc.text` (Gray 500, 16pt) + Text: "5 pages scanned"
  - Style: Callout (16pt Regular)
  - Color: Gray 600
  - Spacing: 8pt between items

- **Risk Summary:** (Below metadata, 16pt spacing)
  - Horizontal stack of risk badges (same style as Screen 4.1)
  - Text: "3 High • 5 Medium • 2 Low"

- **Section Header:** (Below card, 24pt spacing)
  - Text: "Flagged Clauses"
  - Style: Title 3 (20pt Semibold)
  - Color: Gray 900
  - Padding: 20pt horizontal

- **Clause List:** (Scrollable)
  - Each item: ClauseCard component (see Components section)
  - Sorted by risk level (High → Medium → Low)
  - Spacing: 12pt between cards
  - Padding: 16pt horizontal

- **Bottom Action Bar:** (Fixed, above safe area)
  - Background: White
  - Border top: 1pt solid Gray 200
  - Height: 80pt
  - Padding: 16pt horizontal

**Buttons:**
- **Share Report:** (Full width button)
  - Icon: `square.and.arrow.up` (leading)
  - Text: "Share Report"
  - Style: Large button (height 56pt)
  - Background: Brand Primary (#2563EB)
  - Text color: White
  - Corner radius: 12pt

**Interaction:**
- Clause card tap → Opens Clause Detail modal (Screen 4.2)
- "Share Report" (Free tier) → Presents paywall (Screen 6.1)
- "Share Report" (Pro tier) → Generates PDF → opens share sheet
- Share icon (nav bar) → Same as Share Report button
- Back button → Returns to My Leases list

**Accessibility:**
- Lease info card: "Lease details for 123 Main St Apartment 4B"
- Risk summary: "3 high risk, 5 medium risk, 2 low risk clauses found"
- Clause list: Grouped by risk level for VoiceOver navigation

---

## 6. Paywall & Subscriptions

### 6.1 Screen: Paywall (3-Tier Pricing)
**[See mockup: `15-paywall.png`]**

**Presentation:** Modal sheet (full screen, non-dismissible blocking mode when triggered by scan limit)

**Layout:**
- **Header:**
  - **Close Button:** (Top leading, only shown if non-blocking context)
    - Icon: `xmark` (Gray 500, 20pt)
    - Position: 16pt from leading, 16pt from top
  - **Title:** "Unlock Unlimited Scans"
    - Style: Large Title (34pt Bold)
    - Color: Gray 900
    - Padding: 24pt horizontal, 48pt top
  - **Subtitle:** "Choose the plan that works for you"
    - Style: Body (17pt Regular)
    - Color: Gray 600
    - Padding: 24pt horizontal
    - Spacing: 8pt below title

- **Pricing Cards:** (Vertical stack, scrollable)
  - Padding: 16pt horizontal
  - Spacing: 16pt between cards

**Card 1: Annual Plan (Hero)**
- **Badge:** "BEST VALUE" (top right, outside card)
  - Background: Amber 500 (#F59E0B)
  - Text: White, Footnote (13pt Bold)
  - Padding: 6pt horizontal, 4pt vertical
  - Corner radius: 6pt, top corners only
  - Position: Absolute, trailing -8pt, top -12pt

- **Card:**
  - Background: Linear gradient (#2563EB → #1E40AF)
  - Border: 3pt solid Amber 400 (highlighted)
  - Corner radius: 20pt
  - Padding: 24pt
  - Shadow: 0 8pt 24pt rgba(37, 99, 235, 0.25)

**Content:**
- **Plan Name:** "Annual"
  - Style: Title 2 (22pt Bold)
  - Color: White
- **Price:** "$19.99/year"
  - Style: Title 1 (34pt Bold)
  - Color: White
  - Spacing: 4pt below plan name
- **Equivalent:** "$1.67/month"
  - Style: Callout (16pt Regular)
  - Color: White/80% opacity
  - Spacing: 4pt below price
- **Popular Badge:** (Below price, 12pt spacing)
  - Icon: `star.fill` (Amber 300, 16pt) + Text: "Most popular"
  - Style: Callout (16pt Semibold)
  - Color: Amber 200
- **CTA Button:** (Bottom of card, 16pt from content)
  - Text: "Start Annual Plan"
  - Style: Large button (height 56pt)
  - Background: White
  - Text color: Brand Primary (#2563EB)
  - Corner radius: 12pt
  - Full width within card

**Card 2: Monthly Plan**
- Background: White
- Border: 2pt solid Gray 200
- Corner radius: 20pt
- Padding: 24pt
- Shadow: 0 2pt 8pt rgba(0, 0, 0, 0.04)

**Content:**
- **Plan Name:** "Monthly"
  - Style: Title 2 (22pt Bold)
  - Color: Gray 900
- **Price:** "$3.99/month"
  - Style: Title 1 (34pt Bold)
  - Color: Gray 900
  - Spacing: 4pt below plan name
- **Description:** "Billed monthly, cancel anytime"
  - Style: Callout (16pt Regular)
  - Color: Gray 500
  - Spacing: 4pt below price
- **CTA Button:**
  - Text: "Start Monthly Plan"
  - Style: Large button (height 56pt)
  - Background: Gray 100
  - Text color: Gray 700
  - Corner radius: 12pt

**Card 3: Lifetime**
- Background: White
- Border: 2pt solid Gray 200
- Corner radius: 20pt
- Padding: 24pt

**Content:**
- **Plan Name:** "Lifetime"
  - Style: Title 2 (22pt Bold)
  - Color: Gray 900
- **Price:** "$29.99"
  - Style: Title 1 (34pt Bold)
  - Color: Gray 900
  - Spacing: 4pt below plan name
- **Description:** "One-time purchase, yours forever"
  - Style: Callout (16pt Regular)
  - Color: Gray 500
  - Spacing: 4pt below price
- **Label:** (Below description, 8pt spacing)
  - Icon: `checkmark.seal.fill` (Green 600, 16pt) + Text: "Best for frequent movers"
  - Style: Callout (16pt Regular)
  - Color: Gray 600
- **CTA Button:**
  - Text: "Buy Lifetime Access"
  - Style: Large button (height 56pt)
  - Background: Gray 100
  - Text color: Gray 700
  - Corner radius: 12pt

- **Feature List:** (Below cards, 32pt spacing)
  - Title: "All plans include:"
    - Style: Headline (17pt Semibold)
    - Color: Gray 900
    - Padding: 24pt horizontal
  - **Items:** (Vertical stack, 12pt spacing)
    - Icon: `checkmark.circle.fill` (Brand Primary, 20pt) + Text
    - Style: Body (17pt Regular)
    - Color: Gray 700
    - Padding: 0 24pt
  - **List:**
    - "Unlimited lease scans"
    - "Save unlimited leases"
    - "iCloud sync across devices"
    - "Export full reports as PDF"
    - "Early access to new features"

- **Footer:** (Bottom of scroll view, 32pt spacing)
  - **Restore Button:**
    - Text: "Restore Purchases"
    - Style: Callout (16pt Regular)
    - Color: Brand Primary (#2563EB)
    - Centered
    - Tap target: 44pt height
  - **Legal Links:** (Below restore, 16pt spacing)
    - Text: "Terms of Service • Privacy Policy"
    - Style: Footnote (13pt Regular)
    - Color: Gray 500
    - Centered
    - Tappable (opens web view)

**Interaction:**
- "Start Annual Plan" → Initiates StoreKit 2 purchase flow
- "Start Monthly Plan" → Initiates StoreKit 2 purchase flow
- "Buy Lifetime Access" → Initiates StoreKit 2 purchase flow
- "Restore Purchases" → Calls StoreKit 2 restore → updates entitlement state
- Post-purchase: Dismiss paywall → return to previous screen → toast "🎉 Pro unlocked!"
- Close button (non-blocking only) → Dismisses paywall

**States:**
- **Loading (during purchase):** Button shows spinner, text "Processing..."
- **Error:** Alert: "Purchase Failed" / "Unable to complete purchase. Please try again."
- **Success:** Auto-dismiss + haptic feedback + toast notification

**Accessibility:**
- Pricing cards: "Annual plan, $19.99 per year, best value, most popular"
- Feature list: "All plans include the following features:" (group header)
- Restore button: "Restore previous purchases"

---

## 7. Settings & Legal

### 7.1 Screen: Settings
**[See mockup: `16-settings.png`]**

**Presentation:** Modal sheet (full screen)

**Layout:**
- **Navigation Bar:**
  - Title: "Settings"
  - Leading button: `xmark` "Close"

- **Account Section:** (Top of scroll view)
  - Header: "Account"
  - Style: Footnote (13pt Semibold)
  - Color: Gray 500
  - Padding: 24pt horizontal, 24pt top

**Pro Status Card:** (Conditional, only if Pro tier active)
- Background: Linear gradient (#2563EB → #1E40AF)
- Corner radius: 16pt
- Padding: 20pt
- Margin: 16pt horizontal, 12pt top
- **Content:**
  - Icon: `star.circle.fill` (White, 32pt, leading)
  - Text Stack:
    - "MoveProof Pro"
    - Style: Title 3 (20pt Semibold), Color: White
    - "Active" (below)
    - Style: Callout (16pt Regular), Color: White/80%
  - Badge: "PRO" (trailing)
    - Background: White/20% opacity
    - Text: White, Footnote (13pt Bold)
    - Padding: 6pt horizontal, 4pt vertical
    - Corner radius: 6pt

**Free Status Row:** (Conditional, only if free tier)
- Background: White
- Border bottom: 1pt solid Gray 200
- Padding: 16pt horizontal
- **Content:**
  - Icon: `person.circle` (Gray 500, 28pt, leading)
  - Text: "Free Plan" (Body, Gray 900)
  - Button: "Upgrade" (trailing)
    - Style: Small button (height 32pt)
    - Background: Brand Primary
    - Text: White, Callout (16pt Semibold)
    - Corner radius: 8pt
    - Padding: 8pt horizontal

- **Settings List:** (Grouped sections)

**Section: Subscription (Pro users only)**
- Header: "Subscription"
- Rows:
  - "Manage Subscription" → Opens App Store subscription management (deep link)
  - "Restore Purchases" → Calls StoreKit 2 restore

**Section: Storage**
- Header: "Storage"
- Rows:
  - "iCloud Sync" → Toggle (Pro only, disabled if free tier)
    - Subtitle: "Sync leases across devices"
  - "Clear Cache" → Action row
    - Subtitle: "Frees up 12 MB" (dynamic)

**Section: About**
- Header: "About"
- Rows:
  - "Privacy Policy" → Opens web view
  - "Terms of Service" → Opens web view
  - "Contact Support" → Opens mailto: link or support form
  - "Rate MoveProof" → Opens App Store write review (deep link)
  - "Version" → Static row (non-tappable)
    - Value: "1.0.0 (Build 1)" (trailing, Gray 500)

**Section: Advanced (DEBUG only)**
- Header: "Developer"
- Rows:
  - "🔓 Unlock Pro (Debug)" → Sets isPro = true (memory only)
  - "Reset Onboarding" → Clears hasSeenOnboarding flag
  - "Clear All Data" → Deletes all leases (confirmation required)

**Row Style (Standard iOS Settings):**
- Background: White
- Border bottom: 1pt solid Gray 200
- Padding: 16pt horizontal
- Height: 44pt minimum
- Icon (leading, optional): 28pt, colored
- Text: Body (17pt Regular), Gray 900
- Subtitle (optional): Callout (16pt Regular), Gray 500, below text
- Accessory (trailing): Chevron / Toggle / Value text

**Interaction:**
- "Upgrade" → Presents Paywall (Screen 6.1)
- "Manage Subscription" → Opens Settings app (subscription management)
- "Restore Purchases" → StoreKit 2 restore flow
- "iCloud Sync" toggle → Enables/disables CloudKit sync (Pro only)
- "Clear Cache" → Confirmation alert → deletes temporary files
- "Privacy Policy" / "Terms" → Opens web view with URL
- "Contact Support" → Opens mail compose sheet (mailto:support@moveproof.com)
- "Rate MoveProof" → Opens App Store rating prompt (SKStoreReviewController)
- Close button → Dismisses settings modal

**Accessibility:**
- Pro status card: "MoveProof Pro, active subscription"
- Toggle rows: "iCloud sync, toggle button, currently enabled"
- Action rows: "Clear cache, frees up 12 megabytes"

---

## Components Library

### ClauseCard
**Used in:** Screens 4.1, 5.3

**Layout:**
- Background: White
- Border: 2pt solid (color varies by risk level)
  - High: Red 200 (#FECACA)
  - Medium: Amber 200 (#FDE68A)
  - Low: Green 200 (#BBF7D0)
- Corner radius: 16pt
- Padding: 16pt
- Shadow: 0 2pt 8pt rgba(0, 0, 0, 0.04)
- Tap target: Full card area

**Content:**
- **Risk Badge:** (Top leading)
  - Background: Risk color/10% opacity
  - Text: Risk level (e.g., "High Risk")
  - Style: Footnote (13pt Semibold)
  - Color: Risk color (darker shade)
  - Icon: Risk icon (16pt, leading)
    - High: `exclamationmark.triangle.fill`
    - Medium: `exclamationmark.circle.fill`
    - Low: `checkmark.circle.fill`
  - Padding: 4pt vertical, 8pt horizontal
  - Corner radius: 6pt

- **Clause Title:** (Below badge, 8pt spacing)
  - Text: Clause name (e.g., "Automatic Lease Renewal")
  - Style: Headline (17pt Semibold)
  - Color: Gray 900
  - Max lines: 2 (truncates with ellipsis)

- **Summary Text:** (Below title, 8pt spacing)
  - Text: Plain-English summary (1–2 sentences)
  - Style: Body (17pt Regular)
  - Color: Gray 600
  - Max lines: 3 (truncates with ellipsis)

- **Chevron:** (Trailing, vertically centered)
  - Icon: `chevron.right`
  - Color: Gray 400
  - Size: 16pt

**Interaction:**
- Tap → Opens Clause Detail modal (Screen 4.2)
- Hover (Mac Catalyst) → Border color darkens slightly

**Accessibility:**
- Label: "[Risk level] clause, [title], [summary]"
- Hint: "Double tap to view details"

---

### LeaseRowCard
**Used in:** Screens 2.2, 5.2

**Layout:**
- Background: White
- Border: 1pt solid Gray 200
- Corner radius: 12pt
- Padding: 16pt
- Shadow: 0 1pt 4pt rgba(0, 0, 0, 0.04)
- Tap target: Full card area

**Content:**
- **Icon:** (Leading, top aligned)
  - SF Symbol: `doc.text.fill`
  - Color: Brand Primary (#2563EB)
  - Size: 32pt
  - Background: Circular fill (Blue 50), 48pt diameter

- **Text Stack:** (Beside icon, 12pt spacing)
  - **Address:**
    - Text: Lease name (e.g., "123 Main St Apt 4B")
    - Style: Headline (17pt Semibold)
    - Color: Gray 900
    - Max lines: 2 (truncates with ellipsis)
  - **Metadata:** (Below address, 4pt spacing)
    - Text: "Scanned Feb 28 • 5 pages"
    - Style: Callout (16pt Regular)
    - Color: Gray 500
  - **Risk Summary:** (Below metadata, 8pt spacing)
    - Horizontal stack of compact risk badges
    - Text: "3 High • 5 Medium" (only shows non-zero counts)
    - Style: Footnote (13pt Semibold)
    - Colors: Risk color matching
    - Spacing: 4pt between badges

- **Chevron:** (Trailing, vertically centered)
  - Icon: `chevron.right`
  - Color: Gray 400
  - Size: 16pt

**Interaction:**
- Tap → Navigates to Lease Detail (Screen 5.3)
- Swipe left → Reveals delete action

**Accessibility:**
- Label: "Lease for [address], scanned on [date], [risk summary]"
- Hint: "Double tap to view details, swipe left to delete"

---

### RiskBadge (Reusable Component)
**Used in:** Multiple screens (4.1, 4.2, 5.3)

**Variants:**
1. **Large (Screen 4.1 summary)**
2. **Medium (Clause cards)**
3. **Small (Lease rows, inline text)**

**Large Badge:**
- Height: 40pt
- Padding: 10pt vertical, 16pt horizontal
- Icon: 20pt
- Text: Callout (16pt Semibold)
- Corner radius: 10pt

**Medium Badge:**
- Height: 28pt
- Padding: 6pt vertical, 12pt horizontal
- Icon: 16pt
- Text: Footnote (13pt Semibold)
- Corner radius: 8pt

**Small Badge:**
- Height: 20pt
- Padding: 4pt vertical, 8pt horizontal
- Icon: 12pt
- Text: Footnote (12pt Semibold)
- Corner radius: 6pt

**Color Variants:**
- **High Risk:**
  - Background: Red 50 (#FEF2F2)
  - Text: Red 700 (#B91C1C)
  - Icon: Red 600, `exclamationmark.triangle.fill`
- **Medium Risk:**
  - Background: Amber 50 (#FFFBEB)
  - Text: Amber 700 (#B45309)
  - Icon: Amber 600, `exclamationmark.circle.fill`
- **Low Risk:**
  - Background: Green 50 (#F0FDF4)
  - Text: Green 700 (#15803D)
  - Icon: Green 600, `checkmark.circle.fill`

---

## Responsive Design & Adaptivity

### Device Support
- **iPhone:** 13 / 14 / 15 / 16 series (all sizes)
- **Orientation:** Portrait primary (landscape supported, adapts layouts)
- **iPad:** Not optimized for MVP (iPhone layout scales up, Phase 2)

### Dynamic Type
- All text elements scale with user font size preferences
- Layouts reflow vertically when text exceeds available width
- Minimum tap targets: 44pt × 44pt (iOS HIG standard)

### Safe Areas
- All content respects safe area insets (notch, home indicator)
- Navigation bars: Automatic safe area handling (SwiftUI native)
- Fixed bottom bars: 16–32pt padding from safe area bottom

### Dark Mode (Phase 2)
- Not included in MVP (system light mode only)
- Design system prepared for dark mode colors:
  - Background: Gray 900 (#111827)
  - Surface: Gray 800 (#1F2937)
  - Text primary: Gray 50 (#F9FAFB)
  - Text secondary: Gray 400 (#9CA3AF)

---

## Animation & Transitions

### Navigation Transitions
- **Push/Pop:** iOS native slide transition (300ms ease-in-out)
- **Modal present:** Sheet animation (bottom-to-top, 400ms spring)
- **Dismiss:** Reverse of present animation

### Micro-Interactions
- **Button tap:** Scale down to 0.96 (100ms ease-out), haptic feedback (light impact)
- **Toggle:** Smooth transition (200ms ease-in-out), haptic feedback (selection)
- **Scan capture:** Flash overlay (white, opacity 0 → 1 → 0, 150ms), haptic (medium impact)
- **Risk badge appearance:** Scale from 0.8 to 1.0 (300ms spring, damping 0.6)

### Loading States
- **Circular progress:** iOS native spinner (blue tint)
- **Skeleton screens:** Animated gradient shimmer (Gray 200 → Gray 100, 1.5s loop)
- **Pull-to-refresh:** iOS native refresh control

### Empty State Illustrations
- **Fade-in animation:** Opacity 0 → 1 (400ms ease-out) on screen appear
- **Icon scale:** Scale 0.9 → 1.0 (500ms spring, damping 0.7)

---

## Accessibility Features

### VoiceOver Support
- All interactive elements have accessibility labels
- Non-decorative images have descriptive labels
- Grouping: Related content grouped for logical navigation
- Hints: Provide context for complex interactions (e.g., "Double tap to view details")

### Dynamic Type
- All text respects user font size preferences (Accessibility > Display & Text Size)
- Layouts adapt to larger text sizes (vertical stacking when needed)

### Color Contrast
- All text meets WCAG AA standards (4.5:1 for body, 3:1 for large text)
- Risk indicators include icons (not color-only)
- Interactive elements distinguishable without color

### Reduce Motion
- Respects system "Reduce Motion" setting
- Disables decorative animations (fade-in, scale effects)
- Crossfade transitions replace slide animations

### Additional Features
- **Button shapes:** Visible button backgrounds (no borderless buttons for critical actions)
- **Voice Control:** All interactive elements have spoken names
- **Switch Control:** Proper focus order for assistive input devices

---

## Error States & Edge Cases

### Camera Permission Denied
- **Screen:** Onboarding Screen 1.4 (or camera launch from home)
- **UI:** Alert with "Open Settings" button
- **Copy:** "Camera access is required to scan leases. Please enable in Settings > MoveProof > Camera."

### Network Failure (Analysis API)
- **Screen:** Analysis Loading (Screen 3.3)
- **UI:** Error alert with "Try Again" / "Cancel" actions
- **Copy:** "We couldn't analyze this page. Check your connection and try again."

### OCR Failure (Poor Quality Image)
- **Screen:** Analysis Loading (Screen 3.3)
- **UI:** Alert with "Retake Photo" action
- **Copy:** "We couldn't extract text from this image. Try retaking the photo with better lighting."

### Free Tier Limit Reached
- **Trigger:** After 5th scan
- **UI:** Blocking paywall modal (Screen 6.1)
- **Copy:** "You've used all 5 free scans. Upgrade to Pro for unlimited scanning."

### StoreKit 2 Purchase Failure
- **Screen:** Paywall (Screen 6.1)
- **UI:** Alert with "Try Again" / "Cancel" actions
- **Copy:** "Unable to complete purchase. Please check your payment method and try again."

### iCloud Sync Unavailable
- **Trigger:** User not signed into iCloud, or CloudKit disabled
- **UI:** Settings toggle disabled with subtitle
- **Copy:** "Sign in to iCloud in Settings to enable sync."

### Empty Clause List (No Issues Found)
- **Screen:** Clause Analysis Results (Screen 4.1)
- **UI:** Summary card with green checkmark
- **Copy:** "✅ No significant issues found. This page doesn't contain any clauses that require attention."

---

## Onboarding Variations

### Returning User (Onboarding Dismissed)
- **Trigger:** `hasSeenOnboarding = true`
- **Flow:** App launches directly to Home Screen (Screen 2.1 or 2.2)
- **No onboarding screens shown**

### Camera Permission Previously Denied
- **Trigger:** User skipped onboarding or denied camera access
- **Flow:** First tap on "Scan Lease" shows alert: "Camera access required. Open Settings to enable."

### Pro User (Purchased Before Onboarding Complete)
- **Trigger:** User tapped "Go Pro" on onboarding pricing screen (Screen 1.3)
- **Flow:** Complete purchase → finish onboarding → land on Home Screen with Pro status active

---

## Legal & Disclaimers

### Required Disclaimer Text

**Onboarding Screen 1.1 (Welcome):**
- Footer text: "Educational purposes only. Not legal advice."
- Style: Footnote (13pt Regular), Gray 500
- Position: Below CTA button, centered

**Clause Detail Screen (Screen 4.2):**
- Footer text (bottom of scroll view): "This analysis is AI-generated for educational purposes. Consult a licensed attorney for legal advice."
- Style: Footnote (13pt Regular), Gray 500
- Text alignment: Center
- Padding: 24pt horizontal, 32pt bottom

**PDF Report (Export):**
- Footer text (every page): "Generated by MoveProof — Educational purposes only, not legal advice"
- Style: Footnote (11pt Regular), Gray 500

**Settings > About (Screen 7.1):**
- Row: "Legal Disclaimer" → Opens alert with full text:
  - **Title:** "Important Legal Notice"
  - **Message:** "MoveProof provides AI-generated analysis of lease clauses for educational purposes only. This is not legal advice. We do not guarantee accuracy or completeness of our analysis. Consult a licensed attorney before making legal decisions. By using MoveProof, you acknowledge these limitations and assume all risk."
  - **Action:** "I Understand"

---

## Design Assets & Export Specifications

### Screen Mockups
All mockups saved in: `_bmad-output/planning-artifacts/designs/`

**Mockup Files:**
1. `01-onboarding-welcome.png` — Onboarding welcome screen
2. `02-onboarding-how-it-works.png` — How it works (3 steps)
3. `03-onboarding-pricing.png` — Free vs Pro tiers
4. `04-onboarding-permission.png` — Camera permission request
5. `05-home-empty.png` — Home screen empty state
6. `06-home-with-leases.png` — Home screen with saved leases
7. `07-camera-scan.png` — Camera scan interface
8. `08-scan-preview.png` — Scan preview & confirmation
9. `09-analysis-loading.png` — Analysis loading screen
10. `10-clause-results.png` — Clause analysis results
11. `11-clause-detail.png` — Clause detail modal
12. `12-my-leases-empty.png` — My Leases empty state
13. `13-my-leases-list.png` — My Leases list view
14. `14-lease-detail.png` — Lease detail screen
15. `15-paywall.png` — Paywall (3-tier pricing)
16. `16-settings.png` — Settings screen

**Export Specs:**
- Device frame: iPhone 15 Pro (6.1" display)
- Resolution: 1179 × 2556 pixels (@3x scale)
- Format: PNG with transparency (where applicable)
- Color profile: sRGB

### App Icon
**Not in scope for UX design document** — Logo designer delivers app icon.

**Requirements (for reference):**
- Size: 1024 × 1024px (App Store)
- Format: PNG, no transparency, no alpha channel
- Style: Modern, trustworthy, legal/document theme
- Color: Blue spectrum (Brand Primary #2563EB suggested)

---

## Handoff Notes for Winston (Architect)

### Key Technical Decisions Needed

1. **Edge Function Provider:** Vercel Edge vs. Cloudflare Worker
   - UX expectation: Analysis completes in <5 seconds
   - Consider latency, cold start time, API rate limits

2. **OCR Text Extraction:** Apple Vision framework (client-side)
   - UX shows progress: "Extracting text..." step (Screen 3.3)
   - Needs text cleaning/preprocessing before API call

3. **CloudKit Sync (Pro Tier):** NSPersistentCloudKitContainer
   - UX shows "iCloud Sync" toggle in Settings (Screen 7.1)
   - Needs sync status indicator (optional, Phase 2)

4. **StoreKit 2 Products:** 3 IAP products (annual, monthly, lifetime)
   - UX shows 3-tier paywall with specific pricing (Screen 6.1)
   - Needs App Store Connect product IDs

5. **PDF Generation (Pro Feature):** SwiftUI → PDF or third-party lib
   - UX expectation: Formatted report with risk color coding
   - Consider rendering performance for multi-page reports

### Data Model Validation

Confirm SwiftData models support:
- **Lease → LeaseScan relationship** (one-to-many)
- **LeaseScan embeds FlaggedClause array** (not separate models)
- **CloudKit sync** (NSPersistentCloudKitContainer requires compatible types)

### API Contract (Edge Function)

**Request:**
```json
{
  "text": "Extracted OCR text (string, 500–2000 words typical)"
}
```

**Response:**
```json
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

**Error Response:**
```json
{
  "error": "Network timeout" | "Invalid text" | "API rate limit"
}
```

---

## Handoff Notes for Bob (Story Writer)

### Epic Structure (Suggested Grouping)

**Epic 1: Onboarding Flow** (8 stories)
- Screens 1.1–1.4
- Onboarding state management (`hasSeenOnboarding` flag)
- Camera permission request

**Epic 2: Camera Scanning & OCR** (10 stories)
- Screens 3.1–3.3
- Camera interface (auto/manual modes)
- Vision framework OCR integration
- Error handling (permission denied, OCR failure)

**Epic 3: Clause Analysis** (12 stories)
- Screen 4.1–4.2
- Edge function API integration
- Risk level logic & sorting
- Clause detail modal

**Epic 4: Scan History** (8 stories)
- Screens 5.1–5.3
- SwiftData models (Lease, LeaseScan)
- Save lease flow (name prompt)
- Delete lease (swipe action)

**Epic 5: Home Screen** (6 stories)
- Screens 2.1–2.2
- Empty state vs. populated state
- Scan summary card (free tier usage)
- FAB button

**Epic 6: Paywall & IAP** (10 stories)
- Screen 6.1
- StoreKit 2 purchase flow (3 products)
- Entitlement checking
- Restore purchases
- Debug bypass (DEBUG builds)

**Epic 7: Pro Features** (8 stories)
- CloudKit sync (Settings toggle)
- PDF report generation
- Share sheet integration
- Pro badge UI (Settings, Home)

**Epic 8: Settings & Legal** (6 stories)
- Screen 7.1
- About, Privacy, Terms (web views)
- Clear cache, reset onboarding (DEBUG)
- App version display

**Total: ~68 stories** (slightly over intake estimate, can consolidate)

### Story Format Reminder

Use format: `Story X.Y: [Title]`

**Example:**
```
Story 1.1: Onboarding Welcome Screen

Description:
User sees welcome screen on first app launch with hero image, value prop, and CTA button.

Acceptance Criteria:
- [ ] Hero image displays at top 40% of screen
- [ ] Headline "Understand Your Lease Before You Sign" displays
- [ ] "Get Started" button navigates to Screen 1.2
- [ ] Page indicator shows current position (1 of 4)
- [ ] Screen respects safe area insets (notch, home indicator)

Effort: 1 hour
```

### Testing Guidance for Murat

**Critical User Flows (Priority 1):**
1. **Onboarding → First Scan → Save Lease** (happy path)
2. **Free Tier Limit → Paywall → Purchase → Pro Features Unlocked**
3. **Camera Permission Denied → Settings Prompt → Re-enable**
4. **Scan → Analysis → View Clause Detail → Share Report (Pro)**

**Edge Cases (Priority 2):**
- OCR failure (poor lighting, skewed page)
- Network failure during analysis
- StoreKit 2 purchase failure
- iCloud sync unavailable (not signed in)

---

## Design System Summary (Quick Reference)

### Colors
- **Brand:** #2563EB (Blue 600)
- **High Risk:** #DC2626 (Red 600)
- **Medium Risk:** #F59E0B (Amber 500)
- **Low Risk:** #059669 (Emerald 600)
- **Background:** #FFFFFF (White)
- **Text:** #111827 (Gray 900)

### Typography
- **Large Title:** 34pt Bold
- **Title 1:** 28pt Bold
- **Title 2:** 22pt Bold
- **Headline:** 17pt Semibold
- **Body:** 17pt Regular

### Spacing
- **Base unit:** 4pt
- **Small:** 8pt
- **Medium:** 16pt
- **Large:** 24pt
- **Extra Large:** 32pt

### Corner Radius
- **Buttons (large):** 12pt
- **Cards:** 16pt
- **Badges:** 6–8pt
- **Modals:** 20pt (top corners)

### Shadows
- **Light:** 0 1pt 4pt rgba(0, 0, 0, 0.04)
- **Medium:** 0 2pt 8pt rgba(0, 0, 0, 0.08)
- **Heavy:** 0 8pt 24pt rgba(0, 0, 0, 0.12)

---

## Appendix: iOS Human Interface Guidelines Compliance

### Navigation
✅ **Clear hierarchy:** Navigation bar with back button on all sub-screens  
✅ **Modal context:** Settings, paywall, clause detail presented as sheets  
✅ **Dismissal:** Swipe-down to dismiss modals (native iOS gesture)

### Layout
✅ **Safe areas:** All layouts respect notch, home indicator, status bar  
✅ **Margins:** 16pt minimum horizontal padding for content  
✅ **Tap targets:** 44pt × 44pt minimum for interactive elements

### Typography
✅ **San Francisco font:** System font (SF Pro) for all text  
✅ **Dynamic Type:** All text scales with user preferences  
✅ **Hierarchy:** Clear typographic scale (Large Title → Footnote)

### Color & Contrast
✅ **Semantic colors:** High/Medium/Low risk use iOS semantic colors  
✅ **Accessibility:** WCAG AA contrast ratios (4.5:1 minimum)  
✅ **Dark Mode:** Prepared for Phase 2 (system colors adaptive)

### Components
✅ **Native controls:** SF Symbols, segmented control, toggle, alert  
✅ **Standard patterns:** Share sheet, settings list, modal sheets  
✅ **Familiar interactions:** Swipe-to-delete, pull-to-refresh

### Accessibility
✅ **VoiceOver:** All elements labeled, logical navigation order  
✅ **Dynamic Type:** Layouts adapt to user font size  
✅ **Reduce Motion:** Respects system setting (no essential info in animation)

---

## Version History

**Version 1.0 (2026-02-28):**
- Initial UX design document
- 16 screen mockups defined
- Component library established
- Handoff notes for Winston (Architect) and Bob (Story Writer)

---

**Designer Sign-Off:**

Sally (UX Designer, iOS Factory)  
2026-02-28

**Next Steps:**
1. Generate visual mockups for all 16 screens (see Appendix: Mockup Generation Instructions)
2. Winston (Architect): Read this UX design → create `architecture.md`
3. Bob (Story Writer): Read PRD + UX design + Architecture → create `epics.md`

**End of UX Design Document**
