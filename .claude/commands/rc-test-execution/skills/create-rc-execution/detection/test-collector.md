# Test Collector

Collect and organize test case data from the scanned Xray folder.

## Purpose

Take the discovered test keys from the folder scanner and prepare them for linking to the Test Execution.

## Input

Receives from `test-folder-scanner.md`:

```json
{
  "testKeys": ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"],
  "testCount": 5,
  "tests": [
    {
      "key": "WACQA-181",
      "summary": "[React Native]Recipe increment flow"
    }
  ]
}
```

## Processing Steps

### Step 1: Validate Test Keys

**Validation:**
- Each test key must match format: `WACQA-[NUMBER]`
- All tests must exist and be of type "Test"
- Tests must be in "OPEN" status (not deleted/archived)

**Validation Query:**
```bash
# Verify test exists
jira issue view WACQA-181 --plain --columns type,status
```

**Expected Output:**
```
TYPE    STATUS
Test    Open
```

### Step 2: Filter Valid Tests

Remove any invalid tests from the list:
- Non-existent test keys
- Archived/deleted tests
- Wrong issue type (not "Test")

**Report filtering:**
```
✓ Validated 5 tests
✓ All tests are valid and active
```

Or if issues found:
```
⚠️ Filtered out 1 invalid test:
  - WACQA-999: Not found or archived
  
✓ 4 valid tests remain
```

### Step 3: Organize Test Data

Create a structured list for Test Execution linking:

```json
{
  "validTests": [
    {
      "key": "WACQA-181",
      "id": "12345",
      "summary": "[React Native]Recipe increment flow",
      "type": "Test",
      "status": "Open"
    }
  ],
  "testKeys": ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"],
  "totalCount": 5,
  "validCount": 5,
  "invalidCount": 0
}
```

### Step 4: Sort Tests

Sort tests by key number (ascending):
- WACQA-181
- WACQA-182
- WACQA-183
- ...

This ensures consistent ordering in the Test Execution.

## Output Format

Return collected and validated test data:

```json
{
  "tests": [
    {
      "key": "WACQA-181",
      "summary": "[React Native]Recipe increment flow"
    }
  ],
  "testKeys": ["WACQA-181", "WACQA-182", "WACQA-183", "WACQA-184", "WACQA-185"],
  "count": 5,
  "ready": true
}
```

## Error Handling

### No Valid Tests After Filtering

```
❌ Error: No valid tests remaining after validation
   
   All tests in folder are either:
   - Archived/deleted
   - Wrong issue type
   - Not accessible
   
   Cannot create Test Execution without tests.
```

### Partial Validation Failure

```
⚠️ Warning: Some tests could not be validated
   Valid: 4 tests
   Invalid: 1 test (WACQA-999)
   
   Proceed with 4 tests? (yes/no)
```

## Batch Processing

For folders with many tests (>20), process in batches:

```
Validating tests...
✓ Batch 1/3: 20 tests validated
✓ Batch 2/3: 20 tests validated
✓ Batch 3/3: 8 tests validated

Total: 48 valid tests
```

## Next Module

Pass collected test data to `generation/test-linker.md` for linking to Test Execution.
