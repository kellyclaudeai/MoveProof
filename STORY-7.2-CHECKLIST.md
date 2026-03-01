# Story 7.2 Acceptance Criteria Checklist

## Verification Checklist for Story 7.2: StoreKit 2 Purchase Flow

**Story:** Epic 7, Story 7.2  
**Tester:** _____________  
**Date:** _____________  
**Build:** _____________  

---

## ✅ Acceptance Criteria

### 1. PaywallService Extended with purchase() Method
- [ ] Method signature: `func purchase(_ product: Product) async throws -> PurchaseResult`
- [ ] Returns enum with cases: `.success`, `.userCancelled`, `.pending`
- [ ] Method is async and can throw errors
- [ ] Located in `Services/PaywallService.swift`

### 2. purchase() Method Logic
- [ ] Calls `product.purchase()`
- [ ] Handles `PurchaseResult.success`:
  - [ ] Verifies transaction
  - [ ] Calls `transaction.finish()`
  - [ ] Sets `isPro = true`
  - [ ] Returns `.success`
- [ ] Handles `PurchaseResult.userCancelled`:
  - [ ] Returns `.userCancelled` (no error thrown)
- [ ] Handles `PurchaseResult.pending`:
  - [ ] Returns `.pending` (no error thrown)
- [ ] Throws `PaywallError.verificationFailed` on verification failure
- [ ] Throws `PaywallError.unknownResult` on unknown result

### 3. Paywall View Button Actions
- [ ] "Start Annual Plan" button triggers `purchase(annualProduct)`
- [ ] "Start Monthly Plan" button triggers `purchase(monthlyProduct)`
- [ ] "Buy Lifetime Access" button triggers `purchase(lifetimeProduct)`
- [ ] All buttons connected to correct products

### 4. Loading State During Purchase
- [ ] Button shows spinner during purchase
- [ ] Button shows "Processing..." text during purchase
- [ ] Button is disabled during purchase
- [ ] All other purchase buttons disabled during any purchase
- [ ] No other buttons are tappable during purchase
- [ ] Restore Purchases button disabled during purchase
- [ ] Restore button shows "Restoring..." when active

### 5. Success Feedback
- [ ] Haptic feedback fires on success (success notification)
- [ ] Success alert displays: "🎉 Pro unlocked!"
- [ ] Paywall auto-dismisses after ~1.5 seconds
- [ ] Features unlock immediately (no app restart needed)
- [ ] VoiceOver announces: "Purchase successful! Pro unlocked!"

### 6. Error Handling
- [ ] Alert title: "Purchase Failed" for errors
- [ ] Alert message shows clear error description
- [ ] Alert has "Try Again" button (retryable errors)
- [ ] Alert has "Cancel" button (retryable errors)
- [ ] "Try Again" button retries same product purchase
- [ ] Alert shows "OK" only for verification failures
- [ ] Haptic feedback fires on error (error notification)
- [ ] Pending case shows specific message about parental approval

### 7. VoiceOver Announcements
- [ ] Purchase start: "Processing purchase"
- [ ] Purchase success: "Purchase successful! Pro unlocked!"
- [ ] Purchase cancelled: "Purchase cancelled"
- [ ] Purchase pending: Message about parental approval
- [ ] Purchase failed: Error message announced
- [ ] Restore start: "Restoring purchases"
- [ ] Restore success: "Purchases restored successfully"
- [ ] Button states: "Processing purchase" / "Start [Plan] Plan"

---

## 🧪 Test Scenarios

### Test 1: Successful Purchase (Annual Plan)
**Steps:**
1. Open app → Navigate to paywall
2. Tap "Start Annual Plan"
3. Complete purchase in sandbox environment
4. Observe loading state
5. Observe success feedback
6. Verify paywall dismisses
7. Verify Pro features unlocked

**Expected Results:**
- [ ] Button shows "Processing..." with spinner
- [ ] All buttons disabled
- [ ] Success haptic feedback felt
- [ ] "🎉 Pro unlocked!" alert appears
- [ ] Paywall dismisses after ~1.5 seconds
- [ ] Home screen shows "Unlimited scans"
- [ ] Share Report button unlocked

---

### Test 2: User Cancellation
**Steps:**
1. Open paywall
2. Tap any purchase button
3. Tap "Cancel" in StoreKit sheet

**Expected Results:**
- [ ] No error alert shown
- [ ] Paywall remains open
- [ ] Buttons return to normal state
- [ ] VoiceOver announces cancellation

---

### Test 3: Network Error with Retry
**Steps:**
1. Disable Wi-Fi and cellular
2. Open paywall
3. Tap purchase button
4. Observe error
5. Enable network
6. Tap "Try Again"
7. Complete purchase

**Expected Results:**
- [ ] Error alert appears: "Purchase Failed"
- [ ] "Try Again" and "Cancel" buttons present
- [ ] Error haptic feedback felt
- [ ] VoiceOver announces error
- [ ] "Try Again" retries same product
- [ ] Purchase succeeds with network restored

---

### Test 4: Restore Purchases (Pro User)
**Steps:**
1. Have previously purchased Pro
2. Open paywall (new device or reinstall)
3. Tap "Restore Purchases"
4. Observe loading and result

**Expected Results:**
- [ ] Button shows "Restoring..." with spinner
- [ ] Success haptic feedback felt
- [ ] Success message: "✓ Purchases restored"
- [ ] Paywall dismisses
- [ ] Pro features unlocked

---

### Test 5: Restore Purchases (Free User)
**Steps:**
1. Never purchased Pro
2. Open paywall
3. Tap "Restore Purchases"

**Expected Results:**
- [ ] Button shows "Restoring..." with spinner
- [ ] Alert: "No purchases found..."
- [ ] Paywall remains open
- [ ] Still on free plan

---

### Test 6: Pending Purchase (Parental Approval)
**Steps:**
1. Use test account with Ask to Buy enabled
2. Open paywall
3. Tap purchase button
4. Observe pending state

**Expected Results:**
- [ ] Returns `.pending` (no error)
- [ ] Alert: "Purchase Pending"
- [ ] Message mentions parental approval
- [ ] Only "OK" button shown (no retry)
- [ ] Paywall remains open

---

### Test 7: VoiceOver Accessibility
**Steps:**
1. Enable VoiceOver (Settings → Accessibility)
2. Navigate to paywall
3. Swipe through all elements
4. Attempt purchase
5. Listen for announcements

**Expected Results:**
- [ ] All buttons have accessibility labels
- [ ] Processing state announced
- [ ] Success/failure announced
- [ ] Error messages spoken
- [ ] Paywall navigable via VoiceOver

---

### Test 8: Multiple Rapid Taps
**Steps:**
1. Open paywall
2. Rapidly tap purchase button multiple times
3. Tap other purchase buttons while processing

**Expected Results:**
- [ ] Only one purchase initiated
- [ ] All buttons disabled during processing
- [ ] No multiple purchase attempts
- [ ] UI remains responsive

---

## 📝 Additional Notes

**Bugs Found:**
_________________________________________________________________________________________
_________________________________________________________________________________________

**Edge Cases:**
_________________________________________________________________________________________
_________________________________________________________________________________________

**Suggestions:**
_________________________________________________________________________________________
_________________________________________________________________________________________

---

## ✅ Sign-Off

### Developer
- [ ] Code complete
- [ ] Syntax validated
- [ ] Documentation updated
- **Signed:** Amelia (iOS Developer)  
- **Date:** 2026-02-28

### QA Tester
- [ ] All acceptance criteria verified
- [ ] All test scenarios passed
- [ ] No critical bugs found
- [ ] Ready for production
- **Signed:** _________________________  
- **Date:** _________________________

### Product Lead
- [ ] Story requirements met
- [ ] User experience acceptable
- [ ] Ready to merge
- **Signed:** _________________________  
- **Date:** _________________________

---

**Story Status:** ✅ COMPLETE (Awaiting QA)
