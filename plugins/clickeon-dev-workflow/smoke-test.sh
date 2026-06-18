#!/usr/bin/env bash
# smoke-test.sh - validates dev-workflow hooks behave correctly.
# Run from plugin root: bash smoke-test.sh
set -u

HOOK_DIR="$(cd "$(dirname "$0")/hooks" && pwd)"
TMP=$(mktemp -d)
trap "rm -rf $TMP" EXIT

PASS=0
FAIL=0

run() {
  local name="$1" expected="$2" payload="$3" env_pairs="$4" hook="$5"
  local out err rc
  err=$(env -i HOME="$HOME" PATH="$PATH" $env_pairs bash "$hook" <<< "$payload" 2>&1 >/dev/null)
  rc=$?
  case "$expected" in
    "silent-allow")
      if [ "$rc" -eq 0 ] && [ -z "$err" ]; then PASS=$((PASS+1)); echo "PASS: $name"; else FAIL=$((FAIL+1)); echo "FAIL: $name (rc=$rc, stderr=$err)"; fi ;;
    "warn-allow")
      if [ "$rc" -eq 0 ] && [ -n "$err" ]; then PASS=$((PASS+1)); echo "PASS: $name"; else FAIL=$((FAIL+1)); echo "FAIL: $name (rc=$rc, stderr=$err)"; fi ;;
    "any-allow")
      if [ "$rc" -eq 0 ]; then PASS=$((PASS+1)); echo "PASS: $name"; else FAIL=$((FAIL+1)); echo "FAIL: $name (rc=$rc)"; fi ;;
  esac
}

# Build fixture transcripts
GRILL_TS="$TMP/grill.jsonl"
NOGRILL_TS="$TMP/nogrill.jsonl"
REVIEW_TS="$TMP/review.jsonl"
NOREVIEW_TS="$TMP/noreview.jsonl"
echo '{"role":"user","content":"/grill-me my-plan"}' > "$GRILL_TS"
echo '{"role":"user","content":"hello"}' > "$NOGRILL_TS"
echo '{"role":"user","content":"/codex-review-local"}' > "$REVIEW_TS"
echo '{"role":"user","content":"hello"}' > "$NOREVIEW_TS"

echo "=== Hook 1: warn-execute-without-grill.sh ==="

# Daniel self-scope
run "self-scope (USER=danny)" "silent-allow" \
  "{\"prompt\":\"/execute foo\",\"transcript_path\":\"$NOGRILL_TS\"}" \
  "USER=danny" \
  "$HOOK_DIR/warn-execute-without-grill.sh"

# Not /execute - should silent allow
run "non-execute prompt" "silent-allow" \
  "{\"prompt\":\"hello world\",\"transcript_path\":\"$NOGRILL_TS\"}" \
  "USER=abolfazi" \
  "$HOOK_DIR/warn-execute-without-grill.sh"

# /execute with prior grill - silent allow
run "/execute after grill" "silent-allow" \
  "{\"prompt\":\"/execute plan.md\",\"transcript_path\":\"$GRILL_TS\"}" \
  "USER=abolfazi" \
  "$HOOK_DIR/warn-execute-without-grill.sh"

# /execute without grill - warn allow
run "/execute no grill" "warn-allow" \
  "{\"prompt\":\"/execute plan.md\",\"transcript_path\":\"$NOGRILL_TS\"}" \
  "USER=abolfazi" \
  "$HOOK_DIR/warn-execute-without-grill.sh"

# /execute missing transcript - warn allow (warn-only mode)
run "/execute missing transcript" "warn-allow" \
  "{\"prompt\":\"/execute plan.md\"}" \
  "USER=abolfazi" \
  "$HOOK_DIR/warn-execute-without-grill.sh"

# /execute with bypass - warn (bypass active message) but allow
run "/execute with bypass" "warn-allow" \
  "{\"prompt\":\"/execute plan.md\",\"transcript_path\":\"$NOGRILL_TS\"}" \
  "USER=abolfazi CLICKEON_BYPASS=1" \
  "$HOOK_DIR/warn-execute-without-grill.sh"

# Disable env - silent allow
run "/execute with DISABLE=1" "silent-allow" \
  "{\"prompt\":\"/execute plan.md\",\"transcript_path\":\"$NOGRILL_TS\"}" \
  "USER=abolfazi CLICKEON_DEV_WORKFLOW_DISABLE=1" \
  "$HOOK_DIR/warn-execute-without-grill.sh"

echo ""
echo "=== Hook 2: warn-pr-without-review.sh ==="

# Daniel self-scope
run "self-scope (USER=danny)" "silent-allow" \
  "{\"tool_input\":{\"command\":\"gh pr create --title foo\"},\"transcript_path\":\"$NOREVIEW_TS\"}" \
  "USER=danny" \
  "$HOOK_DIR/warn-pr-without-review.sh"

# Non-gh-pr-create - silent allow
run "non gh-pr-create" "silent-allow" \
  "{\"tool_input\":{\"command\":\"ls -la\"},\"transcript_path\":\"$NOREVIEW_TS\"}" \
  "USER=abolfazi" \
  "$HOOK_DIR/warn-pr-without-review.sh"

# gh pr edit - should NOT block
run "gh pr edit" "silent-allow" \
  "{\"tool_input\":{\"command\":\"gh pr edit 123 --add-label bug\"},\"transcript_path\":\"$NOREVIEW_TS\"}" \
  "USER=abolfazi" \
  "$HOOK_DIR/warn-pr-without-review.sh"

# gh pr create with prior review - silent allow
run "gh pr create after review" "silent-allow" \
  "{\"tool_input\":{\"command\":\"gh pr create --title foo\"},\"transcript_path\":\"$REVIEW_TS\"}" \
  "USER=abolfazi" \
  "$HOOK_DIR/warn-pr-without-review.sh"

# gh pr create without review - warn allow
run "gh pr create no review" "warn-allow" \
  "{\"tool_input\":{\"command\":\"gh pr create --title foo\"},\"transcript_path\":\"$NOREVIEW_TS\"}" \
  "USER=abolfazi" \
  "$HOOK_DIR/warn-pr-without-review.sh"

echo ""
echo "=== Hook 3: version-check.sh ==="

# Daniel self-scope
run "self-scope (USER=danny)" "silent-allow" "{}" \
  "USER=danny" "$HOOK_DIR/version-check.sh"

# Disable
run "DISABLE=1" "silent-allow" "{}" \
  "USER=abolfazi CLICKEON_DEV_WORKFLOW_DISABLE=1" "$HOOK_DIR/version-check.sh"

# Normal run - either silent (offline / cached current) or warn (behind). Both acceptable.
run "normal session start" "any-allow" "{}" \
  "USER=abolfazi" "$HOOK_DIR/version-check.sh"

echo ""
echo "=== Result: $PASS passed, $FAIL failed ==="
exit $FAIL
