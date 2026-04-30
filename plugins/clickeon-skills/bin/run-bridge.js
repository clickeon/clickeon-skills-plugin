#!/usr/bin/env node
/**
 * clickeon-skills bridge runner.
 *
 * Why this wrapper exists: the Claude Cowork plugin runtime does not
 * substitute ${ENV_VAR} or ${user_config.X} placeholders in MCP server
 * `args` / `env` / `--header` values the way Claude Code CLI does. The
 * Connectors panel shows the raw template string instead of the resolved
 * value, and the spawned mcp-remote child receives the literal `${...}`
 * string in its Authorization header.
 *
 * This wrapper sidesteps Cowork's substitution layer entirely. Cowork
 * spawns this wrapper as the plugin's MCP "command"; the wrapper reads
 * CLICKEON_GW_KEY straight from `process.env` (OS-level inheritance,
 * which Cowork DOES respect) and execs mcp-remote with the resolved
 * Authorization header. Same key, same Bearer auth, no template strings.
 *
 * Usage (called by the plugin manifest, not by humans):
 *   node run-bridge.js <server>
 * where <server> is one of: vault, skill_loader.
 */

'use strict';

const { spawn } = require('child_process');

const SERVER = process.argv[2];
const ALLOWED = new Set(['vault', 'skill_loader']);

if (!SERVER || !ALLOWED.has(SERVER)) {
  process.stderr.write(
    `[clickeon-skills] run-bridge.js: missing or invalid server arg ` +
    `(got "${SERVER || ''}", expected one of: ${[...ALLOWED].join(', ')}).\n`,
  );
  process.exit(2);
}

const KEY = process.env.CLICKEON_GW_KEY;
if (!KEY || KEY.trim().length === 0) {
  process.stderr.write(
    `[clickeon-skills] CLICKEON_GW_KEY environment variable is not set.\n` +
    `Run scripts/setup-windows.ps1 (Windows) or scripts/setup-mac.sh (macOS) ` +
    `from the clickeon-skills-plugin repo, then fully quit and relaunch ` +
    `Claude Cowork / Claude Code so the new env var is inherited.\n`,
  );
  process.exit(3);
}

const url = `https://mcp-gw.clickeon.com/mcp-sse/${SERVER}/sse`;
const header = `Authorization: Bearer ${KEY.trim()}`;

const child = spawn(
  'npx',
  ['-y', 'mcp-remote', url, '--header', header],
  { stdio: 'inherit', shell: process.platform === 'win32' },
);

child.on('error', (err) => {
  process.stderr.write(
    `[clickeon-skills] failed to launch npx mcp-remote: ${err.message}\n`,
  );
  process.exit(4);
});

child.on('exit', (code, signal) => {
  if (signal) {
    process.kill(process.pid, signal);
    return;
  }
  process.exit(code === null ? 1 : code);
});
