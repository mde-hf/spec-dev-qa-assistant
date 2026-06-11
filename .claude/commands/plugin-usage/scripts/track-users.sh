#!/usr/bin/env bash

# Track how many PEOPLE used a plugin and how many TIMES it was used
# Scans all users' Claude Code sessions and counts unique users + total usage

set -euo pipefail

PLUGIN="$1"
PERIOD="${2:-daily}"
SHARED_SESSIONS="${3:-}"

if [ -z "$PLUGIN" ]; then
  echo "Usage: $0 PLUGIN_NAME [daily|weekly|monthly] [SHARED_PATH]"
  exit 1
fi

echo "👥 Tracking User Adoption: $PLUGIN"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Period: $PERIOD"
echo ""

# Determine where to scan
if [ -z "$SHARED_SESSIONS" ]; then
  # Default: scan local or shared location
  if [ -d "/shared/claude-sessions" ]; then
    SHARED_SESSIONS="/shared/claude-sessions"
  else
    # For demo: scan current user only
    SHARED_SESSIONS="${HOME}/.claude/projects"
  fi
fi

echo "📂 Scanning: $SHARED_SESSIONS"
echo ""

# Temp files
TMPDIR="${TMPDIR:-/tmp}"
USER_DATES="${TMPDIR}/user-dates-$$.txt"
USAGE_COUNTS="${TMPDIR}/usage-counts-$$.txt"
RESULTS="${TMPDIR}/results-$$.txt"

cleanup() {
  rm -f "$USER_DATES" "$USAGE_COUNTS" "$RESULTS"
}
trap cleanup EXIT

touch "$USER_DATES" "$USAGE_COUNTS" "$RESULTS"

# Find all session directories (one per user typically)
total_users=0
users_found=0

echo "🔍 Scanning session files..."

# Scan each user's projects directory
for user_projects in "$SHARED_SESSIONS"/* ; do
  if [ ! -d "$user_projects" ]; then
    continue
  fi

  # Get user identifier from path
  user_id=$(basename "$user_projects")

  # Look for plugin usage in this user's sessions
  found=false

  for session_file in "$user_projects"/*.jsonl; do
    [ -f "$session_file" ] || continue

    # Check if this session used the plugin
    if grep -q "$PLUGIN" "$session_file" 2>/dev/null; then
      # Extract dates when the plugin was used
      grep "$PLUGIN" "$session_file" 2>/dev/null | \
        grep -o '"timestamp":"[^"]*"' | \
        sed 's/"timestamp":"//' | \
        sed 's/"$//' | \
        cut -d'T' -f1 | \
        while read -r date; do
          if [ -n "$date" ]; then
            echo "$user_id|$date" >> "$USER_DATES"
            echo "$date" >> "$USAGE_COUNTS"
            found=true
          fi
        done
    fi
  done

  if [ "$found" = true ]; then
    ((users_found++)) || true
  fi
  ((total_users++)) || true
done

echo "✅ Scanned $total_users user directories"
echo "✅ Found $users_found users who used $PLUGIN"
echo ""

if [ ! -s "$USER_DATES" ]; then
  echo "⚠️  No usage data found for $PLUGIN"
  echo ""
  echo "This could mean:"
  echo "  • Plugin hasn't been used yet"
  echo "  • Plugin name is incorrect"
  echo "  • Sessions are in different location"
  exit 0
fi

# Generate report based on period
echo "📊 Generating $PERIOD report..."
echo ""

case $PERIOD in
  daily)
    echo "📅 Daily User Count & Usage:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # Count unique users per day and collect user names
    awk -F'|' '{
      date_user = $2"|"$1
      users[date_user] = 1
      dates[$2] = 1
      date_users[$2] = date_users[$2] (date_users[$2] ? ", " : "") $1
    }
    END {
      for (date in dates) {
        # Count unique users for this date
        split(date_users[date], user_list, ", ")
        seen_users[date] = ""
        count = 0
        for (i in user_list) {
          user = user_list[i]
          if (!(date"|"user in seen)) {
            seen[date"|"user] = 1
            count++
            seen_users[date] = seen_users[date] (seen_users[date] ? ", " : "") user
          }
        }
        print date, count, seen_users[date]
      }
    }' "$USER_DATES" | sort | while read -r date user_count user_names; do
      # Count total uses on this date
      use_count=$(grep "^$date$" "$USAGE_COUNTS" | wc -l | tr -d ' ')
      printf "  %s: %2d users, %3d uses\n" "$date" "$user_count" "$use_count"
      printf "    👤 Users: %s\n" "$user_names"
    done
    ;;

  weekly)
    echo "📅 Weekly User Count & Usage:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # Group by week (approximate - every 7 days)
    awk -F'|' '{
      date = $2
      user = $1
      yearmonth = substr(date, 1, 7)
      day = int(substr(date, 9, 2))
      week_num = int(day / 7) + 1
      week_id = yearmonth"-W"week_num

      week_user = week_id"|"user
      if (!(week_user in seen)) {
        seen[week_user] = 1
        weekly_users[week_id] = weekly_users[week_id] (weekly_users[week_id] ? ", " : "") user
        weekly_count[week_id]++
      }
    }
    END {
      for (week in weekly_count) {
        print week, weekly_count[week], weekly_users[week]
      }
    }' "$USER_DATES" | sort | while read -r week user_count user_names; do
      # Count total uses in this week
      use_count=$(awk '{
        yearmonth = substr($0, 1, 7)
        day = int(substr($0, 9, 2))
        week_num = int(day / 7) + 1
        week_id = yearmonth"-W"week_num
        if (week_id == "'"$week"'") print
      }' "$USAGE_COUNTS" | wc -l | tr -d ' ')
      printf "  Week %s: %2d users, %3d uses\n" "$week" "$user_count" "$use_count"
      printf "    👤 Users: %s\n" "$user_names"
    done
    ;;

  monthly)
    echo "📅 Monthly User Count & Usage:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # Count unique users per month
    awk -F'|' '{
      month = substr($2, 1, 7)
      user = $1
      month_user = month"|"user
      if (!(month_user in seen)) {
        seen[month_user] = 1
        monthly_users[month] = monthly_users[month] (monthly_users[month] ? ", " : "") user
        monthly_count[month]++
      }
    }
    END {
      for (month in monthly_count) {
        print month, monthly_count[month], monthly_users[month]
      }
    }' "$USER_DATES" | sort | while read -r month user_count user_names; do
      # Count total uses in this month
      use_count=$(grep "^$month" "$USAGE_COUNTS" | wc -l | tr -d ' ')
      printf "  %s: %2d users, %3d uses\n" "$month" "$user_count" "$use_count"
      printf "    👤 Users: %s\n" "$user_names"
    done
    ;;
esac

echo ""
echo "📊 Summary:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Total unique users
total_unique=$(awk -F'|' '{users[$1]=1} END {print length(users)}' "$USER_DATES")
echo "  Total unique users: $total_unique"

# Total uses
total_uses=$(wc -l < "$USAGE_COUNTS" | tr -d ' ')
echo "  Total uses: $total_uses"

# Date range
first_date=$(cut -d'|' -f2 "$USER_DATES" | sort | head -1)
last_date=$(cut -d'|' -f2 "$USER_DATES" | sort | tail -1)
echo "  Date range: $first_date to $last_date"

# Total usage days
total_days=$(cut -d'|' -f2 "$USER_DATES" | sort -u | wc -l | tr -d ' ')
echo "  Active days: $total_days"

echo ""
echo "✅ Done!"
