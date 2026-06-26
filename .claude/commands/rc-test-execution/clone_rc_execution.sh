#!/usr/bin/env bash

#################################################################
# RC Test Execution Cloner
#
# Clones an existing Test Execution with all linked tests:
# 1. Fetches existing Test Execution details
# 2. Gets all linked tests from the original
# 3. Prompts for new build number
# 4. Creates new Test Execution
# 5. Automatically links all tests to the new execution
#
# Usage:
#   ./clone_rc_execution.sh WACQA-634
#   ./clone_rc_execution.sh  (will prompt for ticket)
#
# Requirements:
#   - JIRA credentials (email + API token)
#   - Access to WACQA project
#   - jq (for JSON parsing)
#################################################################

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Constants
JIRA_BASE_URL="https://hellofresh.atlassian.net"
PROJECT_KEY="WACQA"
TEST_EXEC_TYPE_ID="11275"  # Test Execution issue type ID
TEST_LINK_TYPE_ID="10600"   # "Test" link type (tests/is tested by)

# Banner
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  RC Test Execution Cloner"
echo "  (Clone with All Linked Tests)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

#################################################################
# Step 0: Check Prerequisites
#################################################################

echo "🔍 Checking prerequisites..."
echo ""

# Check for jq
if ! command -v jq &> /dev/null; then
    echo -e "${RED}❌ Error: jq is not installed${NC}"
    echo ""
    echo "Install jq:"
    echo "  macOS: brew install jq"
    echo "  Linux: apt-get install jq or yum install jq"
    echo ""
    exit 1
fi

#################################################################
# Step 1: Get JIRA Credentials
#################################################################

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔐 JIRA Credentials"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check environment variables first
if [ -n "${JIRA_EMAIL:-}" ] && [ -n "${JIRA_API_TOKEN:-}" ]; then
    echo "✓ Found credentials in environment variables"
    echo "  Email: $JIRA_EMAIL"
    echo ""
else
    echo "No credentials found in environment."
    echo ""
    echo "Please enter your JIRA credentials:"
    echo ""

    # Prompt for email
    read -p "JIRA Email (yourname@hellofresh.com): " JIRA_EMAIL

    # Validate email
    if [[ ! "$JIRA_EMAIL" =~ @hellofresh\.com$ ]]; then
        echo -e "${RED}❌ Error: Email must be @hellofresh.com${NC}"
        exit 1
    fi

    # Prompt for API token
    echo ""
    echo "API Token (create at: https://id.atlassian.com/manage-profile/security/api-tokens)"
    read -sp "API Token: " JIRA_API_TOKEN
    echo ""
    echo ""
fi

# Create auth header
AUTH_HEADER=$(echo -n "${JIRA_EMAIL}:${JIRA_API_TOKEN}" | base64)

# Test credentials
echo "Testing JIRA connection..."
MYSELF_RESPONSE=$(curl -s -X GET \
  -H "Authorization: Basic ${AUTH_HEADER}" \
  -H "Accept: application/json" \
  "${JIRA_BASE_URL}/rest/api/3/myself")

# Check if authentication worked
DISPLAY_NAME=$(echo "$MYSELF_RESPONSE" | jq -r '.displayName // empty')

if [ -z "$DISPLAY_NAME" ]; then
    echo -e "${RED}❌ Authentication failed${NC}"
    echo ""
    echo "Response: $MYSELF_RESPONSE"
    exit 1
fi

echo -e "${GREEN}✓ Connected as: $DISPLAY_NAME${NC}"
echo ""

#################################################################
# Step 2: Get Source Ticket
#################################################################

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📋 Source Test Execution"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Get ticket key from argument or prompt
if [ $# -ge 1 ]; then
    SOURCE_KEY="$1"
    echo "Using ticket from argument: $SOURCE_KEY"
else
    read -p "Enter source Test Execution key (e.g., WACQA-634): " SOURCE_KEY
fi

# Validate and fetch source ticket
echo ""
echo "Fetching source Test Execution..."

SOURCE_RESPONSE=$(curl -s -X GET \
  -H "Authorization: Basic ${AUTH_HEADER}" \
  -H "Accept: application/json" \
  "${JIRA_BASE_URL}/rest/api/3/issue/${SOURCE_KEY}?fields=key,summary,description,issuetype,labels,issuelinks")

# Check if ticket exists
SOURCE_SUMMARY=$(echo "$SOURCE_RESPONSE" | jq -r '.fields.summary // empty')

if [ -z "$SOURCE_SUMMARY" ]; then
    echo -e "${RED}❌ Error: Ticket ${SOURCE_KEY} not found or not accessible${NC}"
    echo ""
    exit 1
fi

# Check if it's a Test Execution
ISSUE_TYPE=$(echo "$SOURCE_RESPONSE" | jq -r '.fields.issuetype.name')

if [ "$ISSUE_TYPE" != "Test Execution" ]; then
    echo -e "${RED}❌ Error: ${SOURCE_KEY} is not a Test Execution (type: ${ISSUE_TYPE})${NC}"
    echo ""
    exit 1
fi

echo -e "${GREEN}✓ Found Test Execution: ${SOURCE_KEY}${NC}"
echo "  Summary: $SOURCE_SUMMARY"
echo ""

#################################################################
# Step 3: Extract Metadata from Source
#################################################################

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔍 Extracting Metadata"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Parse title: "RC 23.21 - Recipe Engagement - iOS"
if [[ "$SOURCE_SUMMARY" =~ ^RC\ ([0-9.]+)\ -\ (.+)\ -\ (iOS|Android)$ ]]; then
    OLD_BUILD="${BASH_REMATCH[1]}"
    SQUAD_NAME="${BASH_REMATCH[2]}"
    PLATFORM="${BASH_REMATCH[3]}"

    echo "✓ Parsed metadata from title:"
    echo "  Squad:    $SQUAD_NAME"
    echo "  Platform: $PLATFORM"
    echo "  Build:    $OLD_BUILD"
else
    echo -e "${YELLOW}⚠️  Could not parse title format${NC}"
    echo "  Title: $SOURCE_SUMMARY"
    echo ""
    echo "Expected format: RC [BUILD] - [SQUAD] - [PLATFORM]"
    echo ""

    # Manual input
    read -p "Squad name: " SQUAD_NAME
    read -p "Platform (iOS/Android): " PLATFORM
    read -p "Old build number: " OLD_BUILD
fi

# Get labels
LABELS=$(echo "$SOURCE_RESPONSE" | jq -r '.fields.labels[]?' 2>/dev/null || echo "")

echo ""
echo "Labels: ${LABELS:-none}"
echo ""

#################################################################
# Step 4: Get Linked Tests from Source
#################################################################

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔗 Extracting Linked Tests"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

echo "Finding tests linked to ${SOURCE_KEY}..."

# Extract test keys from issue links
# Format: Test Execution --[tests (outward)]--> Test
TEST_KEYS=$(echo "$SOURCE_RESPONSE" | jq -r '
  .fields.issuelinks[]?
  | select(.type.id == "10600")
  | .outwardIssue.key?
' 2>/dev/null | grep -v "^$" || echo "")

if [ -z "$TEST_KEYS" ]; then
    echo -e "${YELLOW}⚠️  No linked tests found in ${SOURCE_KEY}${NC}"
    echo ""
    read -p "Create clone without tests? (yes/no): " CREATE_EMPTY

    if [ "$CREATE_EMPTY" != "yes" ] && [ "$CREATE_EMPTY" != "y" ]; then
        echo "Cancelled."
        exit 0
    fi

    TEST_COUNT=0
else
    TEST_COUNT=$(echo "$TEST_KEYS" | wc -l | tr -d ' ')
    echo -e "${GREEN}✓ Found ${TEST_COUNT} linked test(s)${NC}"
    echo ""
    echo "Tests:"
    echo "$TEST_KEYS" | head -10 | while read -r key; do
        echo "  • $key"
    done

    if [ $TEST_COUNT -gt 10 ]; then
        echo "  ... and $((TEST_COUNT - 10)) more"
    fi
    echo ""
fi

#################################################################
# Step 5: Collect New Build Number
#################################################################

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📝 New Build Information"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

read -p "New build number (current: ${OLD_BUILD}): " NEW_BUILD

# Allow user to update squad/platform if needed
echo ""
read -p "Update squad? (press Enter to keep '${SQUAD_NAME}'): " NEW_SQUAD
if [ -n "$NEW_SQUAD" ]; then
    SQUAD_NAME="$NEW_SQUAD"
fi

read -p "Update platform? (press Enter to keep '${PLATFORM}'): " NEW_PLATFORM
if [ -n "$NEW_PLATFORM" ]; then
    PLATFORM="$NEW_PLATFORM"
fi

# Construct new title
NEW_TITLE="RC ${NEW_BUILD} - ${SQUAD_NAME} - ${PLATFORM}"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Summary:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  Source:      ${SOURCE_KEY} (Build ${OLD_BUILD})"
echo "  New Title:   ${NEW_TITLE}"
echo "  Tests:       ${TEST_COUNT} test(s) will be linked"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

read -p "Proceed with cloning? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ] && [ "$CONFIRM" != "y" ]; then
    echo "Cancelled."
    exit 0
fi

echo ""

#################################################################
# Step 6: Create New Test Execution
#################################################################

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🎫 Creating Cloned Test Execution"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Build description
DESCRIPTION="RC Test Execution for ${SQUAD_NAME} squad - ${PLATFORM} platform - Build ${NEW_BUILD}

**Cloned from:** ${SOURCE_KEY} (Build ${OLD_BUILD})

**Linked Tests:** ${TEST_COUNT} test(s) from original execution

**Testing Instructions:**
1. Review linked tests in Xray panel
2. Execute each test according to test steps
3. Record results (Pass/Fail) in Xray
4. Report any issues found during testing"

# Build labels array (copy from source and update build)
LABELS_JSON="[]"
if [ -n "$LABELS" ]; then
    # Replace old build with new build in labels, add to array
    LABELS_JSON=$(echo "$LABELS" | sed "s/${OLD_BUILD}/${NEW_BUILD}/g" | jq -R . | jq -s .)
fi

# Create JSON payload
PAYLOAD=$(jq -n \
  --arg project "$PROJECT_KEY" \
  --arg type_id "$TEST_EXEC_TYPE_ID" \
  --arg summary "$NEW_TITLE" \
  --arg description "$DESCRIPTION" \
  --argjson labels "$LABELS_JSON" \
  '{
    fields: {
      project: {
        key: $project
      },
      issuetype: {
        id: $type_id
      },
      summary: $summary,
      description: {
        type: "doc",
        version: 1,
        content: [
          {
            type: "paragraph",
            content: [
              {
                type: "text",
                text: $description
              }
            ]
          }
        ]
      },
      labels: $labels
    }
  }')

echo "Creating new Test Execution..."

# Create the issue
CREATE_RESPONSE=$(curl -s -X POST \
  -H "Authorization: Basic ${AUTH_HEADER}" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  "${JIRA_BASE_URL}/rest/api/3/issue" \
  -d "$PAYLOAD")

# Check for errors
ERROR_MSG=$(echo "$CREATE_RESPONSE" | jq -r '.errors // .errorMessages // empty')

if [ -n "$ERROR_MSG" ] && [ "$ERROR_MSG" != "null" ]; then
    echo -e "${RED}❌ Failed to create Test Execution${NC}"
    echo ""
    echo "Error: $ERROR_MSG"
    echo ""
    echo "Full response:"
    echo "$CREATE_RESPONSE" | jq '.'
    exit 1
fi

# Extract issue key
NEW_KEY=$(echo "$CREATE_RESPONSE" | jq -r '.key')
NEW_URL="${JIRA_BASE_URL}/browse/${NEW_KEY}"

echo -e "${GREEN}✓ Test Execution created: ${NEW_KEY}${NC}"
echo ""

#################################################################
# Step 7: Link Tests to New Execution
#################################################################

if [ $TEST_COUNT -gt 0 ]; then
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🔗 Linking Tests to New Execution"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""

    echo "Linking ${TEST_COUNT} test(s) from ${SOURCE_KEY} to ${NEW_KEY}..."

    LINKED_COUNT=0
    FAILED_COUNT=0

    # Link each test
    while IFS= read -r TEST_KEY; do
        # Create link: New Test Execution --[is tested by]--> Test
        LINK_PAYLOAD=$(cat <<EOF
{
  "type": {
    "id": "${TEST_LINK_TYPE_ID}"
  },
  "inwardIssue": {
    "key": "${NEW_KEY}"
  },
  "outwardIssue": {
    "key": "${TEST_KEY}"
  }
}
EOF
)

        LINK_RESPONSE=$(curl -s -w "\nHTTP_STATUS:%{http_code}" -X POST \
          -H "Authorization: Basic ${AUTH_HEADER}" \
          -H "Content-Type: application/json" \
          -H "Accept: application/json" \
          "${JIRA_BASE_URL}/rest/api/3/issueLink" \
          -d "$LINK_PAYLOAD")

        HTTP_STATUS=$(echo "$LINK_RESPONSE" | grep "HTTP_STATUS" | cut -d: -f2)

        if [ "$HTTP_STATUS" = "201" ]; then
            LINKED_COUNT=$((LINKED_COUNT + 1))
            echo "  ✓ Linked: ${TEST_KEY}"
        else
            FAILED_COUNT=$((FAILED_COUNT + 1))
            echo "  ✗ Failed: ${TEST_KEY}"
        fi

    done <<< "$TEST_KEYS"

    echo ""
    echo -e "${GREEN}✓ Successfully linked ${LINKED_COUNT} test(s)${NC}"

    if [ $FAILED_COUNT -gt 0 ]; then
        echo -e "${YELLOW}⚠️  Failed to link ${FAILED_COUNT} test(s)${NC}"
    fi

    echo ""
fi

#################################################################
# Step 8: Display Results
#################################################################

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ SUCCESS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  Source:         ${SOURCE_KEY} (Build ${OLD_BUILD})"
echo "  Cloned to:      ${NEW_KEY} (Build ${NEW_BUILD})"
echo "  Title:          ${NEW_TITLE}"
echo "  Tests Linked:   ${LINKED_COUNT:-0}"
echo ""
echo "  URL: ${NEW_URL}"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📌 Next Steps:"
echo ""
echo "  1. Open in browser: ${NEW_URL}"
echo "  2. Review linked tests in Xray panel"
echo "  3. Verify all tests from ${SOURCE_KEY} are present"
echo "  4. Execute tests according to RC testing checklist"
echo "  5. Record results (Pass/Fail) for each test"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
