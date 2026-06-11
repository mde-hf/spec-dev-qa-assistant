#!/usr/bin/env bash

# Track test files created with Claude /generate-tests plugin
# Scans GitHub organization for test files with Claude markers

set -euo pipefail

PLUGIN="${1:-generate-tests}"
PERIOD="${2:-monthly}"
ORG="${3:-hellofresh}"

echo "🧪 Tracking Claude-Generated Test Files: $PLUGIN"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Organization: $ORG"
echo "Period: $PERIOD"
echo ""

# Check if gh CLI is available
if ! command -v gh &> /dev/null; then
  echo "❌ ERROR: GitHub CLI (gh) is not installed"
  echo ""
  echo "Install it with:"
  echo "  brew install gh"
  echo "  gh auth login"
  exit 1
fi

# Check if authenticated
if ! gh auth status &> /dev/null; then
  echo "❌ ERROR: Not authenticated with GitHub"
  echo ""
  echo "Authenticate with:"
  echo "  gh auth login"
  exit 1
fi

echo "✅ GitHub CLI authenticated"
echo ""

# Temp files
TMPDIR="${TMPDIR:-/tmp}"
TEST_FILES="${TMPDIR}/test-files-$$.json"
RESULTS="${TMPDIR}/results-$$.txt"

cleanup() {
  rm -f "$TEST_FILES" "$RESULTS"
}
trap cleanup EXIT

touch "$TEST_FILES" "$RESULTS"

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Calculate date range based on period
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

calculate_date_range() {
  local period="$1"
  local since=""

  case $period in
    daily)
      # Last 30 days
      since=$(date -v-30d +%Y-%m-%d 2>/dev/null || date -d '30 days ago' +%Y-%m-%d 2>/dev/null)
      ;;
    weekly)
      # Last 12 weeks (3 months)
      since=$(date -v-12w +%Y-%m-%d 2>/dev/null || date -d '12 weeks ago' +%Y-%m-%d 2>/dev/null)
      ;;
    monthly)
      # Last 12 months (1 year)
      since=$(date -v-12m +%Y-%m-%d 2>/dev/null || date -d '12 months ago' +%Y-%m-%d 2>/dev/null)
      ;;
    *)
      # Default: last 3 months
      since=$(date -v-3m +%Y-%m-%d 2>/dev/null || date -d '3 months ago' +%Y-%m-%d 2>/dev/null)
      ;;
  esac

  echo "$since"
}

SINCE_DATE=$(calculate_date_range "$PERIOD")
echo "📅 Scanning PRs merged since: $SINCE_DATE"
echo ""

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Fetch repositories in the organization
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

echo "🔍 Fetching repositories from $ORG organization..."

# Get list of repos (limit to 100 for now, can paginate later)
REPOS=$(gh repo list "$ORG" --limit 100 --json name --jq '.[].name' 2>/dev/null || echo "")

if [ -z "$REPOS" ]; then
  echo "⚠️  No repositories found or no access to $ORG organization"
  echo ""
  echo "Please check:"
  echo "  1. Organization name is correct"
  echo "  2. You have access to the organization"
  echo "  3. Run: gh auth refresh -h github.com -s repo"
  exit 1
fi

REPO_COUNT=$(echo "$REPOS" | wc -l | tr -d ' ')
echo "✅ Found $REPO_COUNT repositories"
echo ""

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Scan each repository for merged PRs with test files
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

echo "🔍 Scanning for merged PRs with test files..."
echo ""

total_prs=0
prs_with_tests=0

while IFS= read -r repo; do
  [ -z "$repo" ] && continue

  echo "  Scanning: $ORG/$repo"

  # Fetch merged PRs since date
  prs=$(gh pr list \
    --repo "$ORG/$repo" \
    --state merged \
    --limit 100 \
    --json number,author,mergedAt,files \
    --jq ".[] | select(.mergedAt >= \"$SINCE_DATE\")" 2>/dev/null || echo "")

  if [ -z "$prs" ]; then
    continue
  fi

  # Process each PR
  echo "$prs" | jq -c '.' | while read -r pr; do
    pr_number=$(echo "$pr" | jq -r '.number')
    author=$(echo "$pr" | jq -r '.author.login')
    merged_at=$(echo "$pr" | jq -r '.mergedAt' | cut -d'T' -f1)

    ((total_prs++)) || true

    # Get PR files
    pr_files=$(gh pr view "$pr_number" \
      --repo "$ORG/$repo" \
      --json files \
      --jq '.files[].path' 2>/dev/null || echo "")

    # Filter test files
    test_files=$(echo "$pr_files" | grep -E '\.(test|spec)\.(ts|js|tsx|jsx)$' || echo "")

    if [ -z "$test_files" ]; then
      continue
    fi

    # Check for Claude marker in commit message
    commit_msg=$(gh pr view "$pr_number" \
      --repo "$ORG/$repo" \
      --json body,title \
      --jq '[.title, .body] | join("\n")' 2>/dev/null || echo "")

    has_claude_marker=false

    # Check for various Claude markers
    if echo "$commit_msg" | grep -qi "co-generated-by.*claude\|generated.*by.*claude\|claude.*generate-tests\|🤖.*claude"; then
      has_claude_marker=true
    fi

    # If no marker in commit, check file content for marker
    if [ "$has_claude_marker" = false ]; then
      for test_file in $test_files; do
        file_content=$(gh api \
          "/repos/$ORG/$repo/contents/$test_file" \
          --jq '.content' 2>/dev/null | base64 -d 2>/dev/null || echo "")

        if echo "$file_content" | grep -qi "generated.*by.*claude\|@generated.*claude"; then
          has_claude_marker=true
          break
        fi
      done
    fi

    # Only count if has Claude marker
    if [ "$has_claude_marker" = true ]; then
      test_count=$(echo "$test_files" | wc -l | tr -d ' ')

      # Save to temp file
      for test_file in $test_files; do
        echo "$author|$merged_at|$repo|$test_file|$pr_number" >> "$RESULTS"
      done

      ((prs_with_tests++)) || true
    fi
  done

done <<< "$REPOS"

echo ""
echo "✅ Scanned $total_prs merged PRs"
echo "✅ Found $prs_with_tests PRs with Claude-generated tests"
echo ""

if [ ! -s "$RESULTS" ]; then
  echo "⚠️  No Claude-generated test files found"
  echo ""
  echo "This could mean:"
  echo "  • /generate-tests hasn't been used yet"
  echo "  • Tests don't have Claude markers"
  echo "  • Looking at wrong time period"
  echo ""
  echo "To enable tracking:"
  echo "  1. Ensure /generate-tests adds Claude markers"
  echo "  2. Marker in commit: 'Co-generated-by: Claude (generate-tests)'"
  echo "  3. OR marker in file: '// Generated by Claude generate-tests'"
  exit 0
fi

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Generate report
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

echo "📊 Generating $PERIOD report..."
echo ""

case $PERIOD in
  daily)
    echo "📅 Daily Test File Creation:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    awk -F'|' '{
      date = $2
      author = $1
      date_author = date"|"author
      if (!(date_author in seen)) {
        seen[date_author] = 1
        daily_authors[date]++
        author_list[date] = author_list[date] (author_list[date] ? ", " : "") author
      }
      daily_count[date]++
    }
    END {
      for (date in daily_authors) {
        print date, daily_authors[date], daily_count[date], author_list[date]
      }
    }' "$RESULTS" | sort | while read -r date author_count file_count authors; do
      printf "  %s: %2d developers, %3d test files\n" "$date" "$author_count" "$file_count"
      printf "    👤 Developers: %s\n" "$authors"
    done
    ;;

  weekly)
    echo "📅 Weekly Test File Creation:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    awk -F'|' '{
      date = $2
      author = $1
      yearmonth = substr(date, 1, 7)
      day = int(substr(date, 9, 2))
      week_num = int(day / 7) + 1
      week_id = yearmonth"-W"week_num

      week_author = week_id"|"author
      if (!(week_author in seen)) {
        seen[week_author] = 1
        weekly_authors[week_id]++
        author_list[week_id] = author_list[week_id] (author_list[week_id] ? ", " : "") author
      }
      weekly_count[week_id]++
    }
    END {
      for (week in weekly_authors) {
        print week, weekly_authors[week], weekly_count[week], author_list[week]
      }
    }' "$RESULTS" | sort | while read -r week author_count file_count authors; do
      printf "  Week %s: %2d developers, %3d test files\n" "$week" "$author_count" "$file_count"
      printf "    👤 Developers: %s\n" "$authors"
    done
    ;;

  monthly)
    echo "📅 Monthly Test File Creation:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    awk -F'|' '{
      date = $2
      author = $1
      month = substr(date, 1, 7)

      month_author = month"|"author
      if (!(month_author in seen)) {
        seen[month_author] = 1
        monthly_authors[month]++
        author_list[month] = author_list[month] (author_list[month] ? ", " : "") author
      }
      monthly_count[month]++
    }
    END {
      for (month in monthly_authors) {
        print month, monthly_authors[month], monthly_count[month], author_list[month]
      }
    }' "$RESULTS" | sort | while read -r month author_count file_count authors; do
      printf "  %s: %2d developers, %3d test files\n" "$month" "$author_count" "$file_count"
      printf "    👤 Developers: %s\n" "$authors"
    done
    ;;
esac

echo ""
echo "📊 Summary:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Total unique developers
total_unique=$(awk -F'|' '{authors[$1]=1} END {print length(authors)}' "$RESULTS")
echo "  Total unique developers: $total_unique"

# Total test files
total_files=$(wc -l < "$RESULTS" | tr -d ' ')
echo "  Total test files created: $total_files"

# Date range
first_date=$(cut -d'|' -f2 "$RESULTS" | sort | head -1)
last_date=$(cut -d'|' -f2 "$RESULTS" | sort | tail -1)
echo "  Date range: $first_date to $last_date"

# Top contributors
echo ""
echo "🏆 Top Contributors:"
awk -F'|' '{authors[$1]++} END {for (a in authors) print authors[a], a}' "$RESULTS" | \
  sort -rn | head -5 | while read -r count author; do
  printf "  %2d files: %s\n" "$count" "$author"
done

echo ""
echo "✅ Done!"
echo ""
echo "💡 Note: Only counting test files with Claude markers"
echo "   To ensure tracking, add to commits:"
echo "   'Co-generated-by: Claude (generate-tests)'"
