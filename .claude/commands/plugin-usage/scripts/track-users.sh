#!/usr/bin/env bash

# Wrapper script for plugin usage tracking
# Automatically uses org-wide tracking (track-users-org.sh)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Call the org-wide tracking script
exec "$SCRIPT_DIR/track-users-org.sh" "$@"
