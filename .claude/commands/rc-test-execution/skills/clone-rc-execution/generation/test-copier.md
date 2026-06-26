# Test Copier

Copy all test links from the original Test Execution to the cloned execution.

## Purpose

Link all the same tests from the original execution to the newly cloned execution, preserving test order and ensuring identical test coverage.

## Input Data

Receives from previous modules:

**From execution-cloner.md:**
```json
{
  "clonedExecution": {
    "issueKey": "WACQA-650",
    "issueId": "54789"
  }
}
```

**From test-extractor.md:**
```json
{
  "tests": [
    {"key": "WACQA-181"},
    {"key": "WACQA-182"},
    {"key": "WACQA-183"},
    {"key": "WACQA-184"},
    {"key": "WACQA-185"}
  ],
  "testKeys": ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"],
  "totalCount": 5
}
```

## Copying Process

### Step 1: Prepare Test List

Extract test keys to be linked:

```javascript
const testKeys = ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"];
```

### Step 2: Link Tests (Bulk)

Use Xray API to link all tests at once:

```bash
curl -X POST \
  -H "Authorization: Basic [BASE64_CREDENTIALS]" \
  -H "Content-Type: application/json" \
  -d '{
    "add": ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"]
  }' \
  "https://hellofresh.atlassian.net/rest/raven/1.0/api/testexec/WACQA-650/test"
```

**Expected Response:**

```json
{
  "add": {
    "success": ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"],
    "fail": []
  }
}
```

### Step 3: Verify Linking

Check that all tests were linked successfully:

```javascript
function verifyLinking(response, expectedTests) {
  const successKeys = response.add.success || [];
  const failKeys = response.add.fail || [];
  
  return {
    successCount: successKeys.length,
    failCount: failKeys.length,
    success: failKeys.length === 0,
    failedTests: failKeys
  };
}
```

### Step 4: Handle Failures (If Any)

If bulk linking partially failed, retry individually:

```javascript
async function retryFailedTests(failedTests, executionKey) {
  const results = [];
  
  for (const testKey of failedTests) {
    try {
      await linkSingleTest(executionKey, testKey);
      results.push({ key: testKey, success: true });
    } catch (error) {
      results.push({ key: testKey, success: false, error: error.message });
    }
  }
  
  return results;
}
```

```bash
# Link single test
curl -X POST \
  -H "Authorization: Basic [BASE64_CREDENTIALS]" \
  -H "Content-Type: application/json" \
  -d '{"add": ["WACQA-183"]}' \
  "https://hellofresh.atlassian.net/rest/raven/1.0/api/testexec/WACQA-650/test"
```

### Step 5: Display Progress

Show linking progress to user:

```
Copying tests to WACQA-650... ⏳

✓ Linked 5 tests in bulk:
  • WACQA-181: [React Native]Recipe increment flow
  • WACQA-182: [React Native] Age verification...
  • WACQA-183: [React Native] Add on increment/decrement flow
  • WACQA-184: [React Native] Edit delivery flow
  • WACQA-185: [React Native][cart screen] Empty cart

All tests copied successfully! ✅
```

## Batch Processing

For large test counts (>50), process in batches:

```javascript
function batchTests(testKeys, batchSize = 50) {
  const batches = [];
  
  for (let i = 0; i < testKeys.length; i += batchSize) {
    batches.push(testKeys.slice(i, i + batchSize));
  }
  
  return batches;
}

// Example:
// 120 tests → [batch1: 50, batch2: 50, batch3: 20]
```

**Progress display:**

```
Copying 120 tests to WACQA-650...

✓ Batch 1/3: 50 tests linked
✓ Batch 2/3: 50 tests linked
✓ Batch 3/3: 20 tests linked

Total: 120 tests copied successfully! ✅
```

## Test Order Preservation

Ensure tests are linked in the same order as original:

```javascript
function preserveOrder(tests) {
  // Xray API preserves order of array
  // Just ensure we pass tests in same order as extracted
  return tests.map(t => t.key);
}
```

**Verification:**

```bash
# Get test order in original
curl -X GET \
  "https://hellofresh.atlassian.net/rest/raven/1.0/api/testexec/WACQA-632/test"

# Compare with clone
curl -X GET \
  "https://hellofresh.atlassian.net/rest/raven/1.0/api/testexec/WACQA-650/test"

# Order should match
```

## Output Data

Return test copying results:

```json
{
  "originalExecution": "WACQA-632",
  "clonedExecution": "WACQA-650",
  "testsCopied": {
    "total": 5,
    "successful": 5,
    "failed": 0,
    "successfulTests": [
      "WACQA-181",
      "WACQA-182",
      "WACQA-183",
      "WACQA-184",
      "WACQA-185"
    ],
    "failedTests": []
  },
  "copySuccess": true
}
```

## Display Formats

### Compact Display (Many Tests)

```
✓ Copied 85 tests from WACQA-632 to WACQA-650
  
  All tests linked successfully.
  
  View execution: https://hellofresh.atlassian.net/browse/WACQA-650
```

### Detailed Display (Few Tests)

```
✓ Copied 5 tests from WACQA-632 to WACQA-650:
  
  1. WACQA-181: [React Native]Recipe increment flow
  2. WACQA-182: [React Native] Age verification...
  3. WACQA-183: [React Native] Add on increment/decrement flow
  4. WACQA-184: [React Native] Edit delivery flow
  5. WACQA-185: [React Native][cart screen] Empty cart
  
  All tests ready for execution! ✅
```

### Partial Success Display

```
⚠️  Copied 4 out of 5 tests to WACQA-650:
  
  ✓ Successfully copied:
    • WACQA-181: Recipe increment flow
    • WACQA-182: Age verification...
    • WACQA-184: Edit delivery flow
    • WACQA-185: Empty cart
  
  ✗ Failed to copy:
    • WACQA-183: Test not found or not accessible
  
  You can manually add WACQA-183 if needed.
```

## Error Handling

### No Tests to Copy

```
⚠️  Warning: No tests to copy from WACQA-632
   
   Original execution is empty.
   Clone WACQA-650 created successfully but has no tests.
   
   You can add tests manually later.
```

### Bulk Linking Failed

```
❌ Error: Bulk test linking failed
   Trying individual linking... ⏳
   
   ✓ WACQA-181: Linked
   ✓ WACQA-182: Linked
   ❌ WACQA-183: Failed (not found)
   ✓ WACQA-184: Linked
   ✓ WACQA-185: Linked
   
   Result: 4/5 tests copied
```

### Permission Denied

```
❌ Error: Permission denied to add tests to WACQA-650
   
   You need "Edit Test Executions" permission.
   Contact your JIRA administrator.
```

### Test Not Accessible

```
⚠️  Warning: Some tests could not be linked:
   
   • WACQA-999: Test not found (may have been deleted)
   • WACQA-888: Permission denied
   
   Successfully linked: 3/5 tests
   
   Would you like to:
   1. Continue with 3 tests
   2. Cancel clone and delete WACQA-650
   
   > Choice: 1
   ✓ Continuing with 3 tests
```

### API Rate Limiting

```
⚠️  Rate limit exceeded
   Waiting 5 seconds... ⏳
   
   Resuming... ✓
   
   ✓ Batch 3/5: 50 tests linked
```

### Network Error

```
❌ Error: Network error while linking tests
   
   Attempt 1/3: Failed (timeout)
   Attempt 2/3: Retrying... ⏳
   ✓ Success
   
   Tests linked successfully on retry.
```

## Verification

### Post-Copy Verification

After linking, verify tests are in clone:

```bash
# Get tests from clone
curl -X GET \
  "https://hellofresh.atlassian.net/rest/raven/1.0/api/testexec/WACQA-650/test"
```

**Compare counts:**

```javascript
function verifyTestCount(originalCount, clonedCount) {
  if (originalCount === clonedCount) {
    return { match: true, message: `✓ Test count matches: ${clonedCount}` };
  } else {
    return {
      match: false,
      message: `⚠️ Test count mismatch: Original ${originalCount}, Clone ${clonedCount}`
    };
  }
}
```

### Test Integrity Check

Verify all test keys match:

```javascript
function verifyTestKeys(originalKeys, clonedKeys) {
  const missing = originalKeys.filter(key => !clonedKeys.includes(key));
  const extra = clonedKeys.filter(key => !originalKeys.includes(key));
  
  if (missing.length === 0 && extra.length === 0) {
    return { match: true, message: "✓ All tests match" };
  } else {
    return {
      match: false,
      missing,
      extra,
      message: `⚠️ Test mismatch: ${missing.length} missing, ${extra.length} extra`
    };
  }
}
```

## Rollback on Failure

If critical failure occurs, optionally rollback:

```javascript
async function rollbackOnFailure(clonedKey, failureReason) {
  console.log(`⚠️ Critical failure: ${failureReason}`);
  console.log(`Would you like to delete the incomplete clone ${clonedKey}? (yes/no)`);
  
  const answer = await getUserInput();
  
  if (answer === 'yes') {
    await deleteIssue(clonedKey);
    console.log(`✓ Deleted incomplete clone ${clonedKey}`);
  } else {
    console.log(`Clone ${clonedKey} preserved (you can add tests manually)`);
  }
}
```

## Progress Tracking

Track progress for long-running operations:

```
Copying tests to WACQA-650...

Progress: [████████████████████----------] 67% (80/120 tests)

Estimated time remaining: 15 seconds
```

## Success Summary

Final summary after successful copy:

```
✅ Clone Complete!

  Original:  WACQA-632 "RC 23.12 - Cart - iOS" (5 tests)
  Clone:     WACQA-650 "RC 23.15 - Cart - iOS" (5 tests)
  
  Tests copied: 5/5 (100%)
  Status: TO DO (ready for execution)
  
  📋 View clone: https://hellofresh.atlassian.net/browse/WACQA-650
```

## Next Module

Pass results to `output/clone-reporter.md` for final report display.
