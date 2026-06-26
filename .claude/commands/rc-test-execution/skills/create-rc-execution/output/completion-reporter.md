# Completion Reporter

Display a comprehensive summary of the RC Test Execution creation process.

## Purpose

Provide the user with a clear, actionable summary of what was created and next steps.

## Input Data

Receives all workflow data:

```json
{
  "execution": {
    "issueKey": "WACQA-650",
    "issueUrl": "https://hellofresh.atlassian.net/browse/WACQA-650",
    "title": "RC 23.15 - Act - iOS"
  },
  "tests": {
    "linkedTests": ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"],
    "successCount": 5,
    "failureCount": 0
  },
  "inputs": {
    "squadName": "Act",
    "platform": "iOS",
    "buildNumber": "23.15"
  }
}
```

## Report Format

### Success Report (All Tests Linked)

```
✅ RC Test Execution Created Successfully!

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📋 Test Execution Details
   Ticket:    WACQA-650
   Title:     RC 23.15 - Act - iOS
   URL:       https://hellofresh.atlassian.net/browse/WACQA-650
   Project:   WACQA
   Status:    TO DO

📱 Test Configuration
   Squad:     Act
   Platform:  iOS
   Build:     23.15

✅ Tests Linked: 5 total
   ✓ WACQA-181: [React Native]Recipe increment flow
   ✓ WACQA-182: [React Native] Age verification during selection...
   ✓ WACQA-183: [React Native] Add on increment/decrement flow
   ✓ WACQA-184: [React Native] Edit delivery flow
   ✓ WACQA-185: [React Native][cart screen] Empty cart

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📝 Next Steps:
   1. Review the Test Execution: https://hellofresh.atlassian.net/browse/WACQA-650
   2. Ensure build 23.15 is installed on your iOS test device
   3. Execute all 5 tests and update their status
   4. Create bug tickets for any failures
   5. Update Overall Execution Status when complete

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### Partial Success Report (Some Tests Failed to Link)

```
⚠️  RC Test Execution Created with Warnings

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📋 Test Execution Details
   Ticket:    WACQA-650
   Title:     RC 23.15 - Act - iOS
   URL:       https://hellofresh.atlassian.net/browse/WACQA-650
   Project:   WACQA
   Status:    TO DO

📱 Test Configuration
   Squad:     Act
   Platform:  iOS
   Build:     23.15

✅ Tests Successfully Linked: 4/5
   ✓ WACQA-181: [React Native]Recipe increment flow
   ✓ WACQA-182: [React Native] Age verification...
   ✓ WACQA-184: [React Native] Edit delivery flow
   ✓ WACQA-185: [React Native][cart screen] Empty cart

❌ Tests Failed to Link: 1
   ✗ WACQA-183: Test not found or not accessible

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📝 Next Steps:
   1. Review the Test Execution: https://hellofresh.atlassian.net/browse/WACQA-650
   2. Manually add WACQA-183 if needed (or verify it exists)
   3. Ensure build 23.15 is installed on your iOS test device
   4. Execute all tests and update their status

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### No Tests Report (Execution Created but No Tests Linked)

```
⚠️  RC Test Execution Created (No Tests Linked)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📋 Test Execution Details
   Ticket:    WACQA-650
   Title:     RC 23.15 - Act - iOS
   URL:       https://hellofresh.atlassian.net/browse/WACQA-650
   Project:   WACQA
   Status:    TO DO

📱 Test Configuration
   Squad:     Act
   Platform:  iOS
   Build:     23.15

⚠️  No tests were found in folder:
   Test Repository/CMA Alliance/Act/iOS RC Test Cases

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📝 Next Steps:
   1. Review the Test Execution: https://hellofresh.atlassian.net/browse/WACQA-650
   2. Manually add tests using the "Add Tests" button
   3. Or verify the test folder path is correct

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Detailed Test List

For executions with many tests (>10), provide a collapsed view:

```
✅ Tests Linked: 25 total

   First 5 tests:
   ✓ WACQA-181: [React Native]Recipe increment flow
   ✓ WACQA-182: [React Native] Age verification...
   ✓ WACQA-183: [React Native] Add on increment/decrement flow
   ✓ WACQA-184: [React Native] Edit delivery flow
   ✓ WACQA-185: [React Native][cart screen] Empty cart
   
   ... and 20 more tests
   
   View all tests: https://hellofresh.atlassian.net/browse/WACQA-650
```

## Error Report

If Test Execution creation fails completely:

```
❌ Failed to Create RC Test Execution

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

❌ Error: Permission denied to create issues in WACQA project

📱 Attempted Configuration
   Squad:     Act
   Platform:  iOS
   Build:     23.15
   Title:     RC 23.15 - Act - iOS

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📝 Troubleshooting:
   1. Verify you have permissions to create issues in WACQA
   2. Check JIRA credentials are configured correctly
   3. Ensure Xray plugin is enabled on your JIRA instance
   4. Contact your JIRA administrator if needed

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Statistics Summary

For multiple executions or reporting:

```
📊 RC Test Execution Statistics

   Created:        WACQA-650
   Tests Found:    5
   Tests Linked:   5
   Success Rate:   100%
   Duration:       12 seconds
```

## Copy-Paste Friendly Output

Provide easy-to-copy information:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📋 Quick Reference (copy-paste friendly):

Ticket:   WACQA-650
URL:      https://hellofresh.atlassian.net/browse/WACQA-650
Title:    RC 23.15 - Act - iOS
Tests:    5 linked
Status:   TO DO

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Logging

For debugging/audit purposes, log detailed information:

```
[2026-06-26 13:30:45] RC Test Execution Creation
  - User Input: Squad=Act, Platform=iOS, Build=23.15
  - Folder: Test Repository/CMA Alliance/Act/iOS RC Test Cases
  - Tests Found: 5
  - Execution Created: WACQA-650
  - Tests Linked: 5/5 (100%)
  - Duration: 12.3s
```

## Next Action Suggestions

Based on the outcome, suggest next actions:

### Success Path
```
✅ Success! You can now:
   • View execution: /browse WACQA-650
   • Clone for next week: /clone-rc-execution WACQA-650
   • Execute tests and update status
```

### Warning Path
```
⚠️  Execution created with warnings. Consider:
   • Reviewing failed test links manually
   • Verifying test folder contents
   • Re-running test discovery
```

### Failure Path
```
❌ Creation failed. Try:
   • Checking JIRA permissions
   • Verifying credentials
   • Contacting support
```

## Output Formatting

### Colors (Terminal)
- ✅ Green: Success messages
- ⚠️  Yellow: Warnings
- ❌ Red: Errors
- 📋 Blue: Information
- 📱 Blue: Configuration
- 📝 Blue: Next steps

### Emojis
- ✅ Success/Completed
- ❌ Error/Failed
- ⚠️  Warning
- ✓ Individual success
- ✗ Individual failure
- 📋 Ticket/Document
- 📱 Mobile/Platform
- 📝 Notes/Steps
- 📊 Statistics

## Return Value

Return a structured summary for programmatic use:

```json
{
  "success": true,
  "executionKey": "WACQA-650",
  "executionUrl": "https://hellofresh.atlassian.net/browse/WACQA-650",
  "testsLinked": 5,
  "testsFailed": 0,
  "totalTests": 5,
  "duration": 12.3,
  "summary": "RC Test Execution WACQA-650 created successfully with 5 tests linked"
}
```

## Integration with Other Skills

Suggest related skills at the end:

```
💡 Related Commands:
   • /clone-rc-execution WACQA-650  - Clone this execution for next week
   • /preview-rc-tests Act iOS      - Preview tests before creating
```
