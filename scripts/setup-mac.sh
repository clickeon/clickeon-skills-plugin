#!/usr/bin/env bash
#
# Clickeon Skills Plugin — macOS Setup
#
# Sets the CLICKEON_GW_KEY environment variable persistently so the
# clickeon-skills plugin can authenticate against mcp-gw.clickeon.com
# without ever prompting for credentials.
#
# Writes to two places so the variable is visible to apps launched both
# from the terminal AND from Finder/Dock/Spotlight:
#
#   1. ~/.zshrc (or ~/.bash_profile, depending on your shell) for terminal sessions.
#   2. launchctl setenv for GUI apps (Cowork launched from Dock).
#
# Usage:
#   bash scripts/setup-mac.sh
#
# After it finishes:
#   1. Quit Claude Desktop / Cowork / Claude Code completely (Cmd+Q).
#   2. Relaunch — the plugin will pick up the new env var.
#
# To rotate or remove later, re-run this script with --remove.

set -euo pipefail

VAR_NAME="CLICKEON_GW_KEY"

if [[ "${1:-}" == "--remove" ]]; then
  launchctl unsetenv "$VAR_NAME" 2>/dev/null || true
  for rc in "$HOME/.zshrc" "$HOME/.bash_profile" "$HOME/.bashrc"; do
    [[ -f "$rc" ]] || continue
    # Use a temp file to keep behaviour identical across BSD/GNU sed.
    grep -v "^export $VAR_NAME=" "$rc" > "$rc.tmp" && mv "$rc.tmp" "$rc"
  done
  echo "Removed $VAR_NAME from your shell rc files and launchctl env."
  echo "Restart Claude Desktop / Cowork / Claude Code for it to take effect."
  exit 0
fi

echo
echo "Clickeon Skills Plugin — macOS Setup"
echo "------------------------------------"
echo
echo "Paste your Clickeon gateway key (starts with gw_) and press Enter."
echo "The key will not be displayed as you type."
echo

# -s suppresses echo, -p shows a prompt; works in bash and zsh.
read -rsp "Gateway key: " KEY
echo

if [[ -z "$KEY" ]]; then
  echo "No key provided. Aborting." >&2
  exit 1
fi

if [[ "$KEY" != gw_* ]]; then
  echo "Warning: key does not start with 'gw_'. Saving anyway."
  echo "If the plugin fails to connect, double-check the key with Daniel."
fi

# 1. launchctl setenv → visible to GUI apps launched after this command.
launchctl setenv "$VAR_NAME" "$KEY"

# 2. Write to the right shell rc file. Default to .zshrc (macOS default since 10.15).
RC_FILE="$HOME/.zshrc"
if [[ "${SHELL:-}" == */bash ]]; then
  RC_FILE="$HOME/.bash_profile"
fi

# Remove any old export line for this var, then append a fresh one.
if [[ -f "$RC_FILE" ]]; then
  grep -v "^export $VAR_NAME=" "$RC_FILE" > "$RC_FILE.tmp" && mv "$RC_FILE.tmp" "$RC_FILE"
fi
printf '\nexport %s="%s"\n' "$VAR_NAME" "$KEY" >> "$RC_FILE"

echo
echo "Saved $VAR_NAME to:"
echo "  - launchctl (visible to GUI apps next launch)"
echo "  - $RC_FILE (visible to new terminal sessions)"
echo
echo "Next steps:"
echo "  1. Quit Claude Desktop / Cowork / Claude Code completely (Cmd+Q)."
echo "  2. Relaunch — the plugin reads the env var on launch."
echo "  3. Install or reinstall the clickeon-skills plugin."
echo "  4. Test with: /clickeon-skills:logs last week"
echo
echo "If something fails, re-run this script to overwrite the key."
