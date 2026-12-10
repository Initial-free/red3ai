[CmdletBinding()]
param(
    [string]$SdkRoot = 'F:\software\red\SDK\RA3 MODSDK-X'
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$projectRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$buildRoot = [System.IO.Path]::GetFullPath((Join-Path $projectRoot 'build\sdk-probe'))
$sourceZip = Join-Path $projectRoot 'BasicAIModv1.1.zip'
$sourceRoot = Join-Path $projectRoot 'src\basic-ai\BasicAIModv1.1'
$compatRoot = Join-Path $projectRoot 'src\basic-ai\compat'

if (-not $buildRoot.StartsWith($projectRoot + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Unsafe build root: $buildRoot"
}
if (-not (Test-Path -LiteralPath $SdkRoot -PathType Container)) {
    throw "SDK root not found: $SdkRoot"
}
if (-not (Test-Path -LiteralPath $sourceZip -PathType Leaf)) {
    throw "Source archive not found: $sourceZip"
}
if (-not (Test-Path -LiteralPath $sourceRoot -PathType Container)) {
    throw "Maintainable source tree not found: $sourceRoot"
}
if (-not (Test-Path -LiteralPath $compatRoot -PathType Container)) {
    throw "Compatibility asset tree not found: $compatRoot"
}

$expectedHashes = @{
    'tools\BinaryAssetBuilder.exe' = 'F79C2FE743DE251E59C9E1DAEE6930F4C58B1DE3ADF735F73AA7E9798C8C49AF'
    'tools\MakeBig.exe' = '2EAA2DFA8473ED5A74B5901C65AB133DDEA26F70C8CB2747A0D8725C6C5A7CF9'
    'EULA for RA3 MOD SDK.rtf' = '200523F8E843F951605C1651D8A3DDC1FBF7901BDB17B529FBD6390E6D2CE0A6'
}

foreach ($relativePath in $expectedHashes.Keys) {
    $path = Join-Path $SdkRoot $relativePath
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Required SDK file not found: $path"
    }
    $actualHash = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
    if ($actualHash -ne $expectedHashes[$relativePath]) {
        throw "Unexpected SDK file hash for ${relativePath}: $actualHash"
    }
}

New-Item -ItemType Directory -Path $buildRoot -Force | Out-Null
$outputRoot = Join-Path $buildRoot 'out'
$mapMetaOutput = Join-Path $buildRoot 'out-mapmeta'
$cacheRoot = Join-Path $buildRoot 'cache'
$distRoot = Join-Path $buildRoot 'dist'
$packageRoot = Join-Path $buildRoot 'package'

foreach ($generatedPath in @($outputRoot, $mapMetaOutput, $cacheRoot, $packageRoot)) {
    $resolvedGeneratedPath = [System.IO.Path]::GetFullPath($generatedPath)
    if (-not $resolvedGeneratedPath.StartsWith($buildRoot + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Unsafe generated path: $resolvedGeneratedPath"
    }
    if (Test-Path -LiteralPath $resolvedGeneratedPath) {
        Remove-Item -LiteralPath $resolvedGeneratedPath -Recurse -Force
    }
}

New-Item -ItemType Directory -Path $outputRoot | Out-Null
New-Item -ItemType Directory -Path $mapMetaOutput | Out-Null
New-Item -ItemType Directory -Path (Join-Path $cacheRoot 'session') | Out-Null
New-Item -ItemType Directory -Path (Join-Path $cacheRoot 'build') | Out-Null
New-Item -ItemType Directory -Path $distRoot -Force | Out-Null

$modXml = Join-Path $sourceRoot 'Data\Mod.xml'
if (-not (Test-Path -LiteralPath $modXml -PathType Leaf)) {
    throw "Mod XML not found in source tree: $modXml"
}

$bab = Join-Path $SdkRoot 'tools\BinaryAssetBuilder.exe'
$makeBig = Join-Path $SdkRoot 'tools\MakeBig.exe'
$mergeTool = Join-Path $projectRoot 'tools\merge-sage-assets.ps1'
$projectFile = Join-Path $buildRoot 'BasicAIModProbe.babproj'
$mapMetaProjectFile = Join-Path $buildRoot 'MapMetaData.babproj'
$logPath = Join-Path $buildRoot 'bab-build.log'
$mapMetaLogPath = Join-Path $buildRoot 'mapmeta-build.log'
$dataPaths = (Split-Path -Parent $sourceRoot) + ';' + (Join-Path $SdkRoot 'SageXml')
$artPaths = Join-Path $SdkRoot 'Art'
$audioPaths = Join-Path $SdkRoot 'SageXml\Sounds'

$projectXml = @"
<?xml version="1.0"?>
<BinaryAssetBuilderProject xmlns="urn:xmlns:ea.com:babproject">
  <Stream Source="$modXml">
    <Configuration Name="" Default="true">
      <StreamReference ReferenceName="audio.xml" ReferenceManifest="$(Join-Path $SdkRoot 'builtmods\sagexml\audio.manifest')" ReferenceConfiguration="" />
      <StreamReference ReferenceName="global.xml" ReferenceManifest="$(Join-Path $SdkRoot 'builtmods\sagexml\global.manifest')" ReferenceConfiguration="" />
      <StreamReference ReferenceName="static.xml" ReferenceManifest="$(Join-Path $SdkRoot 'builtmods\sagexml\static.manifest')" ReferenceConfiguration="" />
    </Configuration>
  </Stream>
</BinaryAssetBuilderProject>
"@
$projectXml | Set-Content -LiteralPath $projectFile -Encoding utf8

$mapMetaProjectXml = @"
<?xml version="1.0"?>
<BinaryAssetBuilderProject xmlns="urn:xmlns:ea.com:babproject">
  <Stream Source="$(Join-Path $SdkRoot 'SageXml\MapMetaData.xml')">
    <Configuration Name="" Default="true" />
  </Stream>
</BinaryAssetBuilderProject>
"@
$mapMetaProjectXml | Set-Content -LiteralPath $mapMetaProjectFile -Encoding utf8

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

    $mapMetaArgs = @(
        $mapMetaProjectFile,
        '/vf',
        '/ss',
        "/od:$mapMetaOutput",
        "/scd:$(Join-Path $cacheRoot 'mapmeta-session')",
        "/bcd:$(Join-Path $cacheRoot 'mapmeta-build')",
        "/data:$(Join-Path $SdkRoot 'SageXml')",
        "/art:$artPaths",
        "/audio:$audioPaths",
        '/tl:1'
    )
    & $bab @mapMetaArgs *> $mapMetaLogPath
    $mapMetaExitCode = $LASTEXITCODE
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
$modOutputRoot = Join-Path $outputRoot 'basicaimodv1.1'
$modManifest = Join-Path $modOutputRoot 'data\mod.manifest'
$modAssetCount = @(Get-ChildItem -LiteralPath (Join-Path $modOutputRoot 'data\mod\assets') -File -ErrorAction SilentlyContinue).Count

if ($babExitCode -ne 0) {
    throw "BinaryAssetBuilder failed with exit code $babExitCode. See $logPath"
}
if ($criticalCount -ne 0) {
    throw "BinaryAssetBuilder reported $criticalCount critical errors. See $logPath"
}
if (-not (Test-Path -LiteralPath $modManifest -PathType Leaf) -or $modAssetCount -eq 0) {
    throw "Expected Mod output was not generated. See $logPath"
}

$mapMetaManifest = Join-Path $mapMetaOutput 'mapmetadata.manifest'
$mapMetaErrorCount = @(Select-String -LiteralPath $mapMetaLogPath -Pattern 'Error:' -SimpleMatch).Count
$mapMetaCriticalCount = @(Select-String -LiteralPath $mapMetaLogPath -Pattern 'Critical:' -SimpleMatch).Count
if ($mapMetaExitCode -ne 0 -or $mapMetaCriticalCount -ne 0 -or $mapMetaErrorCount -ne 0) {
    throw "Map metadata build failed. See $mapMetaLogPath"
}
if (-not (Test-Path -LiteralPath $mapMetaManifest -PathType Leaf)) {
    throw "Map metadata manifest was not generated: $mapMetaManifest"
}

$packageData = Join-Path $packageRoot 'data'
New-Item -ItemType Directory -Path $packageData -Force | Out-Null
$packageManifest = Join-Path $packageData 'mod.manifest'
Copy-Item -LiteralPath $modManifest -Destination $packageManifest

& $mergeTool `
    -ManifestPath $packageManifest `
    -AssetDirectory (Join-Path $modOutputRoot 'data\mod\assets') `
    -Force | Out-Null

Copy-Item -LiteralPath (Join-Path $sourceRoot 'Data\mod.str') -Destination (Join-Path $packageData 'mod.str')
$generatedVersion = Join-Path $modOutputRoot 'data\mo.version'
if (Test-Path -LiteralPath $generatedVersion -PathType Leaf) {
    Copy-Item -LiteralPath $generatedVersion -Destination (Join-Path $packageData 'mod.version')
}
Copy-Item `
    -LiteralPath (Join-Path $compatRoot 'advanced-ai\additionalmaps') `
    -Destination (Join-Path $packageData 'additionalmaps') `
    -Recurse

Copy-Item -LiteralPath $mapMetaManifest -Destination (Join-Path $packageData 'mapmetadata.manifest')
& $mergeTool `
    -ManifestPath (Join-Path $packageData 'mapmetadata.manifest') `
    -AssetDirectory (Join-Path $mapMetaOutput 'mapmetadata\assets') `
    -Force | Out-Null
Copy-Item `
    -LiteralPath (Join-Path $mapMetaOutput 'mapmetadat.version') `
    -Destination (Join-Path $packageData 'mapmetadata.version')

$bigPath = Join-Path $distRoot 'BasicAIModProbe.big'
if (Test-Path -LiteralPath $bigPath) {
    Remove-Item -LiteralPath $bigPath -Force
}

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

$skudefPath = Join-Path $distRoot 'BasicAIModProbe.skudef'
@(
    'mod-game 1.12',
    'add-big BasicAIModProbe.big'
) | Set-Content -LiteralPath $skudefPath -Encoding ascii

$bigHash = (Get-FileHash -LiteralPath $bigPath -Algorithm SHA256).Hash
"$bigHash  BasicAIModProbe.big" | Set-Content -LiteralPath (Join-Path $distRoot 'BasicAIModProbe.sha256') -Encoding ascii

$summary = [ordered]@{
    sdkRoot = $SdkRoot
    runtimeMode = $runtimeMode
    sourceArchiveSha256 = (Get-FileHash -LiteralPath $sourceZip -Algorithm SHA256).Hash
    sourceRoot = $sourceRoot
    binaryAssetBuilderSha256 = $expectedHashes['tools\BinaryAssetBuilder.exe']
    makeBigSha256 = $expectedHashes['tools\MakeBig.exe']
    babExitCode = $babExitCode
    babErrorCount = $errorCount
    babCriticalCount = $criticalCount
    modAssetCount = $modAssetCount
    mapMetaExitCode = $mapMetaExitCode
    mapMetaErrorCount = $mapMetaErrorCount
    mapMetaCriticalCount = $mapMetaCriticalCount
    packageRoot = $packageRoot
    bigPath = $bigPath
    bigBytes = (Get-Item -LiteralPath $bigPath).Length
    bigSha256 = $bigHash
    skudefPath = $skudefPath
}
$summary | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $buildRoot 'build-summary.json') -Encoding utf8

$summary
