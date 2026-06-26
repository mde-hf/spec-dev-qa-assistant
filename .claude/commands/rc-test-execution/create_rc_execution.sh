#!/usr/bin/env bash

#################################################################
# RC Test Execution Creator v2.0
#
# Automates weekly RC testing by:
# 1. Creating Test Execution tickets in JIRA WACQA project
# 2. Finding tests for the squad/platform
# 3. Automatically linking tests to the Test Execution
#
# Usage:
#   ./create_rc_execution_v2.sh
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
TEST_TYPE_ID="11272"        # Test issue type ID
TEST_LINK_TYPE_ID="10600"   # "Test" link type (tests/is tested by)

# Banner
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  RC Test Execution Creator v2.0"
echo "  (with Automatic Test Linking)"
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
# Step 2: Collect RC Test Requirements
#################################################################

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📋 RC Test Execution Details"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Squad name
read -p "Squad name (e.g., Cart, Act, Recipe Engagement): " SQUAD_NAME

# Platform
while true; do
    read -p "Platform (iOS/Android): " PLATFORM_INPUT
    PLATFORM_INPUT_LOWER=$(echo "$PLATFORM_INPUT" | tr '[:upper:]' '[:lower:]')

    if [ "$PLATFORM_INPUT_LOWER" = "ios" ]; then
        PLATFORM="iOS"
        break
    elif [ "$PLATFORM_INPUT_LOWER" = "android" ]; then
        PLATFORM="Android"
        break
    else
        echo -e "${YELLOW}⚠️  Please enter 'iOS' or 'Android'${NC}"
    fi
done

# Build number
read -p "Build number (e.g., 23.12, 23.20): " BUILD_NUMBER

# Construct title
TITLE="RC ${BUILD_NUMBER} - ${SQUAD_NAME} - ${PLATFORM}"

# Construct folder path
FOLDER_PATH="Test Repository/CMA Alliance/${SQUAD_NAME}/${PLATFORM} RC Test Cases"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Summary:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  Squad:       $SQUAD_NAME"
echo "  Platform:    $PLATFORM"
echo "  Build:       $BUILD_NUMBER"
echo ""
echo "  Title:       $TITLE"
echo "  Xray Folder: $FOLDER_PATH"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

read -p "Proceed with creation? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ] && [ "$CONFIRM" != "y" ]; then
    echo "Cancelled."
    exit 0
fi

echo ""

#################################################################
# Step 3: Find Tests for Squad and Platform
#################################################################

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔍 Finding Tests"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

echo "Searching for ${SQUAD_NAME} ${PLATFORM} tests in WACQA..."

# Search for tests matching squad and platform
SQUAD_SEARCH=$(echo "$SQUAD_NAME" | sed 's/ /+/g')
JQL=$(python3 -c "import urllib.parse; print(urllib.parse.quote('''project = WACQA AND issuetype = Test AND summary ~ \"${SQUAD_NAME}\" AND summary ~ \"${PLATFORM}\"'''))")

curl -s -X GET \
  -H "Authorization: Basic ${AUTH_HEADER}" \
  -H "Accept: application/json" \
  "${JIRA_BASE_URL}/rest/api/3/search/jql?jql=${JQL}&maxResults=100&fields=key,summary" > /tmp/found_tests.json

# Parse results
TEST_KEYS=$(python3 << 'PYTHON_EOF'
import json

try:
    with open('/tmp/found_tests.json', 'r') as f:
        data = json.load(f)

    issues = data.get('issues', [])

    if not issues:
        print("NONE")
    else:
        # Extract keys
        keys = [issue['key'] for issue in issues]
        print('\n'.join(keys))

        # Also display summaries
        import sys
        print(f"\n✓ Found {len(issues)} test(s):", file=sys.stderr)
        print("", file=sys.stderr)
        for issue in issues[:10]:
            key = issue['key']
            summary = issue.get('fields', {}).get('summary', 'N/A')[:70]
            print(f"  • {key}: {summary}", file=sys.stderr)

        if len(issues) > 10:
            print(f"  ... and {len(issues) - 10} more", file=sys.stderr)
        print("", file=sys.stderr)

except Exception as e:
    print(f"ERROR: {e}", file=sys.stderr)
    print("NONE")
PYTHON_EOF
)

# Check if tests were found
if [ "$TEST_KEYS" = "NONE" ] || [ -z "$TEST_KEYS" ]; then
    echo -e "${YELLOW}⚠️  No tests found matching: ${SQUAD_NAME} + ${PLATFORM}${NC}"
    echo ""
    echo "This could mean:"
    echo "  • No tests exist for this squad/platform combination"
    echo "  • Squad name doesn't match test summaries exactly"
    echo "  • Tests don't include squad/platform in summary"
    echo ""
    read -p "Create Test Execution without tests? (yes/no): " CREATE_EMPTY

    if [ "$CREATE_EMPTY" != "yes" ] && [ "$CREATE_EMPTY" != "y" ]; then
        echo "Cancelled."
        exit 0
    fi

    TEST_COUNT=0
else
    TEST_COUNT=$(echo "$TEST_KEYS" | wc -l | tr -d ' ')
fi

echo ""

#################################################################
# Step 4: Create Test Execution Ticket
#################################################################

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🎫 Creating Test Execution"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Build description
DESCRIPTION="RC Test Execution for ${SQUAD_NAME} squad - ${PLATFORM} platform - Build ${BUILD_NUMBER}

**Test Repository Folder:**
\`${FOLDER_PATH}\`

**Linked Tests:** ${TEST_COUNT} test(s) automatically linked

**Testing Instructions:**
1. Review linked tests in Xray panel
2. Execute each test according to test steps
3. Record results (Pass/Fail) in Xray
4. Report any issues found during testing"

# Create JSON payload
PAYLOAD=$(jq -n \
  --arg project "$PROJECT_KEY" \
  --arg type_id "$TEST_EXEC_TYPE_ID" \
  --arg summary "$TITLE" \
  --arg description "$DESCRIPTION" \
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
      }
    }
  }')

echo "Creating Test Execution ticket..."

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
ISSUE_KEY=$(echo "$CREATE_RESPONSE" | jq -r '.key')
ISSUE_URL="${JIRA_BASE_URL}/browse/${ISSUE_KEY}"

echo -e "${GREEN}✓ Test Execution created: ${ISSUE_KEY}${NC}"
echo ""

#################################################################
# Step 5: Link Tests to Test Execution
#################################################################

if [ $TEST_COUNT -gt 0 ]; then
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🔗 Linking Tests to Test Execution"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""

    echo "Linking ${TEST_COUNT} test(s)..."

    LINKED_COUNT=0
    FAILED_COUNT=0

    # Link each test
    while IFS= read -r TEST_KEY; do
        # Create link: Test Execution --[is tested by]--> Test
        LINK_PAYLOAD=$(cat <<EOF
{
  "type": {
    "id": "${TEST_LINK_TYPE_ID}"
  },
  "inwardIssue": {
    "key": "${ISSUE_KEY}"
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
# Step 6: Display Results
#################################################################

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ SUCCESS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  Test Execution: ${ISSUE_KEY}"
echo "  Title:          ${TITLE}"
echo "  Tests Linked:   ${LINKED_COUNT:-0}"
echo ""
echo "  URL: ${ISSUE_URL}"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📌 Next Steps:"
echo ""
echo "  1. Open in browser: ${ISSUE_URL}"
echo "  2. Review linked tests in Xray panel"
echo "  3. Execute tests according to RC testing checklist"
echo "  4. Record results (Pass/Fail) for each test"
echo "  5. Report any issues found"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Cleanup temp files
rm -f /tmp/found_tests.json
