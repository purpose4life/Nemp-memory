# Nemp Memory Plugin Sync Script
# Syncs development files to BOTH Claude Code marketplace and cache folders

$ErrorActionPreference = "Stop"

$SourceCommands = "C:\Users\SukinShetty\Nemp-memory\commands"
$SourceHooks = "C:\Users\SukinShetty\Nemp-memory\.claude-plugin\hooks"
$SourcePluginJson = "C:\Users\SukinShetty\Nemp-memory\.claude-plugin\plugin.json"

# Destination folders
$MarketplaceCommands = "C:\Users\SukinShetty\.claude\plugins\marketplaces\nemp-memory\commands"
$MarketplaceHooks = "C:\Users\SukinShetty\.claude\plugins\marketplaces\nemp-memory\.claude-plugin\hooks"
$MarketplacePlugin = "C:\Users\SukinShetty\.claude\plugins\marketplaces\nemp-memory\.claude-plugin\plugin.json"
$CacheCommands = "C:\Users\SukinShetty\.claude\plugins\cache\nemp-memory\nemp\0.3.0\commands"
$CacheHooks = "C:\Users\SukinShetty\.claude\plugins\cache\nemp-memory\nemp\0.3.0\.claude-plugin\hooks"
$CachePlugin = "C:\Users\SukinShetty\.claude\plugins\cache\nemp-memory\nemp\0.3.0\.claude-plugin\plugin.json"

$failures = New-Object System.Collections.Generic.List[string]

function Copy-Tracked {
    param(
        [string]$Path,
        [string]$Destination
    )
    try {
        Copy-Item -Path $Path -Destination $Destination -Force -ErrorAction Stop
        return $true
    } catch {
        $message = "Failed to copy '$Path' to '$Destination': $($_.Exception.Message)"
        Write-Host "  ERROR: $message" -ForegroundColor Red
        $failures.Add($message)
        return $false
    }
}

Write-Host "=== Nemp Memory Plugin Sync ===" -ForegroundColor Cyan
Write-Host ""

# Verify sources before touching any destination
if (-not (Test-Path $SourceCommands)) {
    Write-Host "ERROR: Source commands folder not found: $SourceCommands" -ForegroundColor Red
    exit 1
}
if (-not (Test-Path $SourcePluginJson)) {
    Write-Host "ERROR: Source plugin.json not found: $SourcePluginJson" -ForegroundColor Red
    exit 1
}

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
        try {
            New-Item -ItemType Directory -Force -Path $dir -ErrorAction Stop | Out-Null
        } catch {
            Write-Host "ERROR: Could not create destination folder '$dir': $($_.Exception.Message)" -ForegroundColor Red
            exit 1
        }
    }
}

# Sync commands folder
Write-Host "Syncing commands..." -ForegroundColor Yellow
$commandFiles = Get-ChildItem -Path $SourceCommands -File
$commandsCopied = 0
foreach ($file in $commandFiles) {
    $ok = (Copy-Tracked -Path $file.FullName -Destination $MarketplaceCommands)
    $ok = (Copy-Tracked -Path $file.FullName -Destination $CacheCommands) -and $ok
    if ($ok) {
        $commandsCopied++
        Write-Host "  Copied: $($file.Name)" -ForegroundColor Green
    }
}
Write-Host "Commands synced: $commandsCopied/$($commandFiles.Count) files to marketplace + cache" -ForegroundColor Cyan
Write-Host ""

# Sync hooks folder
Write-Host "Syncing hooks..." -ForegroundColor Yellow
if (Test-Path $SourceHooks) {
    $hookFiles = Get-ChildItem -Path $SourceHooks -File
    $hooksCopied = 0
    foreach ($file in $hookFiles) {
        $ok = (Copy-Tracked -Path $file.FullName -Destination $MarketplaceHooks)
        $ok = (Copy-Tracked -Path $file.FullName -Destination $CacheHooks) -and $ok
        if ($ok) {
            $hooksCopied++
            Write-Host "  Copied: $($file.Name)" -ForegroundColor Green
        }
    }
    Write-Host "Hooks synced: $hooksCopied/$($hookFiles.Count) files to marketplace + cache" -ForegroundColor Cyan
} else {
    Write-Host "  No hooks folder found at source" -ForegroundColor Gray
}

Write-Host ""
# Sync plugin.json
Write-Host "Syncing plugin.json..." -ForegroundColor Yellow
$pluginOk = (Copy-Tracked -Path $SourcePluginJson -Destination $MarketplacePlugin)
$pluginOk = (Copy-Tracked -Path $SourcePluginJson -Destination $CachePlugin) -and $pluginOk
if ($pluginOk) {
    Write-Host "  Copied: plugin.json to marketplace + cache" -ForegroundColor Green
}
Write-Host ""

if ($failures.Count -gt 0) {
    Write-Host "=== Sync FAILED: $($failures.Count) error(s) ===" -ForegroundColor Red
    foreach ($failure in $failures) {
        Write-Host "  - $failure" -ForegroundColor Red
    }
    exit 1
}

Write-Host "=== Sync Complete ===" -ForegroundColor Cyan
Write-Host "  Marketplace: ~/.claude/plugins/marketplaces/nemp-memory/" -ForegroundColor Gray
Write-Host "  Cache: ~/.claude/plugins/cache/nemp-memory/nemp/0.3.0/" -ForegroundColor Gray
exit 0
