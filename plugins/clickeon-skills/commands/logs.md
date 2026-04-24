---
description: Search Daniel's daily session logs. Usage — /logs <query>. Triggers on logs, daily logs, session logs, my notes, what did we do yesterday, recent work, what did I log.
argument-hint: <query>
---

# /logs — Search Daily Session Logs

Filter vault search to the `Daily/` folder only — recent-first — via `mcp__gw-vault__search_vault`.

**Arguments**: $ARGUMENTS

## How to respond

1. Treat the entire `$ARGUMENTS` string as the `query`.
2. Call `mcp__gw-vault__search_vault` with `query: "$ARGUMENTS"`, `folder: "Daily"`, `max_results: 15`.
3. Sort results by filename descending (Daily notes are named `YYYY-MM-DD-<session>.md`, so reverse-lex sort = recent-first).
4. Show the top 10 with: date, session name, and a 2-line excerpt.
5. Offer to `read_vault_note` on any hit the teammate picks.

If no hits: suggest broader terms or ask whether they meant a specific date range.

## Example

Input: `/logs gateway`
→ `search_vault(query: "gateway", folder: "Daily")` → list recent daily notes mentioning the gateway.
