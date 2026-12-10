[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$ManifestPath,

    [Parameter(Mandatory)]
    [string]$AssetDirectory,

    [switch]$Force
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$ManifestPath = [System.IO.Path]::GetFullPath($ManifestPath)
$AssetDirectory = [System.IO.Path]::GetFullPath($AssetDirectory)

if (-not (Test-Path -LiteralPath $ManifestPath -PathType Leaf)) {
    throw "Manifest not found: $ManifestPath"
}
if (-not (Test-Path -LiteralPath $AssetDirectory -PathType Container)) {
    throw "Asset directory not found: $AssetDirectory"
}

$manifest = [System.IO.File]::ReadAllBytes($ManifestPath)
if ($manifest.Length -lt 48) {
    throw "Manifest is too small: $ManifestPath"
}

$isBigEndian = $manifest[0] -ne 0
if ($isBigEndian) {
    throw 'Big-endian SAGE manifests are not supported by this probe.'
}

$version = [BitConverter]::ToUInt16($manifest, 2)
if ($version -ne 6) {
    throw "Expected SAGE stream version 6, found $version."
}

$streamChecksum = [BitConverter]::ToUInt32($manifest, 4)
$assetCount = [BitConverter]::ToUInt32($manifest, 12)
$manifestOffset = 48

$instanceStream = [System.IO.MemoryStream]::new()
$relocationStream = [System.IO.MemoryStream]::new()
$importsStream = [System.IO.MemoryStream]::new()
$instanceWriter = [System.IO.BinaryWriter]::new($instanceStream)
$relocationWriter = [System.IO.BinaryWriter]::new($relocationStream)
$importsWriter = [System.IO.BinaryWriter]::new($importsStream)

try {
    $instanceWriter.Write($streamChecksum)
    $relocationWriter.Write($streamChecksum)
    $importsWriter.Write($streamChecksum)

    for ($assetIndex = 0; $assetIndex -lt $assetCount; $assetIndex++) {
        if (($manifestOffset + 48) -gt $manifest.Length) {
            throw "Manifest ended while reading asset index $assetIndex."
        }

        $typeId = [BitConverter]::ToUInt32($manifest, $manifestOffset)
        $instanceId = [BitConverter]::ToUInt32($manifest, $manifestOffset + 4)
        $typeHash = [BitConverter]::ToUInt32($manifest, $manifestOffset + 8)
        $instanceHash = [BitConverter]::ToUInt32($manifest, $manifestOffset + 12)
        $expectedInstanceBytes = [BitConverter]::ToUInt32($manifest, $manifestOffset + 32)
        $expectedRelocationBytes = [BitConverter]::ToUInt32($manifest, $manifestOffset + 36)
        $expectedImportsBytes = [BitConverter]::ToUInt32($manifest, $manifestOffset + 40)
        $manifestOffset += 48

        $assetName = '{0:x8}.{1:x8}.{2:x8}.{3:x8}.asset' -f $typeId, $typeHash, $instanceId, $instanceHash
        $assetPath = Join-Path $AssetDirectory $assetName
        if (-not (Test-Path -LiteralPath $assetPath -PathType Leaf)) {
            throw "Missing asset fragment: $assetName"
        }

        $asset = [System.IO.File]::ReadAllBytes($assetPath)
        if ($asset.Length -lt 32) {
            throw "Asset fragment is too small: $assetName"
        }

        $assetTypeId = [BitConverter]::ToUInt32($asset, 0)
        $assetInstanceId = [BitConverter]::ToUInt32($asset, 4)
        $assetTypeHash = [BitConverter]::ToUInt32($asset, 8)
        $assetInstanceHash = [BitConverter]::ToUInt32($asset, 12)
        $instanceBytes = [BitConverter]::ToUInt32($asset, 16)
        $relocationBytes = [BitConverter]::ToUInt32($asset, 20)
        $importsBytes = [BitConverter]::ToUInt32($asset, 24)
        if (
            $assetTypeId -ne $typeId -or
            $assetInstanceId -ne $instanceId -or
            $assetTypeHash -ne $typeHash -or
            $assetInstanceHash -ne $instanceHash -or
            $instanceBytes -ne $expectedInstanceBytes -or
            $relocationBytes -ne $expectedRelocationBytes -or
            $importsBytes -ne $expectedImportsBytes
        ) {
            throw "Asset fragment does not match manifest: $assetName"
        }

        $assetOffset = 32
        $expectedLength = $assetOffset + $instanceBytes + $relocationBytes + $importsBytes
        if ($expectedLength -ne $asset.Length) {
            throw "Unexpected asset length for ${assetName}: expected $expectedLength, found $($asset.Length)"
        }

        $instanceWriter.Write($asset, $assetOffset, $instanceBytes)
        $assetOffset += $instanceBytes
        $relocationWriter.Write($asset, $assetOffset, $relocationBytes)
        $assetOffset += $relocationBytes
        $importsWriter.Write($asset, $assetOffset, $importsBytes)
    }
}
finally {
    $instanceWriter.Dispose()
    $relocationWriter.Dispose()
    $importsWriter.Dispose()
}

$outputBase = [System.IO.Path]::ChangeExtension($ManifestPath, $null).TrimEnd('.')
$outputs = [ordered]@{
    bin = "$outputBase.bin"
    imp = "$outputBase.imp"
    relo = "$outputBase.relo"
}

foreach ($path in $outputs.Values) {
    if ((Test-Path -LiteralPath $path) -and -not $Force) {
        throw "Output already exists: $path"
    }
}

[System.IO.File]::WriteAllBytes($outputs.bin, $instanceStream.ToArray())
[System.IO.File]::WriteAllBytes($outputs.imp, $importsStream.ToArray())
[System.IO.File]::WriteAllBytes($outputs.relo, $relocationStream.ToArray())

[pscustomobject]@{
    Manifest = $ManifestPath
    Assets = $assetCount
    Bin = $outputs.bin
    BinBytes = (Get-Item -LiteralPath $outputs.bin).Length
    Imp = $outputs.imp
    ImpBytes = (Get-Item -LiteralPath $outputs.imp).Length
    Relo = $outputs.relo
    ReloBytes = (Get-Item -LiteralPath $outputs.relo).Length
}
