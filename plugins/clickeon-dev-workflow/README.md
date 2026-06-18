# clickeon-dev-workflow

Standard developer workflow for Clickeon engineers — bundles planning + handoff slash commands and adds gentle warning hooks that nudge the recommended workflow.

## Who needs this

Anyone with the `developer` role on the Clickeon gateway. Other roles (content, qa, sales) do **not** install this plugin.

## What it gives you

### Slash commands

| Command | Purpose |
|---|---|
| `/plan` | Enter planning mode. Produces a structured plan markdown without writing code. |
| `/grill-me` | Adversarial interview about a plan to surface gaps before execution. |
| `/execute` | Implement a plan in a fresh session with verify gates. |
| `/handoff` | Write a handoff document for the next session. |

### Warning hooks (warn-only — never blocks)

| Trigger | Message |
|---|---|
| `/execute` without prior `/grill-me` | "Recommended workflow: /plan -> /grill-me -> /execute. Continuing anyway." |
| `gh pr create` without prior code review | "Recommended: run /codex-review-local first. Continuing anyway." |
| Plugin version older than GitHub latest | "Update available: run /plugin marketplace update." |

Every warning is logged to `~/.claude/logs/dev-workflow-warnings.log`. Daniel reviews these to gauge whether to flip to hard-block in a future version.

## Install

### Claude Code Desktop

```
/plugin marketplace add clickeon/clickeon-skills-plugin
/plugin marketplace update
/plugin install clickeon-dev-workflow@clickeon-skills
```

### Updates

```
/plugin marketplace update
```

The version-check hook will warn at session start if your installed version is behind.

## Escape paths

If a hook is misbehaving and you need it off:

| Method | Effect | Notes |
|---|---|---|
| `/plugin uninstall clickeon-dev-workflow` | Immediate, mid-session | Plugin gone until reinstalled |
| `export CLICKEON_BYPASS=1` then restart Claude Code | Hooks log + warn but never act | Requires session restart — env vars don't propagate to running session |
| `export CLICKEON_DEV_WORKFLOW_DISABLE=1` | Hooks become no-op silently | Use only with Daniel's approval — hides issues |

## What this plugin does NOT do

- Does not modify any of your files
- Does not block any actions (warn-only mode)
- Does not collect telemetry beyond local log files
- Does not fire for Daniel (`USER=danny` self-scope guard)

## Bug reports

Open an issue at https://github.com/clickeon/clickeon-skills-plugin or DM Daniel.
