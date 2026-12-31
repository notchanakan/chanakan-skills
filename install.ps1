# Installs the plugins in plugins.txt and the skills in skills.txt from their original authors.
# Works in Windows PowerShell 5.1 and PowerShell 7+.
param(
    [switch]$List,
    [string[]]$Plugins,
    [string[]]$Skills,
    [switch]$DryRun
)

$MarketplaceRepo = 'https://github.com/notchanakan/chanakan-skills.git'
$PluginFile = Join-Path $PSScriptRoot 'plugins.txt'
$SkillFile = Join-Path $PSScriptRoot 'skills.txt'
$script:Failed = @()

# Read a list file into an ordered map of section name -> entries.
function Read-Sections([string]$Path) {
    $map = [ordered]@{}
    $current = $null
    foreach ($raw in Get-Content -LiteralPath $Path) {
        $line = $raw.Trim()
        if (-not $line -or $line.StartsWith('#')) { continue }
        if ($line -match '^\[(.+)\]$') {
            $current = $Matches[1]
            $map[$current] = @()
        } elseif ($current) {
            $map[$current] += $line
        }
    }
    return $map
}

# Expand "a,b" or "all" to section names; stop on unknown names.
function Resolve-Names($Map, [string[]]$Want) {
    $names = @($Want | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($names -contains 'all') { return @($Map.Keys) }
    foreach ($n in $names) {
        if (@($Map.Keys) -notcontains $n) {
            Write-Host "Unknown name: $n (see .\install.ps1 -List)" -ForegroundColor Red
            exit 2
        }
    }
    return $names
}

function Assert-Command([string]$Name) {
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        Write-Host "Missing required command: $Name" -ForegroundColor Red
        exit 1
    }
}

function Invoke-Step([string]$Label, [string]$Command, [string[]]$Arguments) {
    Write-Host "+ $Command $($Arguments -join ' ')"
    if ($DryRun) { return }
    & $Command @Arguments | Out-Host
    if ($LASTEXITCODE -ne 0) { $script:Failed += $Label }
}

$pluginMap = Read-Sections $PluginFile
$skillMap = Read-Sections $SkillFile

if ($List -or (-not $Plugins -and -not $Skills)) {
    Write-Host 'Usage: .\install.ps1 [-List] [-Plugins CAT[,CAT]|all] [-Skills SRC[,SRC]|all] [-DryRun]'
    Write-Host "`nPlugin categories:"
    foreach ($k in $pluginMap.Keys) { Write-Host ('  {0,-42} {1}' -f $k, @($pluginMap[$k]).Count) }
    Write-Host 'Skill sources:'
    foreach ($k in $skillMap.Keys) { Write-Host ('  {0,-42} {1}' -f $k, @($skillMap[$k]).Count) }
    exit 0
}

# Validate every name before installing anything.
$categories = @(if ($Plugins) { Resolve-Names $pluginMap $Plugins })
$sources = @(if ($Skills) { Resolve-Names $skillMap $Skills })

if ($categories.Count) {
    if (-not $DryRun) { Assert-Command 'claude' }
    Invoke-Step 'marketplace chanakan-skills' 'claude' @('plugin', 'marketplace', 'add', $MarketplaceRepo)
    if ($script:Failed.Count) { exit 1 }
    Invoke-Step 'marketplace claude-plugins-official' 'claude' @('plugin', 'marketplace', 'add', 'anthropics/claude-plugins-official')
    foreach ($c in $categories) {
        foreach ($p in $pluginMap[$c]) { Invoke-Step $p 'claude' @('plugin', 'install', $p) }
    }
}

if ($sources.Count) {
    # npx.cmd avoids npx.ps1, which the default execution policy blocks.
    $npx = if ($env:OS -eq 'Windows_NT') { 'npx.cmd' } else { 'npx' }
    if (-not $DryRun) { Assert-Command $npx }
    foreach ($s in $sources) {
        $names = @($skillMap[$s])
        if (-not $names.Count) { continue }
        Invoke-Step "skills from $s" $npx (@('-y', 'skills', 'add', $s, '--skill') + $names + @('-g', '-a', 'claude-code', '-y'))
    }
}

if ($script:Failed.Count) {
    Write-Host "`nFailed ($($script:Failed.Count)):" -ForegroundColor Yellow
    $script:Failed | ForEach-Object { Write-Host "  $_" }
    exit 1
}
if (-not $DryRun) { Write-Host 'Done. Restart Claude Code to load everything.' }
