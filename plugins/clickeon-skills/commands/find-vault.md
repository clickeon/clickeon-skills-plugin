---
description: Use when Daniel asks to find, look up, search, or dig up anything in the Obsidian vault. Smart router that auto-scopes to the right folder from query signals and asks before running broad or expensive (LightRAG) searches. Triggers on find X, can you find, look through logs, look up in notes, search vault, dig up, search for in vault, where did we, history of, notes on, previously.
argument-hint: <query>
---

# /find-vault — Smart Vault Search with Scope Gate

Searches the Clickeon Obsidian vault. Auto-detects scope from query signals. **Asks Daniel before running broad or expensive searches** so he never gets surprised by a 30-second LightRAG call he didn't want.

Uses two underlying tools:
- `mcp__gw-vault__search_vault` — fast grep across vault folders
- `/lightrag-query` — cross-note synthesis via the knowledge graph (slower, may be ~30 min stale)

**Arguments**: $ARGUMENTS

## How to respond

### Step 1 — Classify scope from query signals

Read `$ARGUMENTS` and pick a scope using the table below. The goal: most queries route silently to the right folder. Only truly broad queries trigger the gate in Step 3.

| Signal in query | Scope | Folder(s) |
|---|---|---|
| "logs", "yesterday", "recent", "last week", "previously", "what did we do", date pattern (YYYY-MM-DD) | **scoped** | `Daily` |
| Named client (pippenguin, tradelize, propfundreview, wbb, etc.) | **scoped** | `Clients` |
| Domain name (anything.com, anything.net) or "site X" | **scoped** | `Sites` |
| "decision", "why did we", "we agreed", "decided to", "where did we" | **scoped** | `Decisions` |
| "intel on", "research on", "industry", "competitor" | **scoped** | `Intel`, `Research` |
| "skill", "agent", "command", "plugin" | **scoped** | `Strategy/Skills` |
| "founder", "OS", "personal" | **scoped** | `Founder-AI-OS` |
| No scope signal — generic "find anything about X", "notes on X", "project X", "meeting X", "PRD/spec X", "history of X" | **UNSCOPED** | (gate triggers) |

### Step 2 — If scoped: run silently

Call `mcp__gw-vault__search_vault` with the inferred `folder` and `max_results: 15`. Skip to Step 4.

### Step 3 — If UNSCOPED: ask Daniel first

Present this exact menu and wait for his choice:

```
Query: "<echo $ARGUMENTS>"
No clear scope signal. Pick search scope:
  1. Full vault grep (all folders)
  2. Daily logs only
  3. Specific folder — Clients / Sites / Intel / Decisions / Research / Strategy (or Strategy/Skills) / Founder-AI-OS
  4. LightRAG synthesis (~30s, may be 30 min stale — best for cross-note themes)
  5. Full vault grep + LightRAG (heaviest, most thorough)
```

Honor his pick:
- 1 → `mcp__gw-vault__search_vault` no folder filter
- 2 → folder `Daily`
- 3 → ask which folder, then run
- 4 → invoke `/lightrag-query` with the original `$ARGUMENTS`
- 5 → run grep AND LightRAG in parallel, present synthesis on top

### Step 4 — Format results

For each grep hit show:
- Note path (clickable)
- 2-line excerpt around the match
- Modified date

Sort `Daily/` results filename-descending (recent first). Cap at top 15. After the list, offer to `read_vault_note` on the most relevant hit.

If LightRAG was used: put its synthesis paragraph **above** the grep hits, labeled **"LightRAG synthesis:"**. Note the staleness window in italics underneath.

### Step 5 — If zero hits

Suggest 2 alternate search terms (synonyms, broader phrasing, or a different scope) and offer to re-run with the user's pick. Do NOT silently widen the scope without asking.

## Examples

**Scoped (silent, no prompt):**

- `/find-vault pippenguin kinsta migration` → `Clients` folder, grep
- `/find-vault what did we decide about auth rewrite` → `Decisions` folder, grep
- `/find-vault look through logs for VPS deploys` → `Daily` folder, grep
- `/find-vault xauusd-chart-live news fix` → `Sites` folder, grep

**Unscoped (gate triggers):**

- `/find-vault anything about token caching` → menu appears
- `/find-vault find me everything we've done with Notion` → menu appears
- `/find-vault dig up our thinking on AI citations` → menu appears (cross-note theme — LightRAG likely the right pick)

## Gotchas

- **LightRAG staleness**: the knowledge graph syncs roughly every 30 minutes. If Daniel says "including today's work", "latest", or "up to now", offer to run `/lightrag-sync` first — don't silently return stale results.
- **gw-vault MCP error**: if `mcp__gw-vault__search_vault` returns a non-zero error code or throws, surface the error verbatim and ask Daniel how to proceed. Never silently fall back to direct file reads. (An empty `[]` with no error is NOT a failure — it's a valid zero-result; handle it via Step 5.)
- **gw-vault MCP not loaded**: if the tool isn't in the current session's tool list at all, tell Daniel the gw-vault MCP server isn't loaded and suggest restarting with it active. Do NOT attempt fallback file reads.
- **Competing folder signals — tie-break rule**: when the query contains TWO or more signals of equal specificity (e.g. "client logs about pippenguin" — Daily vs. Clients; "research on Tradelize" — Research vs. Clients), do NOT pick silently. Run the gate (Step 3) and let Daniel choose. Only auto-route when one signal is clearly more specific (e.g. "decision about pippenguin" → Decisions wins because it's more specific than the Clients signal).
- **Folder not in standard list**: if Daniel asks for a folder name not in the table (e.g. "Archive", "Inbox"), pass it through to `search_vault` as-is — the MCP will return empty if the folder doesn't exist, which is the correct signal.
- **LightRAG unreachable**: if `/lightrag-query` fails (tunnel down, server down), surface the failure to Daniel and ask whether to fall back to grep-only or abort. Never silently degrade — Daniel needs to know the synthesis layer was missing.
- **Massive result sets**: `max_results: 15` is the cap. If grep hits the cap and Daniel needs more, suggest narrowing the query rather than raising the cap (more results = more context bloat).
- **Conflicts with /vault and /logs**: those are explicit single-purpose commands. `/find-vault` is the smart router. Don't replace them — they're faster when Daniel already knows the scope.

## Related Skills

- `/vault <query> [folder]` — direct grep, requires Daniel to specify the folder. Faster when scope is already known.
- `/logs <query>` — hardcoded to `Daily` folder, recent-first sort. Use directly when Daniel only wants session logs.
- `/lightrag-query <query>` — raw LightRAG synthesis with no scope gate. Use directly when Daniel explicitly asks for cross-note thematic analysis.
- `/find-vault` (this skill) — smart router on top of all three. Use as the default when Daniel's intent isn't pre-scoped.

## Why this exists

`/vault` requires Daniel to know the folder. `/logs` is hardcoded to Daily. `/lightrag-query` always runs the heavy synthesis. This skill bridges them — auto-routes when scope is obvious, asks before running anything heavy. Built so Daniel can say "find X" naturally and get fast scoped results most of the time, with one extra round-trip only when the query is genuinely broad.
