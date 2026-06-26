# Metadata Parser

Parse squad name, platform, and build number from the original Test Execution ticket title and fields.

## Purpose

Extract all relevant metadata from the original ticket that will be preserved or updated in the clone.

## Input Data

Receives from `ticket-input.md`:

```json
{
  "ticketKey": "WACQA-632",
  "summary": "RC 23.12 - Cart - iOS",
  "fields": {
    "description": "...",
    "labels": ["rc-testing", "ios"],
    "components": [{"name": "Cart"}]
  }
}
```

## Title Parsing

### Standard Format

Parse title following the format: `RC [BUILD] - [SQUAD] - [PLATFORM]`

**Regex Pattern:**
```regex
^RC\s+([0-9.]+)\s*-\s*(.+?)\s*-\s*(iOS|Android)\s*$
```

**Parsing Logic:**
```javascript
function parseTitle(title) {
  // Standard format: RC 23.12 - Cart - iOS
  const match = title.match(/^RC\s+([0-9.]+)\s*-\s*(.+?)\s*-\s*(iOS|Android)\s*$/i);
  
  if (match) {
    return {
      build: match[1],      // "23.12"
      squad: match[2].trim(), // "Cart"
      platform: match[3]    // "iOS"
    };
  }
  
  return null; // Parse failed
}
```

**Examples:**

| Original Title | Build | Squad | Platform |
|----------------|-------|-------|----------|
| `RC 23.12 - Cart - iOS` | 23.12 | Cart | iOS |
| `RC 23.15 - Act - Android` | 23.15 | Act | Android |
| `RC 24.01 - Client Platform - iOS` | 24.01 | Client Platform | iOS |
| `RC 23.12 - Inspire - iOS` | 23.12 | Inspire | iOS |

### Flexible Parsing

Handle variations in title format:

```javascript
function parseFlexible(title) {
  // Try standard format first
  let result = parseTitle(title);
  if (result) return result;
  
  // Try with extra spaces
  const match2 = title.match(/RC\s*(\S+)\s*-\s*(.+?)\s*-\s*(iOS|Android)/i);
  if (match2) {
    return {
      build: match2[1],
      squad: match2[2].trim(),
      platform: match2[3]
    };
  }
  
  // Try with week/sprint suffix
  const match3 = title.match(/RC\s+([0-9.]+)\s*-\s*(.+?)\s*-\s*(iOS|Android)\s*-\s*Week\s+\d+/i);
  if (match3) {
    return {
      build: match3[1],
      squad: match3[2].trim(),
      platform: match3[3]
    };
  }
  
  return null; // Could not parse
}
```

### Parse Failure Handling

If title doesn't match expected format:

```
⚠️  Warning: Could not auto-parse title format
   Original title: "Custom RC Test for Cart"
   
   Please provide metadata manually:
```

Then prompt user for:
- Squad name
- Platform
- Build number

## Field Extraction

### Labels

Extract all labels from the ticket:

```json
{
  "labels": ["rc-testing", "ios", "squad-cart", "build-23.12"]
}
```

**Categorize labels:**
- Platform labels: `ios`, `android`
- Squad labels: `squad-cart`, `squad-act`
- Build labels: `build-23.12`
- General labels: `rc-testing`, `regression`

**Storage:**
```json
{
  "allLabels": ["rc-testing", "ios", "squad-cart"],
  "platformLabel": "ios",
  "squadLabel": "squad-cart",
  "otherLabels": ["rc-testing"]
}
```

### Components

Extract component information:

```json
{
  "components": [
    {"name": "Cart", "id": "12345"}
  ]
}
```

**Storage:**
```json
{
  "components": ["Cart"],
  "componentIds": ["12345"]
}
```

### Description

Extract the full description (will be copied to clone):

```
RC Test Execution for build 23.12

**Squad:** Cart
**Platform:** iOS
**Build Number:** 23.12
**Test Count:** 5 tests
...
```

**Parse structured data from description if available:**
```javascript
function parseDescription(description) {
  const buildMatch = description.match(/\*\*Build Number:\*\*\s*([0-9.]+)/);
  const squadMatch = description.match(/\*\*Squad:\*\*\s*(.+)/);
  const platformMatch = description.match(/\*\*Platform:\*\*\s*(iOS|Android)/);
  
  return {
    build: buildMatch ? buildMatch[1] : null,
    squad: squadMatch ? squadMatch[1].trim() : null,
    platform: platformMatch ? platformMatch[1] : null
  };
}
```

### Custom Fields

Extract custom field values (if any):

```json
{
  "customfield_10050": "23.12",  // Build number field
  "customfield_10051": "Cart",   // Squad field
  "customfield_10052": "iOS"     // Platform field
}
```

**Storage:**
```json
{
  "customFields": {
    "buildNumber": "23.12",
    "squad": "Cart",
    "platform": "iOS"
  }
}
```

### Status and Workflow

Extract status information:

```json
{
  "status": {
    "name": "Done",
    "id": "10001"
  }
}
```

**Note:** Clone will reset status to "TO DO" or initial status.

### Dates

Extract creation and update dates:

```json
{
  "created": "2026-06-19T10:30:00.000+0000",
  "updated": "2026-06-20T14:45:00.000+0000"
}
```

**Used for:** Reference in clone description (e.g., "Cloned from WACQA-632 created on 2026-06-19")

## Metadata Reconciliation

Combine data from multiple sources (priority order):

1. **Title parsing** (highest priority)
2. **Custom fields**
3. **Description parsing**
4. **Labels** (lowest priority)

**Example reconciliation:**
```javascript
function reconcileMetadata(titleData, customFields, descriptionData, labels) {
  return {
    build: titleData?.build || customFields?.build || descriptionData?.build,
    squad: titleData?.squad || customFields?.squad || descriptionData?.squad,
    platform: titleData?.platform || customFields?.platform || labels?.platform
  };
}
```

## Output Data

Return complete parsed metadata:

```json
{
  "parsed": {
    "build": "23.12",
    "squad": "Cart",
    "platform": "iOS"
  },
  "title": "RC 23.12 - Cart - iOS",
  "labels": {
    "all": ["rc-testing", "ios"],
    "platform": "ios",
    "other": ["rc-testing"]
  },
  "components": ["Cart"],
  "description": "[Full description text]",
  "customFields": {
    "buildNumber": "23.12"
  },
  "status": "Done",
  "created": "2026-06-19T10:30:00.000+0000",
  "parseSuccess": true,
  "parseMethod": "title"
}
```

## Display to User

Show extracted metadata clearly:

```
✓ Extracted metadata from WACQA-632:
  
  Title:     RC 23.12 - Cart - iOS
  
  Build:     23.12
  Squad:     Cart
  Platform:  iOS
  
  Labels:    rc-testing, ios
  Component: Cart
  Status:    Done
  Created:   2026-06-19
  
  Parse method: Title (standard format)
```

If parse failed or uncertain:

```
⚠️  Metadata extraction incomplete:
  
  Title:     Custom RC Test Execution
  
  Build:     23.12 (from custom field)
  Squad:     Cart (from description)
  Platform:  iOS (from label)
  
  Parse method: Mixed sources
  
  Please verify this information is correct.
```

## Error Handling

### Complete Parse Failure

```
❌ Error: Could not parse metadata from WACQA-632
   Title: "Custom Test Execution 2026"
   
   This ticket doesn't follow the standard RC format.
   
   Please provide metadata manually:
   > Squad name? Cart
   > Platform? iOS
   > Build number? 23.12
   
   ✓ Manual metadata collected
```

### Ambiguous Data

```
⚠️  Warning: Conflicting metadata detected
   
   Title says:     Build 23.12, Squad Cart
   Custom field:   Build 23.11, Squad Cart
   
   Which to use?
   1. Title (23.12)       [Recommended]
   2. Custom field (23.11)
   3. Enter manually
   
   > Choice: 1
   ✓ Using title metadata
```

### Missing Platform

```
⚠️  Warning: Platform not detected in title
   Title: "RC 23.12 - Cart"
   
   > Platform? iOS
   ✓ Platform set to iOS
```

## Validation

Validate extracted metadata:

```javascript
function validateParsed(metadata) {
  const errors = [];
  const warnings = [];
  
  if (!metadata.build) {
    errors.push("Build number not found");
  }
  
  if (!metadata.squad) {
    errors.push("Squad name not found");
  }
  
  if (!metadata.platform || !["iOS", "Android"].includes(metadata.platform)) {
    errors.push("Platform not found or invalid");
  }
  
  if (metadata.parseMethod !== "title") {
    warnings.push("Metadata parsed from non-standard source");
  }
  
  return { errors, warnings, valid: errors.length === 0 };
}
```

## Next Module

Pass parsed metadata to `input/update-collector.md` for user confirmation and updates.
