# Update Collector

Collect new build number and any metadata changes for the cloned Test Execution.

## Purpose

Gather the updated information (build number, optional metadata changes) that will be used in the cloned Test Execution.

## Implementation

### Step 1: Display Extracted Metadata

Show the user what was extracted from the original ticket:

```
Extracted from WACQA-632:
  
  Squad:     Cart
  Platform:  iOS
  Old Build: 23.12
  
  Labels:    rc-testing, ios
  Tests:     5 linked
```

### Step 2: Collect New Build Number

**REQUIRED:** Ask for the new build number:

```
New build number? (current: 23.12)
```

**Validation:**
- Must not be empty
- Must be different from old build (warn if same)
- Accept any format (23.15, 24.01, etc.)

**If same as old build:**
```
⚠️  Warning: New build (23.12) is same as original (23.12)
   Are you sure? (yes/no)
```

**Storage:** Store as `newBuildNumber`

### Step 3: Ask About Squad Change (Optional)

Prompt if squad should be changed:

```
Change squad? (current: Cart) [press Enter to keep]
```

**Options:**
- User presses Enter → Keep "Cart"
- User enters new squad → Use new squad (e.g., "Act")

**Storage:** Store as `newSquadName` (or keep original)

### Step 4: Ask About Platform Change (Optional)

Prompt if platform should be changed:

```
Change platform? (current: iOS) [press Enter to keep]
```

**Options:**
- User presses Enter → Keep "iOS"
- User enters "Android" → Change to Android
- User enters "iOS" → Keep iOS

**Validation:**
- Must be "iOS" or "Android" if changed
- Case-insensitive input, normalize to proper case

**Storage:** Store as `newPlatform` (or keep original)

### Step 5: Preview New Title

Show what the cloned ticket will look like:

```
Preview of cloned Test Execution:
  
  Original:  RC 23.12 - Cart - iOS
  New:       RC 23.15 - Cart - iOS
  
  Changes:
    • Build: 23.12 → 23.15
    • Squad: Cart (no change)
    • Platform: iOS (no change)
```

Or if changes were made:

```
Preview of cloned Test Execution:
  
  Original:  RC 23.12 - Cart - iOS
  New:       RC 23.15 - Act - Android
  
  Changes:
    • Build: 23.12 → 23.15
    • Squad: Cart → Act
    • Platform: iOS → Android
```

### Step 6: Final Confirmation

Ask user to confirm the clone operation:

```
Proceed with cloning? (yes/no)
```

**Display what will happen:**
```
Will create:
  ✓ New Test Execution: RC 23.15 - Cart - iOS
  ✓ Copy 5 tests from WACQA-632
  ✓ Copy all labels and details
  
Proceed? yes
```

If "no", allow user to:
1. Change build number again
2. Change other metadata
3. Cancel completely

### Step 7: Optional Notes/Description

Optionally ask if user wants to add notes:

```
Add notes to cloned execution? (optional, press Enter to skip)
```

If user provides text:
```
> Notes: Testing new payment flow

✓ Will add to description
```

## Output Data

Return all collected updates:

```json
{
  "original": {
    "ticketKey": "WACQA-632",
    "title": "RC 23.12 - Cart - iOS",
    "squad": "Cart",
    "platform": "iOS",
    "build": "23.12"
  },
  "updates": {
    "newBuild": "23.15",
    "newSquad": "Cart",
    "newPlatform": "iOS",
    "squadChanged": false,
    "platformChanged": false,
    "notes": ""
  },
  "newTitle": "RC 23.15 - Cart - iOS",
  "confirmed": true
}
```

## Smart Defaults

### Default Build Increment

Optionally, suggest a default build based on patterns:

```
Current build: 23.12
Suggested: 23.13 (next increment)

New build number? [23.13]
```

User can accept default (press Enter) or provide custom build.

### Platform Switch Detection

If user is cloning iOS to Android (or vice versa):

```
⚠️  Note: Switching platform from iOS to Android
   
   This will:
   ✓ Update title to "... - Android"
   ✓ Change "ios" label to "android"
   ✗ NOT change the linked tests (tests remain the same)
   
   If you need different tests for Android, create a new execution instead.
   
   Continue with platform switch? (yes/no)
```

## Advanced Options

### Week/Sprint Identifier

Optionally collect week or sprint info:

```
Add week/sprint identifier? (optional)
> Week 46

✓ Will append to title: "RC 23.15 - Cart - iOS - Week 46"
```

### Custom Description

```
Customize description? (yes/no)
> yes

Enter custom description (or press Enter for default):
> This is a special RC for the holiday release

✓ Will use custom description
```

## Validation

### Build Number

```javascript
function validateBuild(newBuild, oldBuild) {
  if (!newBuild || newBuild.trim() === "") {
    return { valid: false, error: "Build number cannot be empty" };
  }
  
  if (newBuild === oldBuild) {
    return { valid: true, warning: "Build number unchanged" };
  }
  
  return { valid: true };
}
```

### Squad Name

```javascript
function validateSquad(squad) {
  const knownSquads = ["Cart", "Act", "Inspire", "Client Platform", ...];
  
  if (!squad || squad.trim() === "") {
    return { valid: false, error: "Squad name cannot be empty" };
  }
  
  if (!knownSquads.includes(squad)) {
    return { 
      valid: true, 
      warning: `Squad "${squad}" not in known list. Proceed anyway?` 
    };
  }
  
  return { valid: true };
}
```

### Platform

```javascript
function validatePlatform(platform) {
  const normalized = platform.charAt(0).toUpperCase() + platform.slice(1).toLowerCase();
  
  if (normalized !== "iOS" && normalized !== "Android") {
    return { 
      valid: false, 
      error: "Platform must be iOS or Android" 
    };
  }
  
  return { valid: true, normalized };
}
```

## Examples

### Example 1: Simple Build Update

```bash
Extracted from WACQA-632:
  Squad:     Cart
  Platform:  iOS
  Old Build: 23.12

> New build number? 23.15

✓ Preview: RC 23.15 - Cart - iOS
> Proceed? yes
✓ Confirmed
```

### Example 2: Platform Switch

```bash
Extracted from WACQA-632:
  Squad:     Cart
  Platform:  iOS
  Old Build: 23.12

> New build number? 23.15
> Change platform? Android

⚠️  Switching iOS → Android
   Tests will remain the same (from iOS folder)
   Continue? yes

✓ Preview: RC 23.15 - Cart - Android
> Proceed? yes
✓ Confirmed
```

### Example 3: Full Customization

```bash
Extracted from WACQA-632:
  Squad:     Cart
  Platform:  iOS
  Old Build: 23.12

> New build number? 23.15
> Change squad? Act
> Change platform? Android
> Add notes? Testing cross-platform flows

✓ Preview: RC 23.15 - Act - Android
  Changes: Build, Squad, Platform
  Notes: Testing cross-platform flows
  
> Proceed? yes
✓ Confirmed
```

## Error Handling

### Empty Build Number

```
❌ Error: Build number cannot be empty
> New build number? [required]
```

### Invalid Platform

```
❌ Error: Platform must be iOS or Android
   You entered: "iphone"
> Change platform? iOS
✓ Valid
```

### User Cancels

```
> Proceed? no

Clone cancelled by user.
Original ticket: WACQA-632 (not modified)
```

## Next Module

Pass collected updates to `generation/execution-cloner.md` for ticket creation.
