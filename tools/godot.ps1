param(
    [ValidateSet('Run', 'Editor', 'Test', 'Build', 'Visual', 'Effects', 'Musketeer', 'Training', 'Polish', 'Art', 'Verify')]
    [string]$Action = 'Run',
    [string]$GodotPath = $env:GODOT4_BIN
)
$ErrorActionPreference = 'Stop'
$taskProject = Split-Path -Parent $PSScriptRoot
$taskRepo = Split-Path -Parent $taskProject
if (-not $GodotPath) {
    $taskPortable = Join-Path $taskRepo '.tools/godot/Godot_v4.7.2-stable_win64_console.exe'
    if (Test-Path -LiteralPath $taskPortable) { $GodotPath = $taskPortable }
}
if (-not $GodotPath) {
    $taskCommand = Get-Command godot, godot4 -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($taskCommand) { $GodotPath = $taskCommand.Source }
}
if (-not $GodotPath -or -not (Test-Path -LiteralPath $GodotPath)) {
    throw 'Godot 4 was not found. Set GODOT4_BIN or pass -GodotPath with the executable path.'
}
# Keep engine settings, logs and user data inside the current repository.
$env:APPDATA = Join-Path $taskRepo '.tools/userdata'
$env:LOCALAPPDATA = $env:APPDATA
New-Item -ItemType Directory -Force -Path $env:APPDATA, (Join-Path $taskProject 'evidence') | Out-Null
function Invoke-CheckedGodot([string[]]$EngineArgs, [string]$LogName) {
    $taskLog = Join-Path $taskProject ('evidence/' + $LogName + '.log')
    & $GodotPath --path $taskProject --log-file $taskLog @EngineArgs
    if ($LASTEXITCODE -ne 0) { throw "Godot $LogName failed: exit $LASTEXITCODE" }
    if (Select-String -LiteralPath $taskLog -Pattern 'SCRIPT ERROR:|ERROR:|WARNING:.*leaked' -Quiet) {
        throw "Godot reported errors. See $taskLog"
    }
}
if ($Action -eq 'Run') {
    & $GodotPath --path $taskProject --log-file (Join-Path $taskProject 'evidence/game.log')
    exit $LASTEXITCODE
}
if ($Action -eq 'Editor') {
    & $GodotPath --editor --path $taskProject
    exit $LASTEXITCODE
}
Invoke-CheckedGodot @('--headless', '--editor', '--import', '--quit') 'import'
if ($Action -in @('Test', 'Verify')) {
    Invoke-CheckedGodot @('--headless', '--script', 'res://tests/full_suite.gd') 'full-tests'
    Invoke-CheckedGodot @('--headless', '--script', 'res://tests/musketeer_suite.gd') 'musketeer-tests'
    Invoke-CheckedGodot @('--headless', '--script', 'res://tests/training_suite.gd') 'training-tests'
    Invoke-CheckedGodot @('--headless', '--quit-after', '120') 'smoke'
}
if ($Action -in @('Build', 'Verify')) {
    New-Item -ItemType Directory -Force -Path (Join-Path $taskProject 'builds') | Out-Null
    Invoke-CheckedGodot @('--headless', '--export-pack', 'Windows Desktop', (Join-Path $taskProject 'builds/BrawlerAutoBattleGodot.pck')) 'build'
    Invoke-CheckedGodot @('--headless', '--main-pack', (Join-Path $taskProject 'builds/BrawlerAutoBattleGodot.pck'), '--quit-after', '120') 'pack-smoke'
    Invoke-CheckedGodot @('--headless', '--main-pack', (Join-Path $taskProject 'builds/BrawlerAutoBattleGodot.pck'), '--quit-after', '120', '--', '--smoke-duel') 'pack-duel'
    Invoke-CheckedGodot @('--headless', '--main-pack', (Join-Path $taskProject 'builds/BrawlerAutoBattleGodot.pck'), '--quit-after', '120', '--', '--smoke-showdown') 'pack-showdown'
    Invoke-CheckedGodot @('--headless', '--main-pack', (Join-Path $taskProject 'builds/BrawlerAutoBattleGodot.pck'), '--quit-after', '120', '--', '--smoke-musketeer') 'pack-musketeer'
    Invoke-CheckedGodot @('--headless', '--main-pack', (Join-Path $taskProject 'builds/BrawlerAutoBattleGodot.pck'), '--quit-after', '120', '--', '--smoke-training') 'pack-training'
}
if ($Action -eq 'Visual') {
    Invoke-CheckedGodot @('--script', 'res://tests/full_ui.gd', '--', '--mute') 'full-ui'
}
if ($Action -eq 'Effects') {
    Invoke-CheckedGodot @('--script', 'res://tests/vfx_gallery.gd', '--', '--mute') 'vfx-gallery'
}
if ($Action -eq 'Musketeer') {
    Invoke-CheckedGodot @('--headless', '--script', 'res://tests/musketeer_suite.gd') 'musketeer-tests'
    Invoke-CheckedGodot @('--script', 'res://tests/musketeer_ui.gd', '--', '--mute') 'musketeer-ui'
}
if ($Action -eq 'Training') {
    Invoke-CheckedGodot @('--headless', '--script', 'res://tests/training_suite.gd') 'training-tests'
    Invoke-CheckedGodot @('--script', 'res://tests/training_ui.gd', '--', '--mute') 'training-ui'
}
if ($Action -eq 'Polish') {
    Invoke-CheckedGodot @('--script', 'res://tests/polish_ui.gd', '--', '--mute') 'polish-ui'
}
if ($Action -eq 'Art') {
    Invoke-CheckedGodot @('--script', 'res://tests/official_art_ui.gd', '--', '--mute') 'p6-art-ui'
}
Write-Output "PASS: $Action"
