# clickeon-skills

Claude Code plugin for the Clickeon team. Gives every teammate:

1. **Vault knowledge access** (Priority #1) — grep + read the Clickeon Obsidian vault directly from Claude Code. Find client history, past decisions, session logs, and research without hunting through files.
2. **Skill discovery** (Priority #2) — browse the catalog of 100+ Clickeon skills available to your role, see triggers, cost, and duration, and run any of them.

All traffic routes through `mcp-gw.clickeon.com` using your personal gateway key. Role-enforced at the gateway — you only see what your role allows.

## Install

Requires Claude Code Desktop (Mac/Windows app) or the Claude Code CLI. Cowork (claude.ai/code web sessions), IDE extensions, and mobile do not support the `/plugin` command.

```bash
/plugin marketplace add clickeon/clickeon-skills-plugin
/plugin install clickeon-skills@clickeon-skills
```

On install you'll be prompted for a **gateway key**. Ask Daniel for yours. The key is stored securely (`sensitive: true`) and is never written to a config file in plaintext.

## What's inside

- **`gw-vault` MCP** — search and read the Obsidian vault (read-only)
  - `search_vault(query, folder?, max_results?)`
  - `read_vault_note(path)`
  - `list_vault_folder(folder?, recursive?)`
- **`gw-skills` MCP** — skill catalog discovery
  - `list_skills(role?)`
  - `get_skill_detail(skill_name, include_references?)`
- **`knowledge-router` skill** — vault-first routing contract. Claude auto-searches the vault before answering any substantive question.
- **Slash commands**:
  - `/vault <query> [folder]` — search the vault directly
  - `/logs <query>` — filter to daily session logs only
  - `/skills [role]` — browse the skill catalog

## How to use it

Ask questions in plain English. Examples:

- "What client work have we done on forex broker reviews?" → `knowledge-router` searches `Clients/` and `Sites/` automatically
- "What did Daniel decide about AI citation strategy?" → searches `Decisions/`
- "Summarize the Paperclip attribution bug fix" → searches `Sites/` + `Daily/`, reads, summarizes
- "Write me an article about USDJPY" → searches vault for past USDJPY context, THEN routes to the `content-create` skill

For manual browsing, use the slash commands above.

## Role scoping

Your gateway key maps to a role (`qa`, `content`, `sales`, `team`, `founder`). The gateway enforces which MCPs and skills you can access:

| Role | Vault | Skills | Typical use |
|------|-------|--------|-------------|
| `qa` | read | QA-filtered | Anushree |
| `content` | read | content-team | Sikrity |
| `sales` | read | sales-scoped | Mohammad |
| `team` | read | team-scoped | Agents |
| `founder` | read | all | Daniel |

You cannot bypass the gateway from this plugin. Writes to the vault go through Git on Daniel's side, not through this plugin.

## Security

- Your gateway key is stored as `sensitive: true` in Claude Code's user config and never committed anywhere
- All traffic is HTTPS to `mcp-gw.clickeon.com` (Cloudflare tunnel)
- Gateway validates role before spawning any MCP server
- No Paperclip credentials or production deploy keys are exposed by this plugin

## Troubleshooting

- **401 on vault or skills calls** → your gateway key is wrong. Re-run the install flow and paste the key Daniel gave you.
- **`Connection closed` on a tool** → retry once; if it persists, ping Daniel.
- **Vault search returns nothing** → try broader terms; the search is grep-based, not semantic.
- **Can't find a skill you know exists** → call `/skills` with no role filter; the default role filter may be hiding it.

## What this plugin does NOT do

- No writes to the vault (teammate access is read-only by design)
- No access to Paperclip agent operations
- No LightRAG semantic search (Daniel-only today — may be added later)
- No Cowork / Claude Code Web / mobile support — those environments don't run the `/plugin` command

## Support

Ping Daniel in Slack `#clickeon-team` or file an issue in this repo.

## License

MIT
