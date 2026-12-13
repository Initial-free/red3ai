[CmdletBinding()]
param(
    [string]$SdkRoot = 'F:\software\red\SDK\RA3 MODSDK-X',
    [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9_-]*$')]
    [string]$BuildName = 'red3aienhance',
    [string]$GameDataRoot = 'F:\software\red\playtwo\Red Alert 3\Data',
    [switch]$OlegOnlyDiagnostic
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$projectRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$sourceRoot = [System.IO.Path]::GetFullPath((Join-Path $projectRoot 'src\Red3AiEnhance'))
$buildRoot = [System.IO.Path]::GetFullPath((Join-Path (Join-Path $projectRoot 'build') $BuildName))
$sourceModXml = Join-Path $sourceRoot 'Data\Mod.xml'
$mergeTool = Join-Path $projectRoot 'tools\merge-sage-assets.ps1'

function Assert-UnderRoot {
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][string]$Root,
        [Parameter(Mandatory)][string]$Label
    )
    $fullPath = [System.IO.Path]::GetFullPath($Path)
    $fullRoot = [System.IO.Path]::GetFullPath($Root).TrimEnd('\') + '\'
    if (-not $fullPath.StartsWith($fullRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Unsafe $Label path: $fullPath"
    }
    return $fullPath
}

function Copy-BigEntries {
    param([string]$ArchivePath, [string]$Destination, [string[]]$Names)

    $entries = @{}
    $reader = [IO.BinaryReader]::new([IO.File]::OpenRead($ArchivePath))
    try {
        $signature = [Text.Encoding]::ASCII.GetString($reader.ReadBytes(4))
        if ($signature -notin @('BIGF', 'BIG4')) { throw "Invalid BIG archive: $ArchivePath" }
        $null = $reader.ReadUInt32() # Archive size is not needed for the directory walk.
        $entryCount = [Net.IPAddress]::NetworkToHostOrder($reader.ReadInt32())
        $null = $reader.ReadUInt32() # Directory end offset.
        for ($i = 0; $i -lt $entryCount; $i++) {
            $offset = [Net.IPAddress]::NetworkToHostOrder($reader.ReadInt32())
            $length = [Net.IPAddress]::NetworkToHostOrder($reader.ReadInt32())
            $name = [Text.StringBuilder]::new()
            while (($byte = $reader.ReadByte()) -ne 0) { $null = $name.Append([char]$byte) }
            $entries[$name.ToString().Replace('/', '\')] = @($offset, $length)
        }
        foreach ($name in $Names) {
            $entry = "data\$name"
            if (-not $entries.ContainsKey($entry)) { throw "Missing $entry in $ArchivePath" }
            $offset, $length = $entries[$entry]
            if ($offset -lt 0 -or $length -lt 0 -or ([long]$offset + $length) -gt $reader.BaseStream.Length) {
                throw "Invalid bounds for $entry in $ArchivePath"
            }
            $reader.BaseStream.Position = $offset
            [IO.File]::WriteAllBytes((Join-Path $Destination $name), $reader.ReadBytes($length))
        }
    }
    finally {
        $reader.Dispose()
    }
}

if (-not (Test-Path -LiteralPath $SdkRoot -PathType Container)) {
    throw "SDK root not found: $SdkRoot"
}
if (-not (Test-Path -LiteralPath $sourceRoot -PathType Container)) {
    throw "Red3AiEnhance source tree not found: $sourceRoot"
}
if (-not (Test-Path -LiteralPath $sourceModXml -PathType Leaf)) {
    throw "Red3AiEnhance Mod.xml not found: $sourceModXml"
}
if (-not (Test-Path -LiteralPath $mergeTool -PathType Leaf)) {
    throw "Asset merge tool not found: $mergeTool"
}

$personalityPath = Join-Path $sourceRoot 'Data\Personalities\Red3AiEnhanceSovietExpansion.xml'
$statesPath = Join-Path $sourceRoot 'Data\States\Red3AiEnhanceSovietStates.xml'
$wallCommandsPath = Join-Path $sourceRoot 'Data\Structures\Red3AiEnhanceWallCommands.xml'
$wallPolicyPaths = @(
    (Join-Path $sourceRoot 'Data\Structures\Red3AiEnhanceSovietWallPolicy.xml'),
    (Join-Path $sourceRoot 'Data\Structures\Red3AiEnhanceAlliedWallPolicy.xml'),
    (Join-Path $sourceRoot 'Data\Structures\Red3AiEnhanceJapanWallPolicy.xml')
)
$includesPath = Join-Path $sourceRoot 'Data\SkirmishAIIncludes.xml'
$sourceStrings = Join-Path $sourceRoot 'Additional\Data\mod.str'
foreach ($sourceFile in @($personalityPath, $statesPath, $includesPath, $sourceStrings, $wallCommandsPath) + $wallPolicyPaths) {
    if (-not (Test-Path -LiteralPath $sourceFile -PathType Leaf)) {
        throw "Required AI source file not found: $sourceFile"
    }
}

$personalityXml = [xml](Get-Content -LiteralPath $personalityPath -Raw)
$statesXml = [xml](Get-Content -LiteralPath $statesPath -Raw)
$includesXml = [xml](Get-Content -LiteralPath $includesPath -Raw)
$personality = $personalityXml.SelectSingleNode('//*[local-name()="AIPersonalityDefinition"][@id="Red3AiEnhanceOleg"]')
if ($null -eq $personality -or $personality.PersonalityType -ne 'Red3AiEnhanceOleg' -or
    $personality.inheritFrom -ne 'Red3AiEnhanceSovietFairCoopSkirmish' -or
    $personality.PersonalityUIName -cne 'Personality:Red3AiEnhanceOleg' -or
    $personality.CommanderPortrait -ne 'Oleg') {
    throw 'AI identity contract failed: use the unique Red3AiEnhanceOleg ID and UI label with the Oleg portrait and co-op/multiplayer personality base.'
}
$wallStates = [xml](Get-Content -LiteralPath (Join-Path $sourceRoot 'Data\States\Red3AiEnhanceWallStates.xml') -Raw)
$wallPersonalities = [xml](Get-Content -LiteralPath (Join-Path $sourceRoot 'Data\Personalities\Red3AiEnhanceCommanderInterfaces.xml') -Raw)
$wallCommands = [xml](Get-Content -LiteralPath $wallCommandsPath -Raw)
$refineries = [xml](Get-Content -LiteralPath (Join-Path $sourceRoot 'Data\Structures\Red3AiEnhanceRefineries.xml') -Raw)
foreach ($index in 0..2) {
    $faction = @('Soviet', 'Allied', 'Japan')[$index]
    $prefix = "Red3AiEnhance$faction"
    $policy = [xml](Get-Content -LiteralPath $wallPolicyPaths[$index] -Raw)
    $pieces = @($policy.SelectNodes("//*[local-name()='ObjectCreationList'][@id='${prefix}MinePerimeterOCL']/*[local-name()='CreateObject']"))
    $corners = @($pieces | Where-Object { $_.CreateObject -ceq "${prefix}CornerWallPlacement" })
    $gate = @($pieces | Where-Object { $_.Offset.y -ceq '75' -and $_.Offset.x -in @('60','90') })
    $price = $wallCommands.SelectSingleNode("//*[local-name()='UpgradeTemplate'][@id='${prefix}BuildPerimeter']")
    $refinery = $refineries.SelectSingleNode("//*[local-name()='GameObject'][@id='${faction}Refinery']")
    if ($pieces.Count -ne 28 -or $corners.Count -ne 4 -or $gate.Count -ne 0 -or [int]$price.BuildCost -ne 280 -or
        $null -eq $refinery.SelectSingleNode(".//*[local-name()='ObjectCreationUpgrade'][@UpgradeObject='${prefix}MinePerimeterOCL']")) {
        throw "Invalid $faction refinery perimeter or gate."
    }
    $commanders = @($wallPersonalities.SelectNodes("//*[local-name()='AIPersonalityDefinition'][@inheritFrom='${prefix}WallSkirmishBase']"))
    $expectedClones = if ($faction -eq 'Soviet') { 2 } else { 3 }
    if ($commanders.Count -ne $expectedClones) { throw "Expected $expectedClones $faction commander clones." }
    if ($faction -eq 'Soviet') { $commanders += $personality }
    if ($commanders.Count -ne 3) { throw "Expected three enhanced $faction commanders including Oleg." }
    foreach ($name in @('MinePerimeter', 'MainFrontWall', 'ExpansionFrontWall', 'WallRepair')) {
        $state = "Red3AiEnhance_${faction}${name}BuildState"
        if ($null -eq $wallStates.SelectSingleNode("//*[local-name()='AIBuildStateDefinition'][@id='$state']/*[local-name()='BuildEntry']")) {
            throw "Missing wall state $state."
        }
        foreach ($commander in $commanders) {
            if ($null -eq $commander.SelectSingleNode("./*[local-name()='BuildState'][@State='$state'][@Difficulty='BRUTAL']")) {
                throw "Missing BRUTAL wall state $state for $($commander.id)."
            }
        }
    }
}
$strings = [System.IO.File]::ReadAllLines($sourceStrings, [System.Text.UTF8Encoding]::new($false, $true))
# Exact menu roster: eight clones plus independent Oleg, with unique localized labels.
$expectedMenu = [ordered]@{
    'Red3AiEnhanceOleg' = '欧列格增强'
    'Red3AiEnhanceSovietShockSpecialist' = '莫斯克文增强'
    'Red3AiEnhanceSovietAirMarshall' = '夏娜增强'
    'Red3AiEnhanceAlliedBalanced' = '温伦增强'
    'Red3AiEnhanceAlliedSquadronLeader' = '吉尔利斯增强'
    'Red3AiEnhanceAlliedSpecialForces' = '利塞特增强'
    'Red3AiEnhanceJapanBalanced' = '晋三增强'
    'Red3AiEnhanceJapanMechaWarfare' = '贤治增强'
    'Red3AiEnhanceJapanFleetCommand' = '直美增强'
}
$menuCommanders = @($wallPersonalities.SelectNodes("//*[local-name()='AIPersonalityDefinition']")) + @($personality)
if ($menuCommanders.Count -ne 9) { throw 'Expected exactly nine enhanced menu personalities (eight clones plus Oleg).' }
$menuLabels = @{}
foreach ($commander in $menuCommanders) {
    $id = [string]$commander.id
    $key = "Personality:$id"
    if (-not $expectedMenu.Contains($id) -or $commander.PersonalityType -cne $id -or
        $commander.SkirmishPersonality -cne 'true' -or $commander.PersonalityUIName -cne $key -or
        $menuLabels.ContainsKey($key)) {
        throw "Invalid or duplicate enhanced menu personality: $id"
    }
    $menuLabels[$key] = $true
    $label = [regex]::Escape($key)
    $displayName = [regex]::Escape($expectedMenu[$id])
    if (@($strings | Where-Object { $_ -ceq $key }).Count -ne 1 -or
        ($strings -join "`n") -cnotmatch "(?m)^$label`n`"$displayName`"`nEND$") {
        throw "Missing, duplicate or incorrect enhanced commander UI string: $key"
    }
}
$originalPersonalities = [xml](Get-Content -LiteralPath (Join-Path $sourceRoot 'Data\Personalities\Red3AiEnhanceWallPersonalities.xml') -Raw)
if ($null -eq $originalPersonalities.SelectSingleNode("//*[local-name()='AIPersonalityDefinition'][@id='1SovietBalanced'][@PersonalityUIName='Personality:Oleg']")) {
    throw 'The original Oleg wall override must be preserved.'
}
$opening = $statesXml.SelectSingleNode('//*[local-name()="SkirmishOpeningMove"][@id="Red3AiEnhance_SovietBearRushOpening_BRUTAL"]')
if ($null -eq $opening) {
    throw 'Bear-rush contract failed: BRUTAL opening is missing.'
}
$bearOrders = @($opening.SelectNodes('./*[local-name()="Order"][@Build="SovietScoutInfantry"]'))
if ($bearOrders.Count -ne 15 -or
    $null -ne $opening.SelectSingleNode('.//*[local-name()="Order"][@Deposit or @Account]')) {
    throw 'Bear-rush contract failed: BRUTAL opening must queue exactly 15 bears with no deposit or account override.'
}
$teamTemplates = @($statesXml.SelectNodes('//*[local-name()="TeamTemplate"]'))
$missingMicroManager = @($teamTemplates | Where-Object { [string]::IsNullOrWhiteSpace($_.MicroManager) })
if ($missingMicroManager.Count -gt 0) {
    throw "AI state contract failed: $($missingMicroManager.Count) TeamTemplate element(s) are missing required MicroManager."
}
$bearTeam = $statesXml.SelectSingleNode('//*[local-name()="AIStrategicStateDefinition"][@id="Red3AiEnhance_SovietBearRush_BRUTAL"]//*[local-name()="TeamTemplate"]')
if ($null -eq $bearTeam -or $bearTeam.MicroManager -ne 'FearlessMicroManager' -or
    $bearTeam.MinUnits -ne '15' -or $bearTeam.MaxUnits -ne '15') {
    throw 'Bear-rush contract failed: the 15-bear attack team must use FearlessMicroManager.'
}
$expectedHashes = @{
    'tools\BinaryAssetBuilder.exe' = 'F79C2FE743DE251E59C9E1DAEE6930F4C58B1DE3ADF735F73AA7E9798C8C49AF'
    'tools\MakeBig.exe' = '2EAA2DFA8473ED5A74B5901C65AB133DDEA26F70C8CB2747A0D8725C6C5A7CF9'
    'EULA for RA3 MOD SDK.rtf' = '200523F8E843F951605C1651D8A3DDC1FBF7901BDB17B529FBD6390E6D2CE0A6'
}
foreach ($relativePath in @('tools\BinaryAssetBuilder.exe', 'tools\MakeBig.exe', 'EULA for RA3 MOD SDK.rtf')) {
    $path = Join-Path $SdkRoot $relativePath
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Required SDK file not found: $path"
    }
    $actualHash = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
    if ($actualHash -ne $expectedHashes[$relativePath]) {
        throw "Unexpected SDK file hash for ${relativePath}: $actualHash"
    }
}

$buildRoot = Assert-UnderRoot -Path $buildRoot -Root $projectRoot -Label 'build root'
$outputRoot = Assert-UnderRoot -Path (Join-Path $buildRoot 'out') -Root $buildRoot -Label 'BAB output'
$cacheRoot = Assert-UnderRoot -Path (Join-Path $buildRoot 'cache') -Root $buildRoot -Label 'cache'
$packageRoot = Assert-UnderRoot -Path (Join-Path $buildRoot 'package') -Root $buildRoot -Label 'package'
$distRoot = Assert-UnderRoot -Path (Join-Path $buildRoot 'dist') -Root $buildRoot -Label 'distribution'

# Do not follow a junction or symlink when cleaning a named build directory.
foreach ($path in @((Split-Path -Parent $buildRoot), $buildRoot, $outputRoot, $cacheRoot, $packageRoot, $distRoot)) {
    if ((Test-Path -LiteralPath $path) -and ((Get-Item -LiteralPath $path -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Build output must not be a reparse point: $path"
    }
}

New-Item -ItemType Directory -Path $buildRoot -Force | Out-Null
foreach ($generatedPath in @($outputRoot, $cacheRoot, $packageRoot)) {
    if (Test-Path -LiteralPath $generatedPath) {
        Remove-Item -LiteralPath $generatedPath -Recurse -Force
    }
}
New-Item -ItemType Directory -Path $outputRoot, $cacheRoot, $packageRoot, $distRoot -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $cacheRoot 'session'), (Join-Path $cacheRoot 'build') -Force | Out-Null

$bab = Join-Path $SdkRoot 'tools\BinaryAssetBuilder.exe'
$makeBig = Join-Path $SdkRoot 'tools\MakeBig.exe'
$referenceManifests = @{
    'audio.xml' = Join-Path $SdkRoot 'builtmods\Audio.manifest'
    'global.xml' = Join-Path $SdkRoot 'builtmods\Global.manifest'
    'static.xml' = Join-Path $SdkRoot 'builtmods\Static.manifest'
}
foreach ($referenceManifest in $referenceManifests.Values) {
    if (-not (Test-Path -LiteralPath $referenceManifest -PathType Leaf)) {
        throw "Required SDK reference manifest not found: $referenceManifest"
    }
}
if ($OlegOnlyDiagnostic) {
    # Compile the same source snapshot with only the nine stock overrides omitted.
    $diagnosticSource = Join-Path $buildRoot 'diagnostic-source'
    $diagnosticMod = Join-Path $diagnosticSource 'Red3AiEnhance'
    if (Test-Path -LiteralPath $diagnosticSource) {
        throw "Use a new BuildName for the diagnostic build. Source snapshot already exists: $diagnosticSource"
    }
    New-Item -ItemType Directory -Path $diagnosticSource | Out-Null
    Copy-Item -LiteralPath $sourceRoot -Destination $diagnosticMod -Recurse
    $diagnosticIncludes = Join-Path $diagnosticMod 'Data\SkirmishAIIncludes.xml'
    $stockPersonalityInclude = $includesXml.SelectSingleNode(
        '//*[local-name()="Include"][@source="Personalities/Red3AiEnhanceCommanderInterfaces.xml"]')
    if ($null -eq $stockPersonalityInclude) { throw 'Missing stock personality include for diagnostic build.' }
    $stockPersonalityInclude.ParentNode.RemoveChild($stockPersonalityInclude) | Out-Null
    $includesXml.Save($diagnosticIncludes)
    $sourceModXml = Join-Path $diagnosticMod 'Data\Mod.xml'
    $sourceRoot = $diagnosticMod
}

$projectFile = Join-Path $buildRoot 'Red3AiEnhance.babproj'
$logPath = Join-Path $buildRoot 'bab-build.log'
$dataPaths = (Split-Path -Parent $sourceRoot) + ';' + (Join-Path $SdkRoot 'SageXml')
$artPaths = Join-Path $SdkRoot 'Art'
$audioPaths = Join-Path $SdkRoot 'SageXml\Sounds'

$projectXml = @"
<?xml version="1.0"?>
<BinaryAssetBuilderProject xmlns="urn:xmlns:ea.com:babproject">
  <Stream Source="$sourceModXml">
    <Configuration Name="" Default="true">
      <StreamReference ReferenceName="audio.xml" ReferenceManifest="$($referenceManifests['audio.xml'])" ReferenceConfiguration="" />
      <StreamReference ReferenceName="global.xml" ReferenceManifest="$($referenceManifests['global.xml'])" ReferenceConfiguration="" />
      <StreamReference ReferenceName="static.xml" ReferenceManifest="$($referenceManifests['static.xml'])" ReferenceConfiguration="" />
    </Configuration>
  </Stream>
</BinaryAssetBuilderProject>
"@
$projectXml | Set-Content -LiteralPath $projectFile -Encoding utf8

$previousClrMode = [Environment]::GetEnvironmentVariable('COMPLUS_OnlyUseLatestCLR', 'Process')
try {
    $dotNet35Installed = Test-Path -LiteralPath 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v3.5'
    if ($dotNet35Installed) {
        Remove-Item Env:COMPLUS_OnlyUseLatestCLR -ErrorAction SilentlyContinue
        $runtimeMode = 'netfx35'
    }
    else {
        $env:COMPLUS_OnlyUseLatestCLR = '1'
        $runtimeMode = 'clr4-compat'
    }

    $babArgs = @(
        $projectFile,
        '/vf',
        '/ss',
        "/od:$outputRoot",
        "/scd:$(Join-Path $cacheRoot 'session')",
        "/bcd:$(Join-Path $cacheRoot 'build')",
        "/data:$dataPaths",
        "/art:$artPaths",
        "/audio:$audioPaths",
        '/tl:1'
    )
    & $bab @babArgs *> $logPath
    $babExitCode = $LASTEXITCODE

}
finally {
    if ($null -eq $previousClrMode) {
        Remove-Item Env:COMPLUS_OnlyUseLatestCLR -ErrorAction SilentlyContinue
    }
    else {
        $env:COMPLUS_OnlyUseLatestCLR = $previousClrMode
    }
}

$criticalCount = @(Select-String -LiteralPath $logPath -Pattern 'Critical:' -SimpleMatch).Count
$errorCount = @(Select-String -LiteralPath $logPath -Pattern 'Error:' -SimpleMatch).Count
$modManifestCandidates = @(Get-ChildItem -LiteralPath $outputRoot -Recurse -Filter 'mod.manifest' -File)
if ($babExitCode -ne 0) {
    throw "BinaryAssetBuilder failed with exit code $babExitCode. See $logPath"
}
if ($errorCount -ne 0) {
    throw "BinaryAssetBuilder reported $errorCount errors. See $logPath"
}
if ($criticalCount -ne 0) {
    throw "BinaryAssetBuilder reported $criticalCount critical errors. See $logPath"
}
if ($modManifestCandidates.Count -ne 1) {
    throw "Expected exactly one Mod manifest, found $($modManifestCandidates.Count). See $logPath"
}
$modManifest = $modManifestCandidates[0].FullName
$modOutputRoot = Split-Path -Parent (Split-Path -Parent $modManifest)
$modAssetDirectory = Join-Path (Split-Path -Parent $modManifest) 'mod\assets'
$modAssetCount = @(Get-ChildItem -LiteralPath $modAssetDirectory -File -ErrorAction SilentlyContinue).Count
if ($modAssetCount -eq 0) {
    throw "No Mod asset fragments were generated: $modAssetDirectory"
}

$commanderIncome = @(& (Join-Path $PSScriptRoot 'test-red3aienhance-income.ps1') -AssetDirectory $modAssetDirectory -ManifestPath $modManifest -BuildLogPath $logPath -OlegOnlyDiagnostic:$OlegOnlyDiagnostic)
$olegIncome = $commanderIncome | Where-Object personality -eq 'Red3AiEnhanceOleg'

$packageData = Join-Path $packageRoot 'data'
New-Item -ItemType Directory -Path $packageData -Force | Out-Null
$packageManifest = Join-Path $packageData 'mod.manifest'
Copy-Item -LiteralPath $modManifest -Destination $packageManifest
& $mergeTool -ManifestPath $packageManifest -AssetDirectory $modAssetDirectory -Force | Out-Null

$generatedVersion = Join-Path $modOutputRoot 'data\mo.version'
if (-not (Test-Path -LiteralPath $generatedVersion -PathType Leaf)) {
    throw "BAB did not generate mo.version: $generatedVersion"
}
Copy-Item -LiteralPath $generatedVersion -Destination (Join-Path $packageData 'mod.version')
Copy-Item -LiteralPath $sourceStrings -Destination (Join-Path $packageData 'mod.str')

$mapMetaSources = [ordered]@{
    'Maps12.big' = @('mapmetadata.manifest')
    'Maps11.big' = @('mapmetadata.bin', 'mapmetadata.imp', 'mapmetadata.relo')
}
foreach ($archive in $mapMetaSources.Keys) {
    Copy-BigEntries -ArchivePath (Join-Path $GameDataRoot $archive) -Destination $packageData -Names $mapMetaSources[$archive]
}

$bigPath = Join-Path $distRoot 'Red3AiEnhance.big'
if (Test-Path -LiteralPath $bigPath) {
    Remove-Item -LiteralPath $bigPath -Force
}
$previousClrMode = [Environment]::GetEnvironmentVariable('COMPLUS_OnlyUseLatestCLR', 'Process')
try {
    if (-not $dotNet35Installed) {
        $env:COMPLUS_OnlyUseLatestCLR = '1'
    }
    & $makeBig $packageRoot '-q' "-o:$bigPath"
    $makeBigExitCode = $LASTEXITCODE
}
finally {
    if ($null -eq $previousClrMode) {
        Remove-Item Env:COMPLUS_OnlyUseLatestCLR -ErrorAction SilentlyContinue
    }
    else {
        $env:COMPLUS_OnlyUseLatestCLR = $previousClrMode
    }
}
if ($makeBigExitCode -ne 0 -or -not (Test-Path -LiteralPath $bigPath -PathType Leaf)) {
    throw "MakeBig failed with exit code $makeBigExitCode"
}

$skudefPath = Join-Path $distRoot 'Red3AiEnhance.skudef'
@(
    'mod-game 1.12',
    'add-big Red3AiEnhance.big'
) | Set-Content -LiteralPath $skudefPath -Encoding ascii
$bigHash = (Get-FileHash -LiteralPath $bigPath -Algorithm SHA256).Hash
"$bigHash  Red3AiEnhance.big" | Set-Content -LiteralPath (Join-Path $distRoot 'Red3AiEnhance.sha256') -Encoding ascii

$summary = [ordered]@{
    sdkRoot = $SdkRoot
    runtimeMode = $runtimeMode
    sourceRoot = $sourceRoot
    binaryAssetBuilderSha256 = $expectedHashes['tools\BinaryAssetBuilder.exe']
    makeBigSha256 = $expectedHashes['tools\MakeBig.exe']
    babExitCode = $babExitCode
    babErrorCount = $errorCount
    babCriticalCount = $criticalCount
    modManifest = $modManifest
    modAssetCount = $modAssetCount
    olegIncome = $olegIncome
    commanderIncome = $commanderIncome
    enhancedCommanderCount = $menuCommanders.Count
    enhancedCommanderNames = $expectedMenu
    enhancedCommandersPerFaction = [ordered]@{ Soviet = 3; Allied = 3; Japan = 3 }
    olegOnlyDiagnostic = [bool]$OlegOnlyDiagnostic
    mapMetadataSource = $GameDataRoot
    mapMetadataArchives = $mapMetaSources
    packageRoot = $packageRoot
    bigPath = $bigPath
    bigBytes = (Get-Item -LiteralPath $bigPath).Length
    bigSha256 = $bigHash
    skudefPath = $skudefPath
}
$summary | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $buildRoot 'build-summary.json') -Encoding utf8
$summary

