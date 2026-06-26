# Ticket Input

Collect the Test Execution ticket ID to clone from the user.

## Purpose

Accept and validate the original Test Execution ticket that will be cloned for the next RC cycle.

## Implementation

### Step 1: Check for Argument

Check if ticket ID was provided as argument:

```bash
# User called: /clone-rc-execution WACQA-632
# Ticket ID: WACQA-632 (from argument)
```

If provided, skip to Step 3 (validation).

### Step 2: Prompt for Ticket ID

If no argument provided, prompt user:

```
Enter Test Execution ticket to clone (e.g., WACQA-632):
```

**Input validation:**
- Must not be empty
- Should match format: `WACQA-[NUMBER]` or `[PROJECT]-[NUMBER]`
- Accept with or without project key

**Examples:**
- ✅ `WACQA-632`
- ✅ `632` (will prepend WACQA)
- ✅ `wacqa-632` (will uppercase)

**Normalization:**
```
User input: "632"        → "WACQA-632"
User input: "wacqa-632"  → "WACQA-632"
User input: "WACQA-632"  → "WACQA-632"
```

### Step 3: Validate Ticket Exists

Query JIRA to verify ticket exists:

```bash
# Using JIRA CLI
jira issue view WACQA-632 --plain

# Using JIRA REST API
curl -X GET \
  -H "Authorization: Basic [BASE64_CREDENTIALS]" \
  "https://hellofresh.atlassian.net/rest/api/2/issue/WACQA-632"
```

**Expected response:**
```json
{
  "key": "WACQA-632",
  "fields": {
    "summary": "RC 23.12 - Cart - iOS",
    "issuetype": {
      "name": "Test Execution"
    },
    "status": {
      "name": "Done"
    }
  }
}
```

### Step 4: Verify Issue Type

**CRITICAL:** Confirm the ticket is a Test Execution:

```
Issue Type: "Test Execution" ✓
```

**If not a Test Execution:**
```
❌ Error: WACQA-100 is not a Test Execution
   Issue Type: Story
   
   This skill only clones Test Execution tickets.
   Please provide a Test Execution ticket key.
   
   Tip: Look for tickets with type "Test Execution" in WACQA project.
```

### Step 5: Display Original Ticket Info

Show user what will be cloned:

```
✓ Found Test Execution to clone:
  
  Ticket:       WACQA-632
  Title:        RC 23.12 - Cart - iOS
  Project:      WACQA
  Status:       Done
  Created:      2026-06-19
  
  Preview: https://hellofresh.atlassian.net/browse/WACQA-632
```

### Step 6: Confirmation

Ask user to confirm before proceeding:

```
Clone this Test Execution? (yes/no)
```

If "no", exit gracefully.

## Output Data

Return validated ticket information:

```json
{
  "ticketKey": "WACQA-632",
  "ticketId": "54321",
  "ticketUrl": "https://hellofresh.atlassian.net/browse/WACQA-632",
  "summary": "RC 23.12 - Cart - iOS",
  "issueType": "Test Execution",
  "project": "WACQA",
  "status": "Done",
  "confirmed": true
}
```

## Error Handling

### Ticket Not Found

```
❌ Error: Ticket WACQA-999 not found
   
   Possible reasons:
   - Ticket doesn't exist
   - You don't have permission to view it
   - Ticket has been deleted
   
   Please verify the ticket key and try again.
```

### Permission Denied

```
❌ Error: Permission denied to view WACQA-632
   
   You need "Browse Projects" permission for the WACQA project.
   Contact your JIRA administrator.
```

### Invalid Format

```
❌ Error: Invalid ticket format: "hello-world"
   
   Expected format: WACQA-[NUMBER] (e.g., WACQA-632)
   or just the number (e.g., 632)
```

### API Connection Error

```
❌ Error: Cannot connect to JIRA
   
   Please check:
   - Your internet connection
   - JIRA credentials are configured
   - JIRA API is accessible
   
   Configure credentials:
     export JIRA_EMAIL="your-email@hellofresh.com"
     export JIRA_API_TOKEN="your-api-token"
```

## Examples

### Example 1: With Argument
```bash
/clone-rc-execution WACQA-632

✓ Found Test Execution: WACQA-632 "RC 23.12 - Cart - iOS"
Clone this ticket? yes
✓ Confirmed
```

### Example 2: Interactive
```bash
/clone-rc-execution

> Enter ticket to clone: 632

✓ Found Test Execution: WACQA-632 "RC 23.12 - Cart - iOS"
Clone this ticket? yes
✓ Confirmed
```

### Example 3: Wrong Type
```bash
/clone-rc-execution WACQA-100

❌ Error: WACQA-100 is not a Test Execution (type: Story)
Please provide a Test Execution ticket.
```

## Next Module

Pass validated ticket data to `detection/metadata-parser.md` and `detection/test-extractor.md`.
