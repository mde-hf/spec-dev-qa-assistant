# Test Folder Scanner

Scan the Xray Test Repository folder to discover RC test cases for the specified squad and platform.

## Purpose

Navigate to the correct Xray folder and retrieve all test case IDs that should be added to the RC Test Execution.

## Xray Folder Structure

Tests are organized in the Xray Test Repository:

```
Test Repository/
  └── CMA Alliance/
      └── [Squad Name]/
          ├── iOS RC Test Cases/
          │   ├── WACQA-XXX (Test)
          │   ├── WACQA-XXX (Test)
          │   └── ...
          └── Android RC Test Cases/
              ├── WACQA-XXX (Test)
              └── ...
```

## Implementation

### Step 1: Construct Folder Path

From validated inputs, construct the folder path:

```
folderPath = "Test Repository/CMA Alliance/" + squadName + "/" + platform + " RC Test Cases"
```

**Example:**
- Squad: Act, Platform: iOS → `Test Repository/CMA Alliance/Act/iOS RC Test Cases`

### Step 2: Access Xray Test Repository

**Using JIRA/Xray API:**

The folder scanner needs to query the Xray Test Repository through JIRA API.

**API Endpoint:**
```
GET https://hellofresh.atlassian.net/rest/raven/1.0/api/testrepository/folders/{folderId}/tests
```

**Alternative approach (recommended):**
Use Xray's folder path query to find tests by folder structure:

```bash
# Query tests in a specific folder path
curl -X GET \
  -H "Authorization: Basic [BASE64_CREDENTIALS]" \
  -H "Content-Type: application/json" \
  "https://hellofresh.atlassian.net/rest/raven/1.0/api/testrepository/folders/search?folderPath=Test%20Repository/CMA%20Alliance/Act/iOS%20RC%20Test%20Cases"
```

### Step 3: Extract Test IDs

From the API response, extract all test case IDs (WACQA-XXX format).

**Expected Response Structure:**
```json
{
  "tests": [
    {
      "id": "12345",
      "key": "WACQA-181",
      "summary": "[React Native]Recipe increment flow"
    },
    {
      "id": "12346",
      "key": "WACQA-182",
      "summary": "[React Native] Age verification during selection recipe preview"
    }
  ]
}
```

**Extract:** Store test keys as an array: `["WACQA-181", "WACQA-182", ...]`

### Step 4: Validate Test Discovery

**Success Criteria:**
- Folder exists in Xray
- At least 1 test found

**If folder not found:**
```
❌ Error: Folder not found in Xray Test Repository
   Path: Test Repository/CMA Alliance/Act/iOS RC Test Cases
   
   Possible reasons:
   - Squad name mismatch (check spelling/casing)
   - Platform folder doesn't exist for this squad
   - No RC tests created yet for this squad/platform
   
   Would you like to:
   1. Retry with different squad name
   2. Create Test Execution without tests
   3. Cancel
```

**If folder empty (0 tests):**
```
⚠️ Warning: No tests found in folder
   Path: Test Repository/CMA Alliance/Act/iOS RC Test Cases
   
   Would you like to:
   1. Create Test Execution anyway (tests can be added manually later)
   2. Cancel
```

### Step 5: Report Discovery

Display found tests to user:

```
✓ Located folder: Test Repository/CMA Alliance/Act/iOS RC Test Cases
✓ Found 5 RC tests:
  - WACQA-181: [React Native]Recipe increment flow
  - WACQA-182: [React Native] Age verification during selection...
  - WACQA-183: [React Native] Add on increment/decrement flow
  - WACQA-184: [React Native] Edit delivery flow
  - WACQA-185: [React Native][cart screen] Empty cart
```

## Output Data

Return discovered test information:

```json
{
  "folderPath": "Test Repository/CMA Alliance/Act/iOS RC Test Cases",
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

## JIRA API Authentication

**Required Credentials:**

The scanner needs JIRA API credentials. Check for:

1. **Environment Variables:**
   - `JIRA_API_TOKEN`
   - `JIRA_EMAIL`

2. **JIRA CLI Config:**
   - Check if `jira` CLI is configured
   - Use: `jira issue list --project WACQA --type Test`

3. **Prompt User:**
   If credentials not found:
   ```
   JIRA credentials not found.
   
   Please set:
     export JIRA_EMAIL="your-email@hellofresh.com"
     export JIRA_API_TOKEN="your-api-token"
   
   Or configure JIRA CLI: jira init
   ```

## Error Handling

| Error | Action |
|-------|--------|
| Folder not found | Prompt to verify squad name or create empty execution |
| API authentication failure | Request credentials from user |
| Network error | Retry with exponential backoff (3 attempts) |
| Empty folder | Warn but allow empty execution creation |

## Next Module

Pass discovered tests to `generation/execution-creator.md` for Test Execution creation.
