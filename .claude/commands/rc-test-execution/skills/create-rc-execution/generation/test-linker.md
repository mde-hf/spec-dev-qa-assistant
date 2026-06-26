# Test Linker

Link discovered test cases to the created Test Execution using Xray API.

## Purpose

Add all discovered tests from the Xray folder to the Test Execution, creating the execution relationships.

## Input Data

Receives:

**From execution-creator.md:**
```json
{
  "issueKey": "WACQA-650",
  "issueId": "54321"
}
```

**From test-collector.md:**
```json
{
  "testKeys": ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"],
  "count": 5
}
```

## Xray Test Linking

### API Endpoint

Xray provides a specific API to add tests to a Test Execution:

```
POST /rest/raven/1.0/api/testexec/{testExecKey}/test
```

### Implementation Options

#### Option 1: Xray REST API (Recommended)

**Add Tests in Bulk:**

```bash
curl -X POST \
  -H "Authorization: Basic [BASE64_CREDENTIALS]" \
  -H "Content-Type: application/json" \
  -d '{
    "add": ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"]
  }' \
  "https://hellofresh.atlassian.net/rest/raven/1.0/api/testexec/WACQA-650/test"
```

**Response:**
```json
{
  "add": {
    "success": ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"],
    "fail": []
  }
}
```

#### Option 2: Individual Test Addition

If bulk fails, add tests one by one:

```bash
for TEST in WACQA-181 WACQA-182 WACQA-183 WACQA-184 WACQA-185; do
  curl -X POST \
    -H "Authorization: Basic [BASE64_CREDENTIALS]" \
    -H "Content-Type: application/json" \
    -d "{\"add\": [\"$TEST\"]}" \
    "https://hellofresh.atlassian.net/rest/raven/1.0/api/testexec/WACQA-650/test"
done
```

#### Option 3: JIRA CLI with Xray Plugin

If JIRA CLI has Xray integration:

```bash
jira xray add-tests WACQA-650 WACQA-181 WACQA-182 WACQA-183 WACQA-184 WACQA-185
```

## Execution Flow

### Step 1: Prepare Test List

Create the payload with all test keys:

```json
{
  "add": ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"]
}
```

### Step 2: Link Tests (Bulk)

Attempt to link all tests in one API call.

**Progress indicator:**
```
Linking tests to WACQA-650... ⏳
```

### Step 3: Verify Linking

Check the response for success/failure:

```json
{
  "add": {
    "success": ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"],
    "fail": []
  }
}
```

### Step 4: Handle Failures

If any tests fail to link, retry individually:

```
⚠️ Failed to link 1 test in bulk, retrying individually...
✓ WACQA-181: Linked
✓ WACQA-182: Linked
❌ WACQA-183: Failed (test not found)
✓ WACQA-184: Linked
✓ WACQA-185: Linked

Successfully linked: 4/5 tests
```

### Step 5: Report Linking

Display linking summary:

```
✓ Linked 5 tests to execution WACQA-650
  - WACQA-181: [React Native]Recipe increment flow
  - WACQA-182: [React Native] Age verification...
  - WACQA-183: [React Native] Add on increment/decrement flow
  - WACQA-184: [React Native] Edit delivery flow
  - WACQA-185: [React Native][cart screen] Empty cart
```

## Batch Processing

For large test counts (>50), process in batches:

```bash
# Batch 1: Tests 1-50
curl -X POST ... -d '{"add": ["WACQA-181", ..., "WACQA-230"]}'

# Batch 2: Tests 51-100
curl -X POST ... -d '{"add": ["WACQA-231", ..., "WACQA-280"]}'
```

**Progress:**
```
Linking tests in batches...
✓ Batch 1/2: 50 tests linked
✓ Batch 2/2: 35 tests linked

Total: 85 tests linked successfully
```

## Output Data

Return linking results:

```json
{
  "executionKey": "WACQA-650",
  "linkedTests": ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"],
  "successCount": 5,
  "failureCount": 0,
  "totalCount": 5,
  "failures": []
}
```

## Error Handling

### Test Execution Not Found

```
❌ Error: Test Execution WACQA-650 not found
   
   The execution may have been deleted or you lack permissions to view it.
```

### Test Not Found

```
⚠️ Warning: Test WACQA-999 not found or not accessible
   Skipping this test.
   
   Successfully linked: 4/5 tests
```

### Permission Denied

```
❌ Error: Permission denied to modify Test Execution WACQA-650
   
   Required permissions:
   - Edit Issues in WACQA
   - Modify Test Executions (Xray)
```

### API Rate Limiting

```
⚠️ Rate limit exceeded, waiting 5 seconds...
✓ Resumed linking tests
```

### Xray Not Enabled

```
❌ Error: Xray API endpoint not accessible
   
   This may indicate:
   - Xray plugin is not enabled on your JIRA instance
   - API endpoint has changed
   
   Please verify Xray is properly configured.
```

## Verification

After linking, verify tests appear in the execution:

```bash
# View Test Execution to confirm tests are linked
jira issue view WACQA-650 | grep "WACQA-181"
```

Or query via API:

```bash
curl -X GET \
  -H "Authorization: Basic [BASE64_CREDENTIALS]" \
  "https://hellofresh.atlassian.net/rest/raven/1.0/api/testexec/WACQA-650/test"
```

**Expected Response:**
```json
[
  {"key": "WACQA-181"},
  {"key": "WACQA-182"},
  {"key": "WACQA-183"},
  {"key": "WACQA-184"},
  {"key": "WACQA-185"}
]
```

## Retry Logic

Implement exponential backoff for failed links:

```
Attempt 1/3: Linking WACQA-183... ⏳
❌ Network error

Attempt 2/3: Retrying in 2 seconds... ⏳
❌ Network error

Attempt 3/3: Retrying in 4 seconds... ⏳
✓ Success
```

## Next Module

Pass linking results to `output/completion-reporter.md` for final summary.
