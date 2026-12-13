[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$AssetDirectory,
    [Parameter(Mandatory)][string]$ManifestPath,
    [Parameter(Mandatory)][string]$BuildLogPath,
    [switch]$OlegOnlyDiagnostic
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

# Resolve names from BAB's compile log and require every instance in the actual Mod stream.
$names = @(
    'Red3AiEnhanceSovietShockSpecialist', 'Red3AiEnhanceSovietAirMarshall',
    'Red3AiEnhanceAlliedBalanced', 'Red3AiEnhanceAlliedSquadronLeader', 'Red3AiEnhanceAlliedSpecialForces',
    'Red3AiEnhanceJapanBalanced', 'Red3AiEnhanceJapanMechaWarfare', 'Red3AiEnhanceJapanFleetCommand', 'Red3AiEnhanceOleg'
)
if ($OlegOnlyDiagnostic) { $names = @('Red3AiEnhanceOleg') }
$personalityTypeId = [Convert]::ToUInt32('d6d4f18e', 16)
$personalityLayoutHash = [Convert]::ToUInt32('cb3c9d2b', 16)
$ids = @{}
foreach ($line in Get-Content -LiteralPath $BuildLogPath) {
    if ($line -match 'Compiling AIPersonalityDefinition:(\S+) \[d6d4f18e:([0-9a-f]{8})\]') {
        $ids[$Matches[1]] = [Convert]::ToUInt32($Matches[2], 16)
    }
}
$manifest = [IO.File]::ReadAllBytes($ManifestPath)
$assetCount = [BitConverter]::ToUInt32($manifest, 12)
$personalityAssets = @{}
for ($i = 0; $i -lt $assetCount; $i++) {
    $record = 48 + 48 * $i
    if ([BitConverter]::ToUInt32($manifest, $record) -eq $personalityTypeId) {
        $id = [BitConverter]::ToUInt32($manifest, $record + 4)
        $layout = [BitConverter]::ToUInt32($manifest, $record + 8)
        $hash = [BitConverter]::ToUInt32($manifest, $record + 12)
        if ($layout -ne $personalityLayoutHash) { throw "Unexpected personality layout for asset $id." }
        $personalityAssets.Add($id, ('{0:x8}.{1:x8}.{2:x8}.{3:x8}.asset' -f $personalityTypeId, $layout, $id, $hash))
    }
}

if ($personalityAssets.Count -ne $names.Count) {
    throw "Expected $($names.Count) exported playable personalities, found $($personalityAssets.Count)."
}

foreach ($name in $names) {
    if (-not $ids.ContainsKey($name) -or -not $personalityAssets.ContainsKey($ids[$name])) {
        throw "Personality $name is missing from the compiled Mod stream."
    }
    $instanceId = $ids[$name]
    $fragmentPath = Join-Path $AssetDirectory $personalityAssets[$instanceId]
    $fragment = [IO.File]::ReadAllBytes($fragmentPath)
    $headerBytes = 32
    $multiplierTableOffset = 0x12C
    $multiplierRecordBytes = 8
    if ($fragment.Length -lt ($headerBytes + $multiplierTableOffset + 8) -or
        [BitConverter]::ToUInt32($fragment, 0) -ne $personalityTypeId -or
        [BitConverter]::ToUInt32($fragment, 4) -ne $instanceId -or
        [BitConverter]::ToUInt32($fragment, 8) -ne $personalityLayoutHash) {
        throw 'Unexpected BAB fragment header for $name.'
    }

    $payloadBytes = [BitConverter]::ToUInt32($fragment, 16)
    $count = [BitConverter]::ToUInt32($fragment, $headerBytes + $multiplierTableOffset)
    $offset = [BitConverter]::ToUInt32($fragment, $headerBytes + $multiplierTableOffset + 4)
    if ($count -ne 1) {
        throw "Compiled ${name} has $count income multiplier records. Expected exactly one. Filter inherited records in Red3AiEnhanceFairCoop.xml."
    }
    if ($offset -lt ($multiplierTableOffset + 8) -or
        ($offset + $multiplierRecordBytes) -gt $payloadBytes -or
        ($headerBytes + $payloadBytes) -gt $fragment.Length) {
        throw 'Compiled $name income multiplier record is outside the expected payload.'
    }

    $multiplier = [BitConverter]::ToSingle($fragment, $headerBytes + $offset)
    $difficultyMask = [BitConverter]::ToUInt32($fragment, $headerBytes + $offset + 4)
    if ($multiplier -ne 1.0 -or $difficultyMask -ne 0xF) {
        throw "Compiled $name income multiplier must be 1.0 for all four difficulties. Found multiplier $multiplier, mask $difficultyMask."
    }

    [pscustomobject]@{
        personality = $name
        recordCount = $count
        multiplier = $multiplier
        difficultyMask = $difficultyMask
    }
}
