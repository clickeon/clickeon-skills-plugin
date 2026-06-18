#!/usr/bin/env bash
# warn-pr-without-review.sh - PreToolUse hook (Bash matcher)
# Warn-only: yellow stderr if `gh pr create` without prior code review.
set -u

# Self-scope guard
if [ "${CLICKEON_DEV_WORKFLOW_DISABLE:-0}" = "1" ]; then exit 0; fi
if [ "${USER:-}" = "danny" ]; then exit 0; fi

PAYLOAD=$(cat)

# Extract Bash command - look in tool_input.command
CMD=$(echo "$PAYLOAD" | grep -oE '"command"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed -E 's/.*"([^"]*)"$/\1/')

# Only act on `gh pr create` - NOT `gh pr edit` (legitimate post-review action)
case "$CMD" in
  *"gh pr create"*) ;;
  *) exit 0 ;;
esac

TRANSCRIPT=$(echo "$PAYLOAD" | grep -oE '"transcript_path"[[:space:]]*:[[:space:]]*"[^"]+"' | head -1 | sed -E 's/.*"([^"]+)"$/\1/')

LOG_DIR="$HOME/.claude/logs"
mkdir -p "$LOG_DIR" 2>/dev/null

if [ -z "$TRANSCRIPT" ] || [ ! -f "$TRANSCRIPT" ]; then
  echo "[clickeon-dev-workflow] WARN: transcript_path unavailable, cannot verify code review ran. Continuing." >&2
  echo "$(date -Iseconds) gh-pr-create no-transcript" >> "$LOG_DIR/dev-workflow-warnings.log" 2>/dev/null
  exit 0
fi

if grep -qE "(code-review-local|codex-review-local|code-review:code-review)" "$TRANSCRIPT" 2>/dev/null; then
  exit 0
fi

if [ "${CLICKEON_BYPASS:-0}" = "1" ]; then
  echo "[clickeon-dev-workflow] BYPASS ACTIVE - enforcement disabled this session" >&2
  echo "$(date -Iseconds) gh-pr-create bypass" >> "$LOG_DIR/dev-workflow-bypass.log" 2>/dev/null
  exit 0
fi

printf '\033[33m[clickeon-dev-workflow] WARN:\033[0m `gh pr create` without prior code review.\n' >&2
echo "Recommended: run /codex-review-local or /code-review:code-review first." >&2
echo "Continuing anyway. (Future versions may block.)" >&2
echo "$(date -Iseconds) gh-pr-create no-review" >> "$LOG_DIR/dev-workflow-warnings.log" 2>/dev/null

exit 0
