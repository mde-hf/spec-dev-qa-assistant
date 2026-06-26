# Requirement Collector

Collect RC test execution requirements from the user through interactive prompts.

## Purpose

Gather the three required pieces of information to create an RC Test Execution:
1. Squad name
2. Platform (iOS/Android)
3. Build number

## Implementation

### Step 1: Collect Squad Name

Prompt the user for the squad name:

```
Squad name? (e.g., Cart, Act, Inspire, Client Platform)
```

**Validation:**
- Must be non-empty
- Should match existing squad folders in Xray
- Common squads: Cart, Act, Inspire, Client Platform, Consumer Acceleration, Share Squad, Missions, Rewards, Customer Profile, Menu Discovery, Merchandising & Shopping Guidance, Recipe Engagement

**Storage:** Store as `squadName` (preserve exact casing from user input)

### Step 2: Collect Platform

Prompt the user for platform:

```
Platform? (iOS/Android)
```

**Validation:**
- Must be exactly "iOS" or "Android" (case-sensitive)
- If user provides lowercase, convert to proper case: "ios" → "iOS", "android" → "Android"

**Storage:** Store as `platform` with proper casing

### Step 3: Collect Build Number

Prompt the user for RC build number:

```
Build number? (e.g., 23.12, 23.15)
```

**Validation:**
- Must be non-empty
- Typically format: `XX.XX` (e.g., 23.12, 24.01)
- Accept any format user provides (no strict validation)

**Storage:** Store as `buildNumber` (string)

### Step 4: Confirmation

Display collected information and ask for confirmation:

```
Creating RC Test Execution with:
  Squad: Act
  Platform: iOS
  Build: 23.15
  Title: RC 23.15 - Act - iOS
  
Proceed? (yes/no)
```

If user says "no", restart collection from Step 1.

## Output

Store the collected requirements in a structured format:

```json
{
  "squadName": "Act",
  "platform": "iOS",
  "buildNumber": "23.15",
  "title": "RC 23.15 - Act - iOS",
  "folderPath": "Test Repository/CMA Alliance/Act/iOS RC Test Cases"
}
```

## Derived Values

From the collected inputs, derive:

1. **Test Execution Title**
   - Format: `RC [BUILD] - [SQUAD] - [PLATFORM]`
   - Example: `RC 23.15 - Act - iOS`

2. **Xray Folder Path**
   - Format: `Test Repository/CMA Alliance/[SQUAD]/[PLATFORM] RC Test Cases`
   - Example: `Test Repository/CMA Alliance/Act/iOS RC Test Cases`

## Error Handling

- If user provides empty input, re-prompt
- If platform is not iOS/Android, show error and re-prompt
- If user cancels (Ctrl+C), exit gracefully

## Next Module

Pass the collected requirements to `detection/test-folder-scanner.md`
