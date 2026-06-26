# Input Validator

Validate collected inputs and verify they match expected Xray folder structure.

## Purpose

Ensure the collected squad name, platform, and build number are valid before proceeding with Test Execution creation.

## Validation Rules

### Squad Name Validation

**Known Squads (from Xray):**
- Cart
- Act
- Inspire
- Client Platform
- Consumer Acceleration
- Share Squad
- Missions
- Rewards
- Customer Profile
- Menu Discovery
- Merchandising & Shopping Guidance
- Recipe Engagement
- Reactivations
- On-boarding
- Cross Selling and Subscription Flexibility

**Validation:**
- Check if squad name matches one of the known squads (case-insensitive)
- If not in the list, warn user: "⚠️ Squad '[SQUAD]' not found in common list. Proceed anyway? (yes/no)"
- Allow user to correct or proceed

### Platform Validation

**Valid Platforms:**
- iOS
- Android

**Validation:**
- Must be exactly one of these (case-sensitive after normalization)
- Normalize user input: "ios" → "iOS", "android" → "Android"

### Build Number Validation

**Format:**
- Typically: `XX.XX` (e.g., 23.12, 23.15, 24.01)
- Accept any non-empty string

**Validation:**
- Must not be empty
- No strict format enforcement (teams may use different conventions)

## Folder Path Construction

Construct the expected Xray folder path:

```
Test Repository/CMA Alliance/[SQUAD]/[PLATFORM] RC Test Cases
```

**Examples:**
- Squad=Cart, Platform=iOS → `Test Repository/CMA Alliance/Cart/iOS RC Test Cases`
- Squad=Act, Platform=Android → `Test Repository/CMA Alliance/Act/Android RC Test Cases`

## Title Construction

Construct the Test Execution title:

```
RC [BUILD] - [SQUAD] - [PLATFORM]
```

**Examples:**
- Build=23.15, Squad=Act, Platform=iOS → `RC 23.15 - Act - iOS`
- Build=23.12, Squad=Cart, Platform=Android → `RC 23.12 - Cart - Android`

## Validation Output

Return validated and normalized data:

```json
{
  "squadName": "Act",
  "platform": "iOS",
  "buildNumber": "23.15",
  "title": "RC 23.15 - Act - iOS",
  "folderPath": "Test Repository/CMA Alliance/Act/iOS RC Test Cases",
  "project": "WACQA",
  "issueType": "Test Execution"
}
```

## Error Messages

### Invalid Squad
```
❌ Squad name cannot be empty. Please provide a squad name.
```

### Invalid Platform
```
❌ Platform must be either 'iOS' or 'Android'. You entered: 'IOS'
Did you mean: iOS? (yes/no)
```

### Invalid Build
```
❌ Build number cannot be empty. Please provide a build number (e.g., 23.12).
```

## Next Module

Pass validated data to `detection/test-folder-scanner.md` for test discovery.
