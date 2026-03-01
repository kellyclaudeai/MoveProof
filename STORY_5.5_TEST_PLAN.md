# Story 5.5 Test Plan: Lease Sorting

## Test Environment
- **Platform**: iOS 18.0+ Simulator (iPhone 16 Pro recommended)
- **Build**: Debug
- **Prerequisites**: At least 5-10 leases with varying dates and addresses

## Test Data Setup

Create test leases with these characteristics:

### Date-Based Test Set
1. "123 Main St" (created today)
2. "456 Oak Ave" (created yesterday)
3. "789 Pine Rd" (created last week)
4. "101 Elm St" (created last month)
5. "202 Maple Dr" (created last year)

### Address-Based Test Set
1. "Apple Street Apt 1"
2. "Banana Boulevard Unit 5"
3. "Cherry Lane House 3"
4. "Date Drive Condo 2"
5. "Elderberry Avenue #4"

## Manual Test Cases

### TC-5.5-1: Sort by Date (Default)
**Steps**:
1. Open My Leases screen
2. Tap ellipsis (•••) button in top-right
3. Observe action sheet

**Expected**:
- "Sort by Date" has checkmark ✓
- "Sort by Address" has no checkmark
- "Cancel" button present

**Verify**:
- Leases display newest → oldest
- Most recent lease at top
- Oldest lease at bottom

---

### TC-5.5-2: Sort by Address
**Steps**:
1. Open My Leases screen
2. Tap ellipsis (•••) button
3. Tap "Sort by Address"

**Expected**:
- Action sheet dismisses
- List re-sorts immediately
- Leases display A → Z alphabetically
- No visible lag or animation glitches

**Verify**:
- "Apple" comes before "Banana"
- "Banana" comes before "Cherry"
- Numbers come before letters (if any)

---

### TC-5.5-3: Toggle Between Sort Options
**Steps**:
1. Start with "Sort by Date" (default)
2. Tap ellipsis → "Sort by Address"
3. Wait 1 second
4. Tap ellipsis → "Sort by Date"
5. Repeat 2-3 times

**Expected**:
- Each change re-sorts immediately
- Checkmark moves to selected option
- No crashes or UI freezes
- Smooth transitions

---

### TC-5.5-4: Sort Persistence Across Sessions
**Steps**:
1. Open My Leases
2. Change sort to "Address"
3. Tap ellipsis → verify checkmark on "Address"
4. Navigate back to Home
5. Close app completely (swipe up)
6. Reopen app
7. Navigate to My Leases
8. Tap ellipsis

**Expected**:
- Leases still sorted by address (A-Z)
- Checkmark on "Sort by Address"
- UserDefaults correctly persisted preference

---

### TC-5.5-5: Empty List State
**Steps**:
1. Delete all leases (or fresh install)
2. Navigate to My Leases
3. Tap ellipsis button

**Expected**:
- Empty state displays ("No Saved Leases")
- Ellipsis button still visible and functional
- Action sheet appears with both sort options
- No crashes when changing sort on empty list

---

### TC-5.5-6: Single Lease
**Steps**:
1. Ensure only 1 lease exists
2. Navigate to My Leases
3. Tap ellipsis → change sort option

**Expected**:
- No visual change (only 1 item)
- No errors
- Checkmark updates correctly
- Action sheet dismisses smoothly

---

## Accessibility Test Cases

### TC-5.5-7: VoiceOver Sort Announcement
**Steps**:
1. Enable VoiceOver (Settings → Accessibility → VoiceOver)
2. Navigate to My Leases
3. Tap ellipsis
4. Select "Sort by Date"
5. Wait 0.2 seconds

**Expected**:
- VoiceOver announces: "Sort option changed to Date"
- Clear, audible announcement
- Announcement doesn't overlap with other UI sounds

**Repeat for "Sort by Address"**:
- VoiceOver announces: "Sort option changed to Address"

---

### TC-5.5-8: VoiceOver Action Sheet Labels
**Steps**:
1. Enable VoiceOver
2. Navigate to My Leases
3. Tap ellipsis
4. Swipe through action sheet options

**Expected**:
- "Sort by Date" announced
- "Sort by Address" announced
- "Cancel" announced
- Checkmark status announced (e.g., "selected" or "checkmark")

---

## Edge Case Test Cases

### TC-5.5-9: Identical Dates
**Steps**:
1. Create 3 leases at exactly the same time (rapid succession)
2. Sort by Date

**Expected**:
- All 3 leases display
- Order is stable (doesn't randomly change)
- Secondary sort by address or ID (implementation-dependent)

---

### TC-5.5-10: Identical Addresses
**Steps**:
1. Create 2 leases with same address: "123 Main St"
2. Sort by Address

**Expected**:
- Both leases display
- Order determined by date (secondary sort)
- No crashes or duplicates

---

### TC-5.5-11: Special Characters in Address
**Steps**:
1. Create leases with addresses:
   - "!!! Important Lease"
   - "### Testing Address"
   - "*** Star Apartment"
2. Sort by Address

**Expected**:
- Special characters sorted consistently
- Typically: symbols → numbers → letters
- No crashes or encoding errors

---

### TC-5.5-12: Very Long Address
**Steps**:
1. Create lease with 200-character address
2. Sort by Address

**Expected**:
- Lease displays correctly (truncated in list)
- Sorting works normally
- No layout breaks or performance issues

---

## Performance Test Cases

### TC-5.5-13: Large Dataset (100+ Leases)
**Steps**:
1. Create 100-200 leases (use debug script if available)
2. Navigate to My Leases
3. Toggle between Date and Address sort 5 times

**Expected**:
- Each sort completes in <200ms (imperceptible to user)
- No lag or stuttering
- Smooth scrolling after sort
- Memory usage stable

---

### TC-5.5-14: Rapid Sort Toggle (Stress Test)
**Steps**:
1. Open My Leases (with 20+ leases)
2. Rapidly toggle sort option 10 times in 5 seconds

**Expected**:
- No crashes
- No memory leaks
- Final sort state is correct
- UI remains responsive

---

## Regression Test Cases

### TC-5.5-15: Swipe-to-Delete Still Works
**Steps**:
1. Sort by Address
2. Swipe left on any lease
3. Tap "Delete"

**Expected**:
- Delete confirmation appears
- Delete succeeds
- List re-sorts correctly after deletion
- Remaining leases stay in sorted order

---

### TC-5.5-16: Navigation to Detail View
**Steps**:
1. Sort by Address
2. Tap on a lease in the middle of the list

**Expected**:
- Detail view opens correctly
- Back button returns to sorted list
- Sort state preserved

---

## Test Results Template

| Test Case | Pass/Fail | Notes | Tester | Date |
|-----------|-----------|-------|--------|------|
| TC-5.5-1  |           |       |        |      |
| TC-5.5-2  |           |       |        |      |
| TC-5.5-3  |           |       |        |      |
| TC-5.5-4  |           |       |        |      |
| TC-5.5-5  |           |       |        |      |
| TC-5.5-6  |           |       |        |      |
| TC-5.5-7  |           |       |        |      |
| TC-5.5-8  |           |       |        |      |
| TC-5.5-9  |           |       |        |      |
| TC-5.5-10 |           |       |        |      |
| TC-5.5-11 |           |       |        |      |
| TC-5.5-12 |           |       |        |      |
| TC-5.5-13 |           |       |        |      |
| TC-5.5-14 |           |       |        |      |
| TC-5.5-15 |           |       |        |      |
| TC-5.5-16 |           |       |        |      |

## Pass Criteria

- **Critical**: TC-5.5-1 through TC-5.5-6 must pass
- **High Priority**: TC-5.5-7, TC-5.5-15, TC-5.5-16 must pass
- **Medium Priority**: TC-5.5-8 through TC-5.5-12 should pass
- **Low Priority**: TC-5.5-13, TC-5.5-14 (performance/stress tests)

## Known Limitations

1. Sort preference is stored locally (UserDefaults), not synced via iCloud
2. Sort applies to entire list, no per-section sorting
3. No animation when list re-orders (SwiftUI limitation with @Query)

## Automated Testing Notes

Consider adding unit tests for:
- `LeaseListViewModel.sortOption` property persistence
- UserDefaults read/write for `leaseSortOption`
- Sort enum raw value encoding/decoding

Consider adding UI tests for:
- Sort action sheet appears
- Checkmark state changes
- List reorders after sort selection
