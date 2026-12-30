# Installs uv, clones blender-mcp, syncs Python deps, and writes .cursor/mcp.json for Mare.
# Run from PowerShell:  Set-Location C:\Dev\mare; .\scripts\install-blender-mcp.ps1
$ErrorActionPreference = "Stop"

$RepoRoot = if ($PSScriptRoot) { (Resolve-Path (Join-Path $PSScriptRoot "..")).Path } else { Get-Location }
$VendorRoot = Join-Path $RepoRoot "vendor\blender-mcp"
$McpDir = Join-Path $VendorRoot "mcp"

function Ensure-Uv {
    if (Get-Command uv -ErrorAction SilentlyContinue) { return }
    Write-Host "Installing uv..."
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        winget install --id astral-sh.uv -e --accept-package-agreements --accept-source-agreements
    } else {
        irm https://astral.sh/uv/install.ps1 | iex
    }
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "User") + ";" + $env:Path
    if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
        throw "uv not on PATH after install. Open a new PowerShell window and re-run this script."
    }
}

function Ensure-BlenderMcpRepo {
    if (Test-Path (Join-Path $McpDir "pyproject.toml")) { return }
    New-Item -ItemType Directory -Force -Path (Split-Path $VendorRoot) | Out-Null
    $urls = @(
        "https://projects.blender.org/lab/blender_mcp.git",
        "https://github.com/soundkitchen/blender-mcp.git"
    )
    foreach ($url in $urls) {
        Write-Host "Cloning blender-mcp from $url ..."
        try {
            git clone --depth 1 $url $VendorRoot
            if (Test-Path (Join-Path $McpDir "pyproject.toml")) { return }
        } catch {
            Write-Warning "Clone failed: $_"
            if (Test-Path $VendorRoot) { Remove-Item -Recurse -Force $VendorRoot }
        }
    }
    throw "Could not clone blender-mcp from official or GitHub mirror."
}

Ensure-Uv
Ensure-BlenderMcpRepo

Write-Host "Syncing Python environment (uv sync)..."
Push-Location $McpDir
try {
    uv sync
} finally {
    Pop-Location
}

$cursorDir = Join-Path $RepoRoot ".cursor"
New-Item -ItemType Directory -Force -Path $cursorDir | Out-Null
$mcpJsonPath = Join-Path $cursorDir "mcp.json"

$mcpConfig = @"
{
  "mcpServers": {
    "blender": {
      "command": "uv",
      "args": [
        "--directory",
        "$($McpDir -replace '\\', '\\\\')",
        "run",
        "blender-mcp"
      ]
    }
  }
}
"@
Set-Content -Path $mcpJsonPath -Value $mcpConfig -Encoding utf8

Write-Host ""
Write-Host "Done."
Write-Host "  MCP Python env: $McpDir"
Write-Host "  Cursor config:  $mcpJsonPath"
Write-Host ""
Write-Host "Next (manual in Blender 5.1+):"
Write-Host "  1. Install the MCP add-on from https://www.blender.org/lab/mcp-server/"
Write-Host "  2. Enable it under Edit > Preferences > Add-ons"
Write-Host "  3. Or from this repo: uv --directory `"$McpDir`" run blender-mcp install-addon"
Write-Host ""
Write-Host "Self-hosted Cursor worker: restart agent worker after mcp.json changes."