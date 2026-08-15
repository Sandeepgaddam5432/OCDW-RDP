<#
.SYNOPSIS
    Installs and starts OmniRoute on Windows, then prints the Claude Desktop wiring steps.

.EXAMPLE
    .\install-omniroute.ps1 -AdminPassword 'MyStr0ng!Pass'
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$AdminPassword,

    [switch]$SkipStart
)

$ErrorActionPreference = 'Stop'

Write-Host ''
Write-Host '=== OCDW :: OmniRoute installer ===' -ForegroundColor Cyan
Write-Host ''

# --- 1. Check Node ---------------------------------------------------------
Write-Host '[1/4] Checking Node.js...' -ForegroundColor Yellow
$node = Get-Command node -ErrorAction SilentlyContinue
if (-not $node) {
    throw 'Node.js not found. Install Node 20+ from https://nodejs.org and re-run.'
}

$nodeVersion = (node --version).TrimStart('v')
$nodeMajor = [int]($nodeVersion.Split('.')[0])
if ($nodeMajor -lt 20) {
    throw "Node $nodeVersion found, but 20+ is required. Please upgrade."
}
Write-Host "      Node $nodeVersion OK" -ForegroundColor Green

# --- 2. Install OmniRoute --------------------------------------------------
Write-Host '[2/4] Installing omniroute globally (npm)...' -ForegroundColor Yellow
npm install -g omniroute
if ($LASTEXITCODE -ne 0) { throw 'npm install failed.' }
Write-Host '      Installed' -ForegroundColor Green

# --- 3. Set admin password -------------------------------------------------
Write-Host '[3/4] Setting dashboard admin password...' -ForegroundColor Yellow
if ($AdminPassword -eq 'CHANGEME' -or $AdminPassword.Length -lt 10) {
    throw 'Refusing to continue: pick a password of at least 10 characters and not "CHANGEME".'
}
[Environment]::SetEnvironmentVariable('INITIAL_PASSWORD', $AdminPassword, 'User')
$env:INITIAL_PASSWORD = $AdminPassword
Write-Host '      Stored as a user environment variable' -ForegroundColor Green

# --- 4. Next steps ---------------------------------------------------------
Write-Host '[4/4] Next steps' -ForegroundColor Yellow
Write-Host ''
Write-Host '  Dashboard : http://localhost:20128' -ForegroundColor White
Write-Host '  REST API  : http://localhost:20128/v1' -ForegroundColor White
Write-Host '  MCP (HTTP): http://localhost:20128/api/mcp/stream' -ForegroundColor White
Write-Host ''
Write-Host '  1. Log in to the dashboard and add providers (start with the free ones).'
Write-Host '  2. Create an access key for Claude Desktop.'
Write-Host '  3. Copy config/claude_desktop_config.example.json to:'
Write-Host '       $env:APPDATA\Claude\claude_desktop_config.json'
Write-Host '  4. Fully quit Claude Desktop (tray icon too) and reopen it.'
Write-Host '  5. See docs/02-claude-desktop.md for the gateway option.'
Write-Host ''
Write-Host '  Keep port 20128 bound to localhost. Do NOT expose it to the internet.' -ForegroundColor Red
Write-Host ''

if (-not $SkipStart) {
    Write-Host 'Starting OmniRoute (Ctrl+C to stop)...' -ForegroundColor Cyan
    omniroute
} else {
    Write-Host 'Run "omniroute" when you are ready. Verify with "omniroute doctor".' -ForegroundColor Cyan
}
