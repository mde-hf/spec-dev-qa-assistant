---
name: clone-rc-execution
description: Clone an existing RC Test Execution for the next testing cycle
argument-hint: '[TICKET-KEY] or interactive prompts'
---

# RC Test Execution Cloner

Clone a previous RC Test Execution to create a new one for the next testing cycle, preserving all test cases and updating metadata.

## Overview

This skill automates the weekly RC test execution cloning process by:
1. Fetching an existing Test Execution
2. Extracting all linked tests
3. Collecting new build/cycle information
4. Creating a new Test Execution with updated metadata
5. Linking all the same tests to the new execution

## Usage

```bash
# With ticket key argument
/clone-rc-execution WACQA-632

# Interactive mode (will prompt for ticket key)
/clone-rc-execution
```

## Workflow

### 0. Credentials Check (✅ IMPLEMENTED)
See `shared/credentials-manager.md` for:
- Check for existing JIRA/Xray credentials (env vars or JIRA CLI)
- Prompt user for credentials if not found
- Validate credentials with JIRA API
- Verify WACQA project access
- Verify Xray plugin availability
- Offer to save credentials for future use

**This step runs automatically before any other operations.**

### 1. Input Collection (✅ IMPLEMENTED)
See `input/ticket-input.md` for:
- Accept ticket key as argument or prompt user
- Validate ticket exists and is a Test Execution
- Fetch ticket details from JIRA
- Confirm with user before proceeding

### 2. Metadata Extraction (✅ IMPLEMENTED)
See `detection/metadata-parser.md` for:
- Extract squad, platform, and old build from title
- Parse title format: `RC [OLD_BUILD] - [SQUAD] - [PLATFORM]`
- Extract labels, components, description
- Extract any custom field values
- Handle non-standard formats gracefully

### 3. Test Extraction (✅ IMPLEMENTED)
See `detection/test-extractor.md` for:
- Retrieve all tests linked to the original execution via Xray API
- Extract test keys, summaries, and metadata
- Validate tests are still accessible
- Preserve test order from original

### 4. New Metadata Collection (✅ IMPLEMENTED)
See `input/update-collector.md` for:
- Display extracted metadata (squad, platform, old build)
- Prompt for new build number (required)
- Optionally prompt for squad/platform changes
- Preview new title and changes
- Confirm cloning operation

### 5. Clone Execution (✅ IMPLEMENTED)
See `generation/execution-cloner.md` for:
- Create new Test Execution with updated title
- Set title: `RC [NEW_BUILD] - [SQUAD] - [PLATFORM]`
- Update description with new build info and clone reference
- Copy and update labels (platform, build tags)
- Copy components
- Update custom fields
- Preserve description structure

### 6. Copy Tests (✅ IMPLEMENTED)
See `generation/test-copier.md` for:
- Link all tests from original execution to new one
- Use Xray bulk API for efficiency
- Maintain same test order
- Handle batch processing for large test counts
- Retry failed links individually
- Verify all tests copied successfully

### 7. Output Report (✅ IMPLEMENTED)
See `output/clone-reporter.md` for:
- Display comprehensive cloning summary
- Show original and new execution details
- List copied tests (with smart formatting)
- Display changes made (build, squad, platform)
- Show statistics and timeline
- Provide next steps and quick commands

## Example Interaction

### With Argument

```bash
/clone-rc-execution WACQA-632

✓ Fetched WACQA-632: RC 23.12 - Cart - iOS
✓ Found 5 linked tests
✓ Detected: Squad=Cart, Platform=iOS, Build=23.12

> New build number? 23.15

✓ Created cloned execution: WACQA-650 "RC 23.15 - Cart - iOS"
✓ Copied 5 tests from WACQA-632

📋 Cloned execution: https://hellofresh.atlassian.net/browse/WACQA-650
```

### Interactive Mode

```bash
/clone-rc-execution

> Enter Test Execution ticket to clone: WACQA-632

✓ Fetched WACQA-632: RC 23.12 - Cart - iOS
✓ Found 5 linked tests

Extracted Information:
  Squad:     Cart
  Platform:  iOS
  Old Build: 23.12

> New build number? 23.15
> Keep same squad (Cart)? yes
> Keep same platform (iOS)? yes

✓ Creating clone with:
  Title: RC 23.15 - Cart - iOS
  Tests: 5 from WACQA-632

✓ Created: WACQA-650
✓ Linked 5/5 tests

📋 Cloned execution: https://hellofresh.atlassian.net/browse/WACQA-650
```

## Title Parsing

The cloner extracts metadata from the original title:

```
RC 23.12 - Cart - iOS
↓
Build:    23.12
Squad:    Cart
Platform: iOS
```

Handles various formats:
- `RC 23.12 - Cart - iOS` ✓
- `RC 23.15 - Act - Android` ✓
- `RC 24.01 - Client Platform - iOS` ✓

## Cloning Behavior

### Preserved Fields
- Squad name
- Platform
- All linked tests
- Labels (rc-testing, platform)
- Components
- Project (WACQA)

### Updated Fields
- Build number
- Title (with new build)
- Description (with new build and date)
- Status (reset to TO DO)
- Execution date (new)

### Not Copied
- Test execution results/status
- Comments
- Attachments
- Execution history

## Modules

### Input
- `input/ticket-input.md` - Accept and validate ticket key
- `input/update-collector.md` - Collect new build and metadata

### Detection
- `detection/metadata-parser.md` - Parse squad/platform/build from title
- `detection/test-extractor.md` - Extract linked tests from original

### Generation
- `generation/execution-cloner.md` - Create new Test Execution
- `generation/test-copier.md` - Copy tests to new execution

### Output
- `output/clone-reporter.md` - Display cloning summary

## Error Handling

### Ticket Not Found
```
❌ Error: Ticket WACQA-999 not found
   
   Please verify:
   - Ticket key is correct
   - You have permission to view the ticket
   - Ticket hasn't been deleted
```

### Not a Test Execution
```
❌ Error: WACQA-100 is not a Test Execution
   Issue Type: Story
   
   This skill only clones Test Execution tickets.
   Please provide a Test Execution ticket key.
```

### No Tests Found
```
⚠️  Warning: WACQA-632 has no linked tests
   
   The original execution is empty. Clone anyway? (yes/no)
```

### Title Parse Failure
```
⚠️  Warning: Could not parse build number from title
   Original title: "Custom RC Test Execution"
   
   Please enter metadata manually:
   > Squad name? 
   > Platform? 
   > Build number?
```

## Use Cases

### Weekly RC Testing
```bash
# Week 1: Create execution
/create-rc-execution
> Squad: Cart
> Platform: iOS
> Build: 23.12
Created: WACQA-632

# Week 2: Clone for new build
/clone-rc-execution WACQA-632
> New build: 23.15
Created: WACQA-650
```

### Platform Variants
```bash
# Clone iOS execution for Android
/clone-rc-execution WACQA-650
> New build: 23.15
> Keep platform (iOS)? no
> New platform: Android
Created: WACQA-651
```

## Benefits

✅ **Time Saving:** No manual test selection
✅ **Consistency:** Same tests every week
✅ **Accuracy:** No risk of missing tests
✅ **Traceability:** Link to previous execution
✅ **Efficiency:** 30 seconds vs 5+ minutes manual

## Dependencies

Requires:
- JIRA REST API access
- Xray API access
- Permissions to view original execution
- Permissions to create new executions in WACQA
