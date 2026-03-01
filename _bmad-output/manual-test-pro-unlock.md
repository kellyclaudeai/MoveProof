# Manual Testing Guide — Pro Feature Unlock Flow
## Story 7.8

**Tester:** Kelly (QA)  
**Date:** 2026-02-28  
**Platform:** iOS 18.0+ (iPhone/iPad Simulator)

---

## Test Setup

### Prerequisites
- ✅ Xcode 15.0+
- ✅ iPhone 15 Pro Simulator (iOS 18.0+)
- ✅ MoveProof app installed on simulator
- ✅ Build scheme: MoveProof (DEBUG)

### Launch Simulator
```bash
open -a Simulator
# Select: iPhone 15 Pro (iOS 18.0)
```

### Build & Run App
```bash
cd /Users/austenallred/clawd/bmad-factory/projects/moveproof
xcodebuild -scheme MoveProof -destination 'platform=iOS Simulator,name=iPhone 15 Pro' build
open MoveProof.xcodeproj  # Open in Xcode, then Run (⌘R)
```

---

## Test Case 1: Free Tier Initial State

### Steps
1. Launch MoveProof app (first run or after "Clear All Data")
2. Complete onboarding if shown (skip through 4 screens)
3. Arrive at Home screen

### Expected Results
- [ ] **Home Screen:**
  - Top card shows "Free Scans Remaining" (label)
  - Shows "X of 5" (where X = 5 initially)
  - "Go Pro" button visible in top right of card
  - Card has blue gradient background
- [ ] **Empty State (if no leases):**
  - Shows "Scan Your First Lease" headline
  - Shows "5 of 5 free scans remaining" text
  - "Start Scanning" button visible

### Screenshots
- [ ] Capture: Home screen (free tier, empty state)
- [ ] Capture: Home screen (free tier, with saved leases)

---

## Test Case 2: Settings — Free Tier State

### Steps
1. From Home screen, tap Settings gear icon (top right)
2. Observe "Account" section
3. Scroll to "Storage" section

### Expected Results
- [ ] **Account Section:**
  - Shows person icon (gray)
  - Text: "Free Plan"
  - Blue "Upgrade" button visible (right side)
- [ ] **Storage Section:**
  - iCloud Sync toggle visible
  - Subtitle: "Requires Pro" (gray text)
  - Toggle is **DISABLED** (grayed out, can't tap)
- [ ] **Subscription Section:**
  - **HIDDEN** (not shown for free users)

### Screenshots
- [ ] Capture: Settings screen (free tier)

---

## Test Case 3: Share Report — Free Tier Block

### Steps
1. Scan a lease (or create a test scan)
2. View Clause Results screen
3. Observe bottom action bar
4. Tap "Share Report" button

### Expected Results
- [ ] **Share Report Button:**
  - Shows **lock icon** 🔒 (left of text)
  - Text: "Share Report"
  - Blue background
- [ ] **After Tap:**
  - Paywall modal appears immediately
  - Shows 3 pricing tiers (Annual, Monthly, Lifetime)
  - Can close paywall (X button)
  - **PDF does NOT generate**

### Screenshots
- [ ] Capture: Clause Results (Share Report with lock icon)
- [ ] Capture: Paywall modal (after tap)

---

## Test Case 4: Scan Limit Block (Free Tier)

### Steps
1. From Home screen, scan 5 leases (use camera or photo import)
   - Scan 1: Capture → Use Photo → Save
   - Scan 2: Capture → Use Photo → Save
   - Scan 3: Capture → Use Photo → Save
   - Scan 4: Capture → Use Photo → Save
   - Scan 5: Capture → Use Photo → Save
2. Return to Home screen
3. Observe scan count
4. Tap FAB (+ button) or "Start Scanning"

### Expected Results
- [ ] **After 5 Scans:**
  - Home card shows "0 of 5" free scans remaining
  - Home card still shows "Go Pro" button
- [ ] **Tap FAB/Scan Button:**
  - **Blocking paywall appears immediately**
  - Paywall headline: "You've Reached Your Free Scan Limit"
  - Paywall is **non-dismissible** (no X button)
  - **Camera does NOT open**

### Screenshots
- [ ] Capture: Home screen (0 of 5 scans remaining)
- [ ] Capture: Blocking paywall (scan limit reached)

---

## Test Case 5: Pro Unlock (Debug Bypass)

### Steps
1. **Open Settings** → Scroll to bottom
2. **Verify "Developer" section exists** (DEBUG builds only)
3. **Tap "🔓 Unlock Pro (Debug)"**
4. **Observe immediate changes WITHOUT closing Settings**

### Expected Results (Immediate, No Restart)
- [ ] **Toast Notification:**
  - Green checkmark icon
  - Text: "Pro unlocked (debug mode)"
  - Auto-dismisses after 2 seconds
- [ ] **Haptic Feedback:**
  - Feel vibration/tap feedback
- [ ] **Settings Account Section (immediate update):**
  - Free tier row **disappears**
  - **Gradient card appears** (blue gradient background)
  - Star icon (white, 32pt)
  - Text: "MoveProof Pro" (white, bold)
  - Subtext: "Active" (white, 80% opacity)
  - "PRO" badge (white text, 20% white background)
- [ ] **Settings Storage Section (immediate update):**
  - iCloud Sync subtitle changes to "Sync leases across devices"
  - Toggle becomes **ENABLED** (if signed into iCloud)
  - Can now tap toggle on/off
- [ ] **Settings Subscription Section:**
  - **NEW SECTION APPEARS** (below Account)
  - Shows "Manage Subscription" row
  - Shows "Restore Purchases" row

### Screenshots
- [ ] Capture: Settings (Pro gradient card visible)
- [ ] Capture: Settings (iCloud Sync toggle enabled)
- [ ] Capture: Toast notification (if fast enough)

---

## Test Case 6: Home Screen After Pro Unlock

### Steps
1. Close Settings (tap X button)
2. Observe Home screen
3. Check scan summary card

### Expected Results (Immediate, No Restart)
- [ ] **Scan Summary Card:**
  - Label changes to: "Pro Account" (was "Free Scans Remaining")
  - Value changes to: "Unlimited" (was "X of 5")
  - "Go Pro" button **DISAPPEARS** (no longer shown)
  - Gradient background remains (blue)
  - Icon remains (doc.text.viewfinder)

### Screenshots
- [ ] Capture: Home screen (Pro unlocked, unlimited scans)

---

## Test Case 7: Scan Flow After Pro Unlock

### Steps
1. From Home screen, tap FAB (+ button)
2. Tap "Scan with Camera"
3. Observe camera opening

### Expected Results
- [ ] **No Paywall:**
  - Camera opens immediately
  - **No blocking paywall** (even if prior scans >= 5)
- [ ] **Can Scan Unlimited:**
  - Complete scan flow
  - Scan count increments but doesn't block
  - Home screen still shows "Unlimited"

### Screenshots
- [ ] Capture: Camera view (Pro user)

---

## Test Case 8: Share Report After Pro Unlock

### Steps
1. Navigate to Clause Results screen (any saved lease)
2. Observe "Share Report" button
3. Tap "Share Report"
4. Wait for PDF generation

### Expected Results (Immediate, No Paywall)
- [ ] **Share Report Button:**
  - Shows **share icon** 📤 (NOT lock)
  - Text: "Share Report"
  - Blue background
- [ ] **After Tap:**
  - Button shows "Processing..." with spinner
  - Button disabled during generation
  - **PDF generates** (1-3 seconds)
  - **Share sheet appears** (not paywall)
  - Share sheet shows PDF preview
  - Options: Messages, Mail, AirDrop, Save to Files, etc.
- [ ] **No Errors:**
  - No paywall appears
  - No "Requires Pro" message

### Screenshots
- [ ] Capture: Share Report button (share icon visible)
- [ ] Capture: Share sheet (PDF preview)

---

## Test Case 9: Pro Status Persistence

### Steps
1. **Force Quit App:**
   - Double-tap Home button (or swipe up on simulator)
   - Swipe up on MoveProof to close
2. **Relaunch App:**
   - Tap MoveProof icon to open
3. **Observe Pro Status**

### Expected Results (Pro Status Persists)
- [ ] **Home Screen:**
  - Shows "Pro Account" / "Unlimited" (not "X of 5")
  - "Go Pro" button still hidden
- [ ] **Settings:**
  - Shows Pro gradient card (not "Free Plan")
  - iCloud Sync toggle still enabled
  - Subscription section still visible
- [ ] **Share Report:**
  - Shows share icon (not lock)
  - Generates PDF (no paywall)

**Note:** Debug bypass persists via UserDefaults. In production, StoreKit entitlements would restore Pro status.

### Screenshots
- [ ] Capture: Home screen after relaunch (Pro still active)

---

## Test Case 10: Debug Bypass Reset (Optional)

### Steps
1. Open Settings → Developer
2. Tap "Clear All Data" (red, destructive button)
3. Confirm deletion in alert
4. Observe app reset to fresh state

### Expected Results
- [ ] **Alert:**
  - Title: "Delete All Leases?"
  - Message: "This will permanently delete all scanned leases and data..."
  - Actions: "Delete All" (red) / "Cancel"
- [ ] **After Confirm:**
  - All leases deleted
  - Scan count reset to 0
  - **Pro status cleared** (returns to free tier)
  - Home screen shows "5 of 5 free scans remaining"
  - Settings shows "Free Plan" with "Upgrade" button
- [ ] **Toast:**
  - "All data cleared" (appears briefly)

### Screenshots
- [ ] Capture: Reset to free tier (after Clear All Data)

---

## Test Summary Checklist

### Free Tier Features (Before Pro Unlock)
- [ ] Home shows "Free Scans Remaining" / "X of 5"
- [ ] Home shows "Go Pro" button
- [ ] Settings shows "Free Plan" with "Upgrade"
- [ ] iCloud Sync toggle disabled
- [ ] Share Report shows lock icon
- [ ] Tapping Share Report opens paywall
- [ ] Scan limit blocks after 5 scans

### Pro Features (After Debug Bypass)
- [ ] Home shows "Pro Account" / "Unlimited"
- [ ] "Go Pro" button disappears
- [ ] Settings shows Pro gradient card
- [ ] Settings shows "Subscription" section
- [ ] iCloud Sync toggle enabled
- [ ] Share Report shows share icon
- [ ] Tapping Share Report generates PDF
- [ ] No scan limit (unlimited scans)

### Reactivity (No Restart Required)
- [ ] All UI updates happen immediately
- [ ] No need to close/reopen Settings
- [ ] No need to navigate away and back
- [ ] No app restart required

### Persistence
- [ ] Pro status persists after force quit
- [ ] All Pro features remain unlocked
- [ ] Debug bypass flag stored in UserDefaults

---

## Bug Reporting

If any test fails, file a bug with:
- ✅ Test case number (e.g., "Test Case 5")
- ✅ Expected result
- ✅ Actual result
- ✅ Screenshots/screen recording
- ✅ iOS version and device model
- ✅ Steps to reproduce

**Bug Tracker:** [Link to JIRA/GitHub Issues]

---

## Test Results

**Tester Name:** _________________  
**Date Tested:** _________________  
**iOS Version:** _________________  
**Device:** _________________

**Overall Status:**
- [ ] ✅ All tests passed
- [ ] ⚠️ Some tests failed (see bugs below)
- [ ] ❌ Critical failures (blocking release)

**Bugs Filed:**
1. _______________________________
2. _______________________________
3. _______________________________

**Sign-Off:** _________________  
**Date:** _________________

---

**END OF MANUAL TESTING GUIDE**
