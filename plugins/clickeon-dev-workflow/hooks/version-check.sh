#!/usr/bin/env bash
# version-check.sh - SessionStart hook
# Warns if plugin version is behind GitHub latest. Silent on API failure. Cached 24h.
set -u

# Self-scope guard - no-op for Daniel / founder / explicit disable
if [ "${CLICKEON_DEV_WORKFLOW_DISABLE:-0}" = "1" ]; then exit 0; fi
if [ "${USER:-}" = "danny" ]; then exit 0; fi

PLUGIN_DIR="$(cd "$(dirname "$0")/.." && pwd)"
MANIFEST="$PLUGIN_DIR/.claude-plugin/plugin.json"
CACHE_DIR="$HOME/.claude/cache"
CACHE_FILE="$CACHE_DIR/clickeon-dev-workflow-version.txt"

mkdir -p "$CACHE_DIR" 2>/dev/null

# Read installed version (no jq dependency on Windows)
INSTALLED=$(grep -oE '"version"[[:space:]]*:[[:space:]]*"[^"]+"' "$MANIFEST" 2>/dev/null | head -1 | sed -E 's/.*"([^"]+)"$/\1/')
[ -z "$INSTALLED" ] && exit 0

# Check cache age (24h)
LATEST=""
if [ -f "$CACHE_FILE" ]; then
  CACHE_AGE=$(( $(date +%s) - $(stat -c %Y "$CACHE_FILE" 2>/dev/null || stat -f %m "$CACHE_FILE" 2>/dev/null || echo 0) ))
  if [ "$CACHE_AGE" -lt 86400 ]; then
    LATEST=$(cat "$CACHE_FILE" 2>/dev/null)
  fi
fi

# Refresh cache if needed - silent on failure
if [ -z "$LATEST" ]; then
  RESPONSE=$(curl --max-time 5 -sS \
    "https://api.github.com/repos/clickeon/clickeon-skills-plugin/releases/latest" 2>/dev/null)
  LATEST=$(echo "$RESPONSE" | grep -oE '"tag_name"[[:space:]]*:[[:space:]]*"[^"]+"' | head -1 | sed -E 's/.*"v?([^"]+)"$/\1/')
  if [ -n "$LATEST" ]; then
    echo "$LATEST" > "$CACHE_FILE"
  fi
fi

# Compare and warn (never block)
if [ -n "$LATEST" ] && [ "$INSTALLED" != "$LATEST" ]; then
  echo "[clickeon-dev-workflow] Plugin update available: $INSTALLED -> $LATEST" >&2
  echo "[clickeon-dev-workflow] Run /plugin marketplace update to refresh." >&2
fi

exit 0
