[CmdletBinding()]
param(
    [string]$GameRoot = 'F:\software\red\playtwo\Red Alert 3',
    [string]$ModConfig = 'C:\Users\20305\Documents\Red Alert 3\Mods\RA3HumanLikeAIProbe\BasicAIModProbe.skudef'
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$game = Join-Path $GameRoot 'Data\RA3_1.12.game'
$baseConfig = Join-Path $GameRoot 'RA3_chinese_t_1.12.SkuDef'

if (-not (Test-Path -LiteralPath $game -PathType Leaf)) {
    throw "Game executable not found: $game"
}
if (-not (Test-Path -LiteralPath $baseConfig -PathType Leaf)) {
    throw "Base SkuDef not found: $baseConfig"
}
if (-not (Test-Path -LiteralPath $ModConfig -PathType Leaf)) {
    throw "Mod SkuDef not found: $ModConfig"
}
if (Get-Process -Name 'ra3_1.12.game' -ErrorAction SilentlyContinue) {
    throw 'Red Alert 3 is already running. Close it before launching the test mod.'
}

$arguments = @(
    '-xres', '1920',
    '-yres', '1080',
    '-ui',
    '-modConfig', "`"$ModConfig`"",
    '-config', "`"$baseConfig`""
)

$startInfo = [System.Diagnostics.ProcessStartInfo]::new()
$startInfo.FileName = $game
$startInfo.Arguments = $arguments -join ' '
$startInfo.WorkingDirectory = Split-Path -Parent $game
$startInfo.UseShellExecute = $false
$process = [System.Diagnostics.Process]::Start($startInfo)

[pscustomobject]@{
    ProcessId = $process.Id
    Game = $game
    BaseConfig = $baseConfig
    ModConfig = $ModConfig
    Arguments = $startInfo.Arguments
}
