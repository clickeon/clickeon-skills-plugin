---
description: Search the Clickeon Obsidian vault. Usage — /vault <query> [folder]. Triggers on vault, search notes, find note, check the vault, what do we have on, look through notes.
argument-hint: <query> [folder]
---

# /vault — Search the Obsidian Vault

Run a grep-based search across the Clickeon Obsidian vault via `mcp__gw-vault__search_vault`.

**Arguments**: $ARGUMENTS

## How to respond

1. Parse `$ARGUMENTS` into `query` (required) and optional `folder` (second word, if it matches one of: `Clients`, `Sites`, `Intel`, `Decisions`, `Daily`, `Research`, `Strategy`, `Founder-AI-OS`). Anything beyond the first two words is part of the query.
2. Call `mcp__gw-vault__search_vault` with the parsed `query` and `folder`. Set `max_results: 20`.
3. For each hit, show: note path, a 2-line excerpt from the match context, and the modified date.
4. Offer to `read_vault_note` on the most relevant hit if the teammate wants the full note.

If no results: suggest 1-2 alternate search terms and offer to re-run.

## Example

Input: `/vault pippenguin kinsta Sites`
→ `search_vault(query: "pippenguin kinsta", folder: "Sites")` → list matches.

Input: `/vault AI citation`
→ `search_vault(query: "AI citation")` → list matches across the whole vault.
