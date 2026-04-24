---
description: Browse the Clickeon skill catalog for your role. Usage — /skills [role]. Triggers on skills, what can you do, what skills, list skills, browse skills, skill catalog.
argument-hint: [role]
---

# /skills — Browse the Skill Catalog

List skills available to the caller's role via `mcp__gw-skills__list_skills`.

**Arguments**: $ARGUMENTS

## How to respond

1. Parse `$ARGUMENTS` as an optional single word. Accept only: `qa`, `content`, `sales`, `team`, `founder`. Ignore anything else.
2. Call `mcp__gw-skills__list_skills` with `role: $ARGUMENTS` if provided, otherwise no role filter.
3. Group results by `costTier` (free → low → medium → high). Within each group, sort by name.
4. For each skill show: `name`, one-line `description`, top 3 `triggers`, `estimatedMinutes`, `estimatedCostUsd`.
5. End with: "Ask me to run any of these, or call `/skills` with a role like `content` or `qa` to narrow the list."

If a teammate asks for detail on one skill, call `mcp__gw-skills__get_skill_detail` with its `skill_name` and show the full SKILL.md.

## Example

Input: `/skills content`
→ `list_skills(role: "content")` → show the content team's skills.

Input: `/skills`
→ `list_skills()` → show everything the caller can see.
