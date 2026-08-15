# Nemp Memory Plugin Sync Script
# Syncs development files to BOTH Claude Code marketplace and cache folders

# Source: this repository (the folder containing this script)
$RepoRoot = $PSScriptRoot
$SourceCommands = Join-Path $RepoRoot "commands"
$SourceHooks = Join-Path $RepoRoot ".claude-plugin\hooks"
$SourcePluginJson = Join-Path $RepoRoot ".claude-plugin\plugin.json"

# Version comes from plugin.json so the cache path never goes stale
$PluginVersion = (Get-Content $SourcePluginJson -Raw | ConvertFrom-Json).version

# Destination folders (current user's Claude Code install)
$ClaudeRoot = Join-Path $env:USERPROFILE ".claude\plugins"
$MarketplaceRoot = Join-Path $ClaudeRoot "marketplaces\nemp-memory"
$CacheRoot = Join-Path $ClaudeRoot "cache\nemp-memory\nemp\$PluginVersion"

$MarketplaceCommands = Join-Path $MarketplaceRoot "commands"
$MarketplaceHooks = Join-Path $MarketplaceRoot ".claude-plugin\hooks"
$MarketplacePlugin = Join-Path $MarketplaceRoot ".claude-plugin\plugin.json"
$CacheCommands = Join-Path $CacheRoot "commands"
$CacheHooks = Join-Path $CacheRoot ".claude-plugin\hooks"
$CachePlugin = Join-Path $CacheRoot ".claude-plugin\plugin.json"

Write-Host "=== Nemp Memory Plugin Sync ===" -ForegroundColor Cyan
Write-Host ""

# Ensure all destination directories exist before copying
$allDirs = @(
    $MarketplaceCommands,
    $MarketplaceHooks,
    (Split-Path $MarketplacePlugin),
    $CacheCommands,
    $CacheHooks,
    (Split-Path $CachePlugin)
)
foreach ($dir in $allDirs) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
    }
}

# Sync commands folder
Write-Host "Syncing commands..." -ForegroundColor Yellow
$commandFiles = Get-ChildItem -Path $SourceCommands -File
foreach ($file in $commandFiles) {
    Copy-Item -Path $file.FullName -Destination $MarketplaceCommands -Force
    Copy-Item -Path $file.FullName -Destination $CacheCommands -Force
    Write-Host "  Copied: $($file.Name)" -ForegroundColor Green
}
Write-Host "Commands synced: $($commandFiles.Count) files to marketplace + cache" -ForegroundColor Cyan
Write-Host ""

# Sync hooks folder
Write-Host "Syncing hooks..." -ForegroundColor Yellow
if (Test-Path $SourceHooks) {
    $hookFiles = Get-ChildItem -Path $SourceHooks -File
    foreach ($file in $hookFiles) {
        Copy-Item -Path $file.FullName -Destination $MarketplaceHooks -Force
        Copy-Item -Path $file.FullName -Destination $CacheHooks -Force
        Write-Host "  Copied: $($file.Name)" -ForegroundColor Green
    }
    Write-Host "Hooks synced: $($hookFiles.Count) files to marketplace + cache" -ForegroundColor Cyan
} else {
    Write-Host "  No hooks folder found at source" -ForegroundColor Gray
}

Write-Host ""
# Sync plugin.json
Write-Host "Syncing plugin.json..." -ForegroundColor Yellow
Copy-Item -Path $SourcePluginJson -Destination $MarketplacePlugin -Force
Copy-Item -Path $SourcePluginJson -Destination $CachePlugin -Force
Write-Host "  Copied: plugin.json to marketplace + cache" -ForegroundColor Green
Write-Host ""

Write-Host "=== Sync Complete ===" -ForegroundColor Cyan
Write-Host "  Marketplace: $MarketplaceRoot" -ForegroundColor Gray
Write-Host "  Cache: $CacheRoot" -ForegroundColor Gray
