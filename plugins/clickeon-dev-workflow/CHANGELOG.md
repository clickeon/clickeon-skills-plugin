# Changelog

## 0.1.0 — 2026-04-29

Initial release.

- Bundle slash commands: `/plan`, `/grill-me`, `/execute`, `/handoff`
- Add SessionStart hook: `version-check.sh` — warns when installed version is behind GitHub latest, 24h cached
- Add UserPromptSubmit hook: `warn-execute-without-grill.sh` — warns when `/execute` runs without prior `/grill-me`
- Add PreToolUse(Bash) hook: `warn-pr-without-review.sh` — warns when `gh pr create` runs without prior code review
- Warn-only mode (no blocking)
- Self-scope guard: hooks no-op for `USER=danny` and when `CLICKEON_DEV_WORKFLOW_DISABLE=1`
- Bypass: `CLICKEON_BYPASS=1` (session-restart required)
- Logs: `~/.claude/logs/dev-workflow-warnings.log`, `~/.claude/logs/dev-workflow-bypass.log`
