# Test Extractor

Extract all linked tests from the original Test Execution to be copied to the clone.

## Purpose

Retrieve all test cases that are linked to the original Test Execution so they can be linked to the cloned execution.

## Input Data

Receives from `ticket-input.md`:

```json
{
  "ticketKey": "WACQA-632",
  "ticketId": "54321"
}
```

## Xray API - Get Tests from Execution

### API Endpoint

```
GET /rest/raven/1.0/api/testexec/{testExecKey}/test
```

### Implementation

**Using Xray REST API:**

```bash
curl -X GET \
  -H "Authorization: Basic [BASE64_CREDENTIALS]" \
  -H "Content-Type: application/json" \
  "https://hellofresh.atlassian.net/rest/raven/1.0/api/testexec/WACQA-632/test"
```

**Expected Response:**

```json
[
  {
    "id": "12345",
    "key": "WACQA-181",
    "summary": "[React Native]Recipe increment flow",
    "self": "https://hellofresh.atlassian.net/rest/api/2/issue/12345"
  },
  {
    "id": "12346",
    "key": "WACQA-182",
    "summary": "[React Native] Age verification during selection recipe preview",
    "self": "https://hellofresh.atlassian.net/rest/api/2/issue/12346"
  },
  {
    "id": "12347",
    "key": "WACQA-183",
    "summary": "[React Native] Add on increment/decrement flow",
    "self": "https://hellofresh.atlassian.net/rest/api/2/issue/12347"
  },
  {
    "id": "12348",
    "key": "WACQA-184",
    "summary": "[React Native] Edit delivery flow",
    "self": "https://hellofresh.atlassian.net/rest/api/2/issue/12348"
  },
  {
    "id": "12349",
    "key": "WACQA-185",
    "summary": "[React Native][cart screen] Empty cart",
    "self": "https://hellofresh.atlassian.net/rest/api/2/issue/12349"
  }
]
```

## Execution Flow

### Step 1: Query Linked Tests

Make API call to retrieve all tests:

```
Fetching tests from WACQA-632... ⏳
```

### Step 2: Parse Response

Extract test keys and metadata:

```json
{
  "tests": [
    {
      "key": "WACQA-181",
      "id": "12345",
      "summary": "[React Native]Recipe increment flow"
    },
    {
      "key": "WACQA-182",
      "id": "12346",
      "summary": "[React Native] Age verification..."
    }
  ],
  "testKeys": ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"],
  "totalCount": 5
}
```

### Step 3: Validate Tests

Verify each test is accessible and valid:

```bash
# Check test still exists
for test_key in WACQA-181 WACQA-182 WACQA-183; do
  jira issue view $test_key --plain --columns type,status
done
```

**Filter out:**
- Deleted tests
- Tests user cannot access
- Non-test issue types

### Step 4: Organize Tests

Maintain the original order:

```json
{
  "validTests": [
    {"key": "WACQA-181", "summary": "..."},
    {"key": "WACQA-182", "summary": "..."},
    {"key": "WACQA-183", "summary": "..."},
    {"key": "WACQA-184", "summary": "..."},
    {"key": "WACQA-185", "summary": "..."}
  ],
  "validCount": 5,
  "invalidTests": [],
  "invalidCount": 0
}
```

### Step 5: Display to User

Show found tests:

```
✓ Found 5 linked tests in WACQA-632:
  
  1. WACQA-181: [React Native]Recipe increment flow
  2. WACQA-182: [React Native] Age verification during selection...
  3. WACQA-183: [React Native] Add on increment/decrement flow
  4. WACQA-184: [React Native] Edit delivery flow
  5. WACQA-185: [React Native][cart screen] Empty cart
  
  All tests will be copied to the cloned execution.
```

## Additional Test Metadata

### Test Execution Results

Optionally extract test execution results from original (for reference only, not copied):

```json
{
  "results": [
    {
      "testKey": "WACQA-181",
      "status": "PASS",
      "executedBy": "user@hellofresh.com",
      "executedOn": "2026-06-20T10:00:00.000Z"
    }
  ]
}
```

**Note:** Results are NOT copied to clone (clone starts fresh with TO DO status).

### Test Details

Optionally fetch additional test details:

```bash
curl -X GET \
  -H "Authorization: Basic [BASE64_CREDENTIALS]" \
  "https://hellofresh.atlassian.net/rest/api/2/issue/WACQA-181"
```

**Extract:**
- Test type (Manual, Automated)
- Priority
- Labels
- Components

**Use case:** Display rich test list to user for verification.

## Alternative Methods

### Method 1: JIRA Issue Links

If Xray API is unavailable, use JIRA issue links:

```bash
# Get all issue links
curl -X GET \
  -H "Authorization: Basic [BASE64_CREDENTIALS]" \
  "https://hellofresh.atlassian.net/rest/api/2/issue/WACQA-632?fields=issuelinks"
```

**Filter links:**
- Link type: "tests" or "is tested by"
- Link direction: inward or outward

### Method 2: JQL Search

Search for tests linked to execution:

```bash
jira issue list \
  --jql "issue in linkedIssues('WACQA-632') AND type = Test" \
  --columns key,summary,type
```

## Output Data

Return extracted test information:

```json
{
  "originalExecution": {
    "key": "WACQA-632",
    "title": "RC 23.12 - Cart - iOS"
  },
  "tests": [
    {
      "key": "WACQA-181",
      "id": "12345",
      "summary": "[React Native]Recipe increment flow",
      "type": "Manual"
    }
  ],
  "testKeys": ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"],
  "totalCount": 5,
  "validCount": 5,
  "invalidCount": 0,
  "extractionMethod": "xray-api",
  "extractionSuccess": true
}
```

## Display Formats

### Compact Format (for many tests)

```
✓ Found 25 tests in WACQA-632
  
  First 5:
    • WACQA-181: Recipe increment flow
    • WACQA-182: Age verification...
    • WACQA-183: Add on increment/decrement flow
    • WACQA-184: Edit delivery flow
    • WACQA-185: Empty cart
  
  ... and 20 more tests
  
  All 25 tests will be copied to clone.
```

### Detailed Format (for few tests)

```
✓ Found 5 tests in WACQA-632:
  
  WACQA-181: [React Native]Recipe increment flow
    Type: Manual
    Status: Open
    
  WACQA-182: [React Native] Age verification during selection...
    Type: Manual
    Status: Open
    
  [... 3 more tests ...]
  
  All tests will be copied to clone.
```

### Grouped Format (by type or component)

```
✓ Found 8 tests in WACQA-632 (grouped by type):
  
  Manual Tests (5):
    • WACQA-181: Recipe increment flow
    • WACQA-182: Age verification...
    • WACQA-183: Add on increment...
    • WACQA-184: Edit delivery flow
    • WACQA-185: Empty cart
  
  Automated Tests (3):
    • WACQA-301: API test - Get cart
    • WACQA-302: API test - Update cart
    • WACQA-303: API test - Clear cart
  
  All 8 tests will be copied to clone.
```

## Error Handling

### No Tests Found

```
⚠️  Warning: No tests linked to WACQA-632
   
   The original execution is empty.
   
   Options:
   1. Clone anyway (create empty execution)
   2. Cancel
   
   > Choice: 1
   ✓ Will create clone without tests
```

### Xray API Unavailable

```
⚠️  Warning: Xray API not accessible
   Trying alternative method (JIRA issue links)...
   
   ✓ Found 5 tests using issue links
```

### Some Tests Invalid

```
⚠️  Warning: 2 tests could not be accessed
   
   Valid tests (3):
     ✓ WACQA-181: Recipe increment flow
     ✓ WACQA-182: Age verification...
     ✓ WACQA-184: Edit delivery flow
   
   Invalid tests (2):
     ✗ WACQA-183: Not found (deleted?)
     ✗ WACQA-999: Permission denied
   
   Proceed with 3 valid tests? (yes/no)
```

### Permission Denied

```
❌ Error: Cannot access tests in WACQA-632
   
   You need "View Tests" permission in the WACQA project.
   Contact your JIRA administrator.
```

### API Error

```
❌ Error: Failed to fetch tests from WACQA-632
   Status: 500 Internal Server Error
   
   Please try again later or contact support.
```

## Retry Logic

Implement retry for transient failures:

```
Attempt 1/3: Fetching tests... ⏳
❌ Network timeout

Attempt 2/3: Retrying in 2 seconds... ⏳
✓ Success - Found 5 tests
```

## Test Order Preservation

Maintain test order from original execution:

```javascript
function preserveTestOrder(tests) {
  // Tests are already ordered by Xray API response
  // Preserve this order for clone
  return tests.map((test, index) => ({
    ...test,
    order: index + 1
  }));
}
```

## Next Module

Pass extracted tests to `generation/test-copier.md` for linking to the cloned execution.
