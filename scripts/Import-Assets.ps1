#Requires -Version 7.0
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Apk)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$node = (Get-Command node -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
$file = (Resolve-Path -LiteralPath $Apk).Path
$expected = 'E8D4619F5D7B2C69CFEDC0C274A31417577F829945B94894AA0BCCC1F88BFA10'
if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $expected) {
    throw 'This importer requires the exact 10.68.0 APK identified in analysis/REPORT.md.'
}

$prefix = 'assets/flutter_assets/assets/'
$images = @(Get-Content -LiteralPath (Join-Path $root 'SOURCES.md') -Encoding utf8 |
    Where-Object { $_ -like "- $($prefix)images/*" } | ForEach-Object { $_.Substring(2) })
if ($images.Count -ne 169) { throw 'Unexpected number of resources in SOURCES.md' }
$data = @(
    'ch_cities', 'common_tarot', 'common_dice_place', 'common_dice_planet', 'common_dice_star',
    'hp_interpret_social', 'hp_overview_readings', 'maya_calendar', 'hp_interpret_readings', 'hp_composite_readings'
)
$main = Join-Path $root 'entry/src/main'
$media = Join-Path $main 'resources/base/media'
$core = Join-Path $main 'ets/core'
$temp = Join-Path ([IO.Path]::GetTempPath()) ('yuandao-' + [Guid]::NewGuid().ToString('N'))
[IO.Directory]::CreateDirectory($temp) | Out-Null
try {
    $zip = [IO.Compression.ZipFile]::OpenRead($file)
    try {
        $entries = $images + @($data | ForEach-Object { "$($prefix)data/$_.json" })
        foreach ($path in $entries) {
            $item = $zip.GetEntry($path)
            if (!$item -or $item.Name -notmatch '^[a-zA-Z0-9_]+\.(json|png|webp)$') { throw "Unexpected entry $path" }
            [IO.Compression.ZipFileExtensions]::ExtractToFile($item, (Join-Path $temp $item.Name), $false)
        }
    } finally {
        $zip.Dispose()
    }
    & $node (Join-Path $PSScriptRoot 'catalog.mjs') $temp
    if ($LASTEXITCODE -ne 0) { throw 'Catalog generation failed' }
    [IO.Directory]::CreateDirectory($media) | Out-Null
    foreach ($path in $images) {
        $name = [IO.Path]::GetFileName($path)
        [IO.File]::Copy((Join-Path $temp $name), (Join-Path $media $name), $true)
    }
    foreach ($name in 'catalog.js', 'readings.js') {
        [IO.File]::Copy((Join-Path $temp $name), (Join-Path $core $name), $true)
    }
    Write-Output "Imported $($images.Count) images and two data modules."
} finally {
    # Only remove the individual files generated under this invocation's temporary directory.
    [IO.Directory]::GetFiles($temp) | ForEach-Object { [IO.File]::Delete($_) }
    [IO.Directory]::Delete($temp)
}
