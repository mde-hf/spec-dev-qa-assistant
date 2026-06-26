---
name: create-rc-execution
description: Create RC Test Execution ticket and auto-link tests from Xray folders
argument-hint: '[no arguments - interactive prompts]'
---

# RC Test Execution Creator

Automate weekly RC (Release Candidate) testing by creating Test Execution tickets in JIRA and automatically linking tests from Xray Test Repository folders.

**⚠️ Important:** This skill creates Test Execution tickets in the WACQA project with tests from squad-specific folders.

## Overview

This skill streamlines the weekly RC testing process by:
1. Collecting RC test requirements (squad, platform, build)
2. Scanning Xray Test Repository for matching tests
3. Creating a Test Execution ticket in WACQA
4. Linking all found tests to the execution

## Usage

```bash
# Interactive mode (recommended)
/create-rc-execution
```

## Workflow

### 0. Credentials Check (MANDATORY FIRST STEP)
See `shared/credentials-manager.md` for:
- Check for existing JIRA/Xray credentials
- Prompt user for credentials if not found
- Validate credentials with JIRA API
- Verify WACQA project access
- Verify Xray plugin availability
- Offer to save credentials for future use

**This step runs automatically before any other operations.**

### 1. Input Collection
See `input/requirement-collector.md` for:
- **Squad name** - Ask user for squad name (e.g., Cart, Act, Inspire)
- **Platform** - iOS or Android
- **Build number** - RC build version (e.g., 23.12, 23.15)
- Input validation and confirmation

### 2. Test Discovery
See `detection/test-folder-scanner.md` for:
- Navigate to Xray Test Repository
- Locate folder: `Test Repository/CMA Alliance/[Squad]/[Platform] RC Test Cases/`
- Scan for all test cases in the folder
- Validate tests exist and are accessible

### 3. Test Execution Creation
See `generation/execution-creator.md` for:
- Create Test Execution in WACQA project
- Set title format: `RC [BUILD] - [SQUAD] - [PLATFORM]`
  - Example: `RC 23.15 - Act - iOS`
- Set appropriate description and metadata

### 4. Test Linking
See `generation/test-linker.md` for:
- Link all discovered tests to the Test Execution
- Use Xray API to add tests
- Verify all tests are properly linked

### 5. Output Report
See `output/completion-reporter.md` for:
- Display created Test Execution URL
- List all linked tests with IDs
- Show test count and execution status
- Provide next steps for manual execution

## Folder Structure

Tests are organized in Xray Test Repository:

```
Test Repository/
  └── CMA Alliance/
      ├── Cart/
      │   ├── iOS RC Test Cases/
      │   └── Android RC Test Cases/
      ├── Act/
      │   ├── iOS RC Test Cases/
      │   └── Android RC Test Cases/
      ├── Inspire/
      │   ├── iOS RC Test Cases/
      │   └── Android RC Test Cases/
      └── [Other Squads]/
          ├── iOS RC Test Cases/
          └── Android RC Test Cases/
```

## Test Execution Format

**Title**: `RC [BUILD] - [SQUAD] - [PLATFORM]`
- Example: `RC 23.12 - Cart - iOS`

**Project**: WACQA (all Test Executions created here)

**Issue Type**: Test Execution

**Description**: Auto-generated with build and squad info

## Required JIRA/Xray Access

This skill requires:
- JIRA REST API access
- Xray API access (for test linking)
- Permissions to create Test Execution in WACQA project
- Read access to Xray Test Repository

## Example Interaction

```bash
/create-rc-execution

> Squad name? Act
> Platform (iOS/Android)? iOS
> Build number? 23.15

✓ Located folder: Test Repository/CMA Alliance/Act/iOS RC Test Cases/
✓ Found 8 RC tests: WACQA-201, WACQA-202, WACQA-203, ...
✓ Created Test Execution: WACQA-650 "RC 23.15 - Act - iOS"
✓ Linked 8 tests to execution

📋 Test Execution created: https://hellofresh.atlassian.net/browse/WACQA-650
Tests linked: 8 total
Status: TO DO (ready for execution)
```

## Modules

### Input
- `input/requirement-collector.md` - Collect squad, platform, build from user
- `input/input-validator.md` - Validate and confirm inputs

### Detection
- `detection/test-folder-scanner.md` - Scan Xray folders for tests
- `detection/test-collector.md` - Extract test IDs from folder

### Generation
- `generation/execution-creator.md` - Create JIRA Test Execution ticket
- `generation/test-linker.md` - Link tests to execution via Xray API
- `generation/ticket-formatter.md` - Format title and description

### Output
- `output/completion-reporter.md` - Display creation summary

## Error Handling

The skill handles common errors:
- Squad folder not found → Prompt user to verify squad name
- No tests in folder → Report empty folder and ask to proceed without tests
- JIRA API errors → Display error and suggest manual creation
- Test linking failures → Report which tests failed to link

## Notes

- All Test Executions are created in the **WACQA project** regardless of squad
- Squad name is derived from user input and must match Xray folder structure
- Platform folder format: `[Platform] RC Test Cases` (e.g., "iOS RC Test Cases")
- Tests are linked in "TO DO" status by default
- Users can modify the Test Execution after creation if needed

## Dependencies

This skill integrates with:
- JIRA REST API - for Test Execution creation
- Xray REST API - for test linking
- Xray Test Repository - for test discovery
