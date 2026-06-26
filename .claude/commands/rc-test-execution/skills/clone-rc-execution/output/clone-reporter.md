# Clone Reporter

Display a comprehensive summary of the Test Execution cloning operation.

## Purpose

Provide the user with a clear, actionable summary of the cloning process, showing what was cloned, what changed, and next steps.

## Input Data

Receives all workflow data:

```json
{
  "original": {
    "key": "WACQA-632",
    "title": "RC 23.12 - Cart - iOS",
    "testCount": 5
  },
  "clone": {
    "key": "WACQA-650",
    "url": "https://hellofresh.atlassian.net/browse/WACQA-650",
    "title": "RC 23.15 - Cart - iOS",
    "testCount": 5
  },
  "changes": {
    "build": "23.12 → 23.15",
    "squad": "Cart (no change)",
    "platform": "iOS (no change)"
  },
  "testsCopied": {
    "successful": 5,
    "failed": 0,
    "total": 5
  }
}
```

## Report Format

### Full Success Report

```
✅ Test Execution Cloned Successfully!

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📋 Clone Summary

   Original:  WACQA-632
              RC 23.12 - Cart - iOS
              https://hellofresh.atlassian.net/browse/WACQA-632
   
   Clone:     WACQA-650
              RC 23.15 - Cart - iOS
              https://hellofresh.atlassian.net/browse/WACQA-650

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🔄 Changes Applied

   Build:      23.12  →  23.15  ✓
   Squad:      Cart (preserved)
   Platform:   iOS (preserved)
   
   Labels:     Updated build label
   Description: Updated with new build and clone reference

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ Tests Copied: 5/5

   ✓ WACQA-181: [React Native]Recipe increment flow
   ✓ WACQA-182: [React Native] Age verification during selection...
   ✓ WACQA-183: [React Native] Add on increment/decrement flow
   ✓ WACQA-184: [React Native] Edit delivery flow
   ✓ WACQA-185: [React Native][cart screen] Empty cart

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📝 Next Steps:
   
   1. Review the cloned execution:
      https://hellofresh.atlassian.net/browse/WACQA-650
   
   2. Ensure build 23.15 is installed on your iOS test device
   
   3. Execute all 5 tests and update their status
   
   4. Report any bugs found during execution
   
   5. Update Overall Execution Status when complete

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

💡 Quick Commands:
   
   View clone:  /browse WACQA-650
   Clone again: /clone-rc-execution WACQA-650

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### Partial Success Report

When some tests fail to copy:

```
⚠️  Test Execution Cloned with Warnings

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📋 Clone Summary

   Original:  WACQA-632 (5 tests)
   Clone:     WACQA-650 (4 tests)
              https://hellofresh.atlassian.net/browse/WACQA-650

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🔄 Changes Applied

   Build:      23.12  →  23.15  ✓
   Squad:      Cart (preserved)
   Platform:   iOS (preserved)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ Tests Successfully Copied: 4/5

   ✓ WACQA-181: [React Native]Recipe increment flow
   ✓ WACQA-182: [React Native] Age verification...
   ✓ WACQA-184: [React Native] Edit delivery flow
   ✓ WACQA-185: [React Native][cart screen] Empty cart

❌ Tests Failed to Copy: 1/5

   ✗ WACQA-183: Test not found or not accessible

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📝 Action Required:

   The clone was created but 1 test could not be copied.
   
   Options:
   • Manually add WACQA-183 to the execution if needed
   • Check if WACQA-183 still exists
   • Proceed with the 4 available tests

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### Multiple Changes Report

When squad or platform changed:

```
✅ Test Execution Cloned Successfully!

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📋 Clone Summary

   Original:  WACQA-632
              RC 23.12 - Cart - iOS
   
   Clone:     WACQA-650
              RC 23.15 - Act - Android

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🔄 Changes Applied

   Build:      23.12  →  23.15      ✓ Changed
   Squad:      Cart   →  Act        ✓ Changed
   Platform:   iOS    →  Android    ✓ Changed
   
   Labels:     Updated: ios → android
   Component:  Updated: Cart → Act

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

⚠️  Note: Platform Changed

   The tests copied are from the iOS folder:
   Test Repository/CMA Alliance/Cart/iOS RC Test Cases
   
   Consider whether these tests are appropriate for Android testing.
   You may need to manually adjust the test selection.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ Tests Copied: 5/5
   
   All tests from original execution were copied.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### Large Test Count Display

For many tests (>10):

```
✅ Test Execution Cloned Successfully!

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📋 Clone Summary

   Original:  WACQA-632 (45 tests)
   Clone:     WACQA-650 (45 tests)
              https://hellofresh.atlassian.net/browse/WACQA-650

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🔄 Changes Applied

   Build:      23.12  →  23.15  ✓

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ Tests Copied: 45/45

   First 5 tests:
   ✓ WACQA-181: Recipe increment flow
   ✓ WACQA-182: Age verification...
   ✓ WACQA-183: Add on increment/decrement flow
   ✓ WACQA-184: Edit delivery flow
   ✓ WACQA-185: Empty cart
   
   ... and 40 more tests
   
   View all tests in execution:
   https://hellofresh.atlassian.net/browse/WACQA-650

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Comparison Table

Side-by-side comparison of original and clone:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📊 Comparison

   Field          Original (WACQA-632)    Clone (WACQA-650)
   ─────────────  ──────────────────────  ─────────────────
   Build          23.12                   23.15 ✓
   Squad          Cart                    Cart
   Platform       iOS                     iOS
   Tests          5                       5 ✓
   Status         Done                    TO DO
   Labels         3                       3 ✓
   
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Statistics Summary

Provide operation statistics:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📊 Clone Statistics

   Cloned from:    WACQA-632
   Created:        WACQA-650
   
   Tests copied:   5/5 (100%)
   Labels copied:  3
   Duration:       8.5 seconds
   
   Success rate:   100%

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Copy-Paste Friendly Section

Provide easy-to-copy information:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📋 Quick Reference (copy-paste friendly)

Original:  WACQA-632 - RC 23.12 - Cart - iOS
Clone:     WACQA-650 - RC 23.15 - Cart - iOS
URL:       https://hellofresh.atlassian.net/browse/WACQA-650
Tests:     5 copied
Status:    TO DO

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Timeline Display

Show what happened and when:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🕐 Clone Timeline

   13:45:12  Started cloning WACQA-632
   13:45:13  Extracted metadata (Build: 23.12, Squad: Cart, Platform: iOS)
   13:45:14  Collected user input (New build: 23.15)
   13:45:15  Extracted 5 tests from original
   13:45:17  Created clone WACQA-650
   13:45:19  Copied 5 tests to clone
   13:45:20  Verification complete
   
   Total duration: 8 seconds

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Related Commands

Suggest next actions:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

💡 What's Next?

   View clone:
   /browse WACQA-650
   
   Clone again for next week:
   /clone-rc-execution WACQA-650
   
   Create new execution:
   /create-rc-execution

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Error Summary

If errors occurred during clone:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

⚠️  Warnings & Errors

   1 warning:
   • WACQA-183 could not be copied (test not found)
   
   0 errors
   
   Clone completed with warnings.
   Manual action may be required.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Clone History

If tracking clone history:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📜 Clone History

   This is part of a clone chain:
   
   WACQA-600 (23.10) → WACQA-620 (23.11) → WACQA-632 (23.12) → WACQA-650 (23.15)
                                                     ↑              ↑
                                                  Original        Clone

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Success Indicators

Visual success indicators:

```
✅ Ticket created
✅ Metadata updated
✅ Labels copied
✅ Tests linked
✅ Verification passed

Clone operation: 100% complete
```

## Return Value

Return structured summary for programmatic use:

```json
{
  "success": true,
  "original": {
    "key": "WACQA-632",
    "title": "RC 23.12 - Cart - iOS",
    "testCount": 5
  },
  "clone": {
    "key": "WACQA-650",
    "url": "https://hellofresh.atlassian.net/browse/WACQA-650",
    "title": "RC 23.15 - Cart - iOS",
    "testCount": 5
  },
  "changes": {
    "buildChanged": true,
    "squadChanged": false,
    "platformChanged": false
  },
  "tests": {
    "copied": 5,
    "failed": 0,
    "total": 5,
    "successRate": 100
  },
  "duration": 8.5,
  "warnings": [],
  "errors": [],
  "summary": "Successfully cloned WACQA-632 to WACQA-650 with 5 tests"
}
```

## Emoji Guide

Consistent emoji usage:

- ✅ Success / Completed
- ⚠️ Warning
- ❌ Error / Failed
- ✓ Individual success item
- ✗ Individual failed item
- 📋 Ticket / Document
- 🔄 Changes / Update
- 📝 Notes / Next steps
- 💡 Suggestion / Tip
- 📊 Statistics / Data
- 🕐 Time / Timeline
- 📜 History
- 🎉 Celebration (major success)

## Logging

For debugging/audit trail:

```
[2026-06-26 13:45:20] Clone Operation Complete
  - Original: WACQA-632 (RC 23.12 - Cart - iOS)
  - Clone: WACQA-650 (RC 23.15 - Cart - iOS)
  - Changes: Build 23.12→23.15
  - Tests: 5/5 copied (100%)
  - Duration: 8.5s
  - Status: Success
  - User: john.doe@hellofresh.com
```

## Final Output

End with clear action items:

```
✅ Clone complete! Your next RC Test Execution is ready.

   View it here: https://hellofresh.atlassian.net/browse/WACQA-650
   
   Happy testing! 🚀
```
