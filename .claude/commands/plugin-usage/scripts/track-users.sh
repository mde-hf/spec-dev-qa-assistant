#!/usr/bin/env bash

# Main wrapper script for plugin usage tracking
# Routes to GitHub-based tracking for test file counting

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

PLUGIN="$1"
PERIOD="$2"

# Parse period flag
case "$PERIOD" in
  --daily)
    PERIOD="daily"
    ;;
  --weekly)
    PERIOD="weekly"
    ;;
  --monthly)
    PERIOD="monthly"
    ;;
  "")
    PERIOD="monthly"  # default
    ;;
esac

# Use GitHub tracking for generate-tests and similar plugins
# This tracks actual TEST FILES created, not command invocations

exec "$SCRIPT_DIR/track-github-tests.sh" "$PLUGIN" "$PERIOD"
