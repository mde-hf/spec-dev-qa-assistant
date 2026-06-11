#!/usr/bin/env bash

# Track REAL USERS (teammates) plugin usage across organization
# Scans shared session storage to count actual people, not projects

set -euo pipefail

PLUGIN="$1"
PERIOD="${2:-daily}"
DATA_SOURCE="${3:-auto}"

if [ -z "$PLUGIN" ]; then
  echo "Usage: $0 PLUGIN_NAME [daily|weekly|monthly] [DATA_SOURCE]"
  echo ""
  echo "DATA_SOURCE options:"
  echo "  auto         - Auto-detect shared storage or use local"
  echo "  shared       - Use shared storage (e.g., /shared/claude-sessions)"
  echo "  cloud        - Use cloud storage (S3, GCS, etc.)"
  echo "  aggregated   - Use pre-aggregated analytics data"
  exit 1
fi

echo "👥 Tracking Plugin Usage Across Organization: $PLUGIN"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Period: $PERIOD"
echo ""

# Temp files
TMPDIR="${TMPDIR:-/tmp}"
USER_USAGE="${TMPDIR}/user-usage-$$.txt"
USER_METADATA="${TMPDIR}/user-metadata-$$.txt"
RESULTS="${TMPDIR}/results-$$.txt"

cleanup() {
  rm -f "$USER_USAGE" "$USER_METADATA" "$RESULTS"
}
trap cleanup EXIT

touch "$USER_USAGE" "$USER_METADATA" "$RESULTS"

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# STEP 1: Detect data source and user identification method
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

detect_data_source() {
  # Priority order for data sources

  # 1. Check for shared network storage
  if [ -d "/shared/claude-sessions" ]; then
    echo "/shared/claude-sessions"
    return
  fi

  # 2. Check for cloud storage mount
  if [ -d "/mnt/claude-analytics" ]; then
    echo "/mnt/claude-analytics"
    return
  fi

  # 3. Check for HelloFresh-specific location
  if [ -d "/hellofresh/analytics/claude-sessions" ]; then
    echo "/hellofresh/analytics/claude-sessions"
    return
  fi

  # 4. Check environment variable
  if [ -n "${CLAUDE_SHARED_SESSIONS:-}" ] && [ -d "$CLAUDE_SHARED_SESSIONS" ]; then
    echo "$CLAUDE_SHARED_SESSIONS"
    return
  fi

  # 5. Fallback: local (will warn user)
  echo "local"
}

if [ "$DATA_SOURCE" = "auto" ]; then
  DETECTED_SOURCE=$(detect_data_source)
  DATA_SOURCE="$DETECTED_SOURCE"
fi

echo "📂 Data source: $DATA_SOURCE"

if [ "$DATA_SOURCE" = "local" ]; then
  echo ""
  echo "⚠️  WARNING: Using local data only (no org-wide tracking)"
  echo "   To enable org-wide tracking, set up shared session storage."
  echo "   See README.md for setup instructions."
  echo ""
  SESSIONS_ROOT="${HOME}/.claude/projects"
else
  SESSIONS_ROOT="$DATA_SOURCE"
fi

echo "📂 Scanning: $SESSIONS_ROOT"
echo ""

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# STEP 2: Extract user identity from session metadata
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

extract_user_identity() {
  local session_dir="$1"
  local user_id=""
  local user_name=""
  local user_email=""

  # Method 1: Check for .user-identity file (if we create this)
  if [ -f "$session_dir/.user-identity" ]; then
    user_id=$(cat "$session_dir/.user-identity" | head -1)
    echo "$user_id"
    return
  fi

  # Method 2: Extract from git config in parent directory
  local parent_dir=$(dirname "$session_dir")
  if [ -d "$parent_dir/.git" ]; then
    user_email=$(cd "$parent_dir" && git config user.email 2>/dev/null || echo "")
    user_name=$(cd "$parent_dir" && git config user.name 2>/dev/null || echo "")
    if [ -n "$user_email" ]; then
      echo "${user_name:-unknown} <$user_email>"
      return
    fi
  fi

  # Method 3: Parse from directory structure
  # Format: /shared/claude-sessions/alice@hellofresh.com/projects/
  # or: /shared/claude-sessions/alice/projects/
  local dir_name=$(basename "$(dirname "$session_dir")")
  if [[ "$dir_name" =~ @hellofresh\.com$ ]] || [[ "$dir_name" =~ ^[a-z]+$ ]]; then
    echo "$dir_name"
    return
  fi

  # Method 4: Fallback - use directory name
  echo "$(basename "$session_dir")"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# STEP 3: Scan sessions and extract usage data
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

echo "🔍 Scanning session files..."

total_users=0
users_found=0

# Scan based on data source structure
if [ "$DATA_SOURCE" = "local" ]; then
  # Local: Scan ~/.claude/projects/
  for project_dir in "$SESSIONS_ROOT"/*; do
    [ -d "$project_dir" ] || continue

    user_id="local-$(whoami)"

    for session_file in "$project_dir"/*.jsonl; do
      [ -f "$session_file" ] || continue

      if grep -q "$PLUGIN" "$session_file" 2>/dev/null; then
        grep "$PLUGIN" "$session_file" 2>/dev/null | \
          grep -o '"timestamp":"[^"]*"' | \
          sed 's/"timestamp":"//' | \
          sed 's/"$//' | \
          cut -d'T' -f1 | \
          while read -r date; do
            if [ -n "$date" ]; then
              echo "$user_id|$date|$(basename "$project_dir")" >> "$USER_USAGE"
              ((users_found++)) || true
            fi
          done
      fi
    done
    ((total_users++)) || true
  done
else
  # Shared/Org: Scan /shared/claude-sessions/USER/projects/
  for user_dir in "$SESSIONS_ROOT"/*; do
    [ -d "$user_dir" ] || continue

    user_id=$(extract_user_identity "$user_dir")

    # Look for projects subdirectory
    if [ -d "$user_dir/projects" ]; then
      projects_dir="$user_dir/projects"
    elif [ -d "$user_dir/.claude/projects" ]; then
      projects_dir="$user_dir/.claude/projects"
    else
      projects_dir="$user_dir"
    fi

    found_usage=false

    for project_dir in "$projects_dir"/*; do
      [ -d "$project_dir" ] || continue

      for session_file in "$project_dir"/*.jsonl; do
        [ -f "$session_file" ] || continue

        if grep -q "$PLUGIN" "$session_file" 2>/dev/null; then
          grep "$PLUGIN" "$session_file" 2>/dev/null | \
            grep -o '"timestamp":"[^"]*"' | \
            sed 's/"timestamp":"//' | \
            sed 's/"$//' | \
            cut -d'T' -f1 | \
            while read -r date; do
              if [ -n "$date" ]; then
                echo "$user_id|$date|$(basename "$project_dir")" >> "$USER_USAGE"
                found_usage=true
              fi
            done
        fi
      done
    done

    if [ "$found_usage" = true ]; then
      ((users_found++)) || true
    fi
    ((total_users++)) || true
  done
fi

echo "✅ Scanned $total_users user directories"
echo "✅ Found $users_found users who used $PLUGIN"
echo ""

if [ ! -s "$USER_USAGE" ]; then
  echo "⚠️  No usage data found for $PLUGIN"
  echo ""
  echo "This could mean:"
  echo "  • Plugin hasn't been used yet"
  echo "  • Plugin name is incorrect"
  echo "  • Sessions are in different location"
  echo "  • Shared storage not configured"
  exit 0
fi

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# STEP 4: Generate report
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

echo "📊 Generating $PERIOD report..."
echo ""

case $PERIOD in
  daily)
    echo "📅 Daily User Count & Usage:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    awk -F'|' '{
      user = $1
      date = $2
      date_user = date"|"user
      if (!(date_user in seen)) {
        seen[date_user] = 1
        daily_users[date]++
        user_list[date] = user_list[date] (user_list[date] ? ", " : "") user
      }
      daily_count[date]++
    }
    END {
      for (date in daily_users) {
        print date, daily_users[date], daily_count[date], user_list[date]
      }
    }' "$USER_USAGE" | sort | while read -r date user_count use_count users; do
      printf "  %s: %2d users, %3d uses\n" "$date" "$user_count" "$use_count"
      printf "    👤 Users: %s\n" "$users"
    done
    ;;

  weekly)
    echo "📅 Weekly User Count & Usage:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    awk -F'|' '{
      user = $1
      date = $2
      yearmonth = substr(date, 1, 7)
      day = int(substr(date, 9, 2))
      week_num = int(day / 7) + 1
      week_id = yearmonth"-W"week_num

      week_user = week_id"|"user
      if (!(week_user in seen)) {
        seen[week_user] = 1
        weekly_users[week_id]++
        user_list[week_id] = user_list[week_id] (user_list[week_id] ? ", " : "") user
      }
      weekly_count[week_id]++
    }
    END {
      for (week in weekly_users) {
        print week, weekly_users[week], weekly_count[week], user_list[week]
      }
    }' "$USER_USAGE" | sort | while read -r week user_count use_count users; do
      printf "  Week %s: %2d users, %3d uses\n" "$week" "$user_count" "$use_count"
      printf "    👤 Users: %s\n" "$users"
    done
    ;;

  monthly)
    echo "📅 Monthly User Count & Usage:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    awk -F'|' '{
      user = $1
      date = $2
      month = substr(date, 1, 7)

      month_user = month"|"user
      if (!(month_user in seen)) {
        seen[month_user] = 1
        monthly_users[month]++
        user_list[month] = user_list[month] (user_list[month] ? ", " : "") user
      }
      monthly_count[month]++
    }
    END {
      for (month in monthly_users) {
        print month, monthly_users[month], monthly_count[month], user_list[month]
      }
    }' "$USER_USAGE" | sort | while read -r month user_count use_count users; do
      printf "  %s: %2d users, %3d uses\n" "$month" "$user_count" "$use_count"
      printf "    👤 Users: %s\n" "$users"
    done
    ;;
esac

echo ""
echo "📊 Summary:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Total unique users (real people)
total_unique=$(awk -F'|' '{users[$1]=1} END {print length(users)}' "$USER_USAGE")
echo "  Total unique users: $total_unique"

# Total uses
total_uses=$(wc -l < "$USER_USAGE" | tr -d ' ')
echo "  Total uses: $total_uses"

# Date range
first_date=$(cut -d'|' -f2 "$USER_USAGE" | sort | head -1)
last_date=$(cut -d'|' -f2 "$USER_USAGE" | sort | tail -1)
echo "  Date range: $first_date to $last_date"

# Active days
active_days=$(cut -d'|' -f2 "$USER_USAGE" | sort -u | wc -l | tr -d ' ')
echo "  Active days: $active_days"

echo ""
echo "✅ Done!"
