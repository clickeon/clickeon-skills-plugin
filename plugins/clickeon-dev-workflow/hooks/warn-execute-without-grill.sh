#!/usr/bin/env bash
# warn-execute-without-grill.sh - UserPromptSubmit hook
# Warn-only: yellow stderr message if /execute runs without prior /grill-me. Never blocks.
set -u

# Self-scope guard
if [ "${CLICKEON_DEV_WORKFLOW_DISABLE:-0}" = "1" ]; then exit 0; fi
if [ "${USER:-}" = "danny" ]; then exit 0; fi

# Read hook payload from stdin
PAYLOAD=$(cat)

# Extract user prompt - tolerate missing field
PROMPT=$(echo "$PAYLOAD" | grep -oE '"prompt"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed -E 's/.*"([^"]*)"$/\1/')

# Self-filter: only act on /execute
case "$PROMPT" in
  /execute*|"/execute") ;;
  *) exit 0 ;;
esac

# Get transcript path
TRANSCRIPT=$(echo "$PAYLOAD" | grep -oE '"transcript_path"[[:space:]]*:[[:space:]]*"[^"]+"' | head -1 | sed -E 's/.*"([^"]+)"$/\1/')

LOG_DIR="$HOME/.claude/logs"
mkdir -p "$LOG_DIR" 2>/dev/null

# If no transcript path - warn but allow (warn-only mode)
if [ -z "$TRANSCRIPT" ] || [ ! -f "$TRANSCRIPT" ]; then
  echo "[clickeon-dev-workflow] WARN: transcript_path unavailable, cannot verify /grill-me ran. Continuing." >&2
  echo "$(date -Iseconds) /execute no-transcript" >> "$LOG_DIR/dev-workflow-warnings.log" 2>/dev/null
  exit 0
fi

# Grep for prior grill or brainstorming invocation
if grep -qE "(grill-me|brainstorming|superpowers:brainstorm)" "$TRANSCRIPT" 2>/dev/null; then
  exit 0
fi

# Bypass check
if [ "${CLICKEON_BYPASS:-0}" = "1" ]; then
  echo "[clickeon-dev-workflow] BYPASS ACTIVE - enforcement disabled this session" >&2
  echo "$(date -Iseconds) /execute bypass" >> "$LOG_DIR/dev-workflow-bypass.log" 2>/dev/null
  exit 0
fi

# Warn (yellow), allow execution
printf '\033[33m[clickeon-dev-workflow] WARN:\033[0m /execute without prior /grill-me.\n' >&2
echo "Recommended workflow: /plan -> /grill-me -> /execute" >&2
echo "Continuing anyway. (Future versions may block.)" >&2
echo "$(date -Iseconds) /execute no-grill" >> "$LOG_DIR/dev-workflow-warnings.log" 2>/dev/null

exit 0
