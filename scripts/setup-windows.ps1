# Clickeon Skills Plugin — Windows Setup
#
# Sets the CLICKEON_GW_KEY environment variable persistently in your Windows
# user profile so the clickeon-skills plugin can authenticate against
# mcp-gw.clickeon.com without ever prompting you for credentials.
#
# Usage (PowerShell, no admin needed):
#   ./scripts/setup-windows.ps1
#
# After it finishes:
#   1. Close every Claude Desktop / Cowork / Claude Code window.
#   2. Reopen — the plugin will pick up the new env var on next launch.
#
# To rotate or remove the key later, re-run this script (or run it with -Remove).

[CmdletBinding()]
param(
    [switch]$Remove
)

$ErrorActionPreference = 'Stop'
$VarName = 'CLICKEON_GW_KEY'

if ($Remove) {
    [System.Environment]::SetEnvironmentVariable($VarName, $null, 'User')
    Write-Host "Removed $VarName from your User environment." -ForegroundColor Yellow
    Write-Host "Restart Claude Desktop / Cowork / Claude Code for it to take effect."
    exit 0
}

Write-Host ""
Write-Host "Clickeon Skills Plugin — Windows Setup" -ForegroundColor Cyan
Write-Host "----------------------------------------"
Write-Host ""
Write-Host "Paste your Clickeon gateway key (starts with gw_) and press Enter."
Write-Host "The key will not be displayed as you type."
Write-Host ""

$secureKey = Read-Host "Gateway key" -AsSecureString
$bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureKey)
$key = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
[System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)

if ([string]::IsNullOrWhiteSpace($key)) {
    Write-Host "No key provided. Aborting." -ForegroundColor Red
    exit 1
}

if ($key -notlike 'gw_*') {
    Write-Host ""
    Write-Host "Warning: key does not start with 'gw_'. Saving anyway." -ForegroundColor Yellow
    Write-Host "If the plugin fails to connect, double-check the key with Daniel." -ForegroundColor Yellow
}

[System.Environment]::SetEnvironmentVariable($VarName, $key, 'User')

Write-Host ""
Write-Host "Saved $VarName to your User environment." -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Close every open Claude Desktop / Cowork / Claude Code window."
Write-Host "  2. Reopen — the plugin reads the env var on launch."
Write-Host "  3. Install or reinstall the clickeon-skills plugin."
Write-Host "  4. Test with: /clickeon-skills:logs last week"
Write-Host ""
Write-Host "If something fails, re-run this script to overwrite the key."
