param([Parameter(Mandatory=$true)][string]$Apk)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$source = (Resolve-Path -LiteralPath $Apk).Path
$zip=[IO.Compression.ZipFile]::OpenRead($source)
$tmp = [IO.Path]::GetTempFileName()
try {
    [IO.Compression.ZipFileExtensions]::ExtractToFile($zip.GetEntry('AndroidManifest.xml'),$tmp,$true)
    Get-FileHash -Algorithm SHA256 -LiteralPath $source | Format-List
    $node = (Get-Command node.exe -ErrorAction SilentlyContinue).Source
    if (!$node) {
        $root = Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
          Where-Object {$_.DisplayName -eq 'DevEco Studio'} | Select-Object -First 1 -ExpandProperty InstallLocation
        $node = Join-Path $root 'tools\node\node.exe'
    }
    & $node "$PSScriptRoot\manifest.cjs" $tmp
    $paths = $zip.Entries.FullName
    $paths | Where-Object {$_ -match '^classes[0-9]*\.dex$|^lib/.+\.so$|^assets/flutter_assets/'} |
        Group-Object { $_.Split('/')[0] -replace '^classes[0-9]*\.dex$','DEX' } | Format-Table Count,Name
    $files=Get-Content -LiteralPath (Join-Path $PSScriptRoot '../SOURCES.md') -Encoding UTF8 |
        Where-Object { $_ -like '- assets/flutter_assets/assets/images/*' } | ForEach-Object { $_.Substring(2) }
    $media = Join-Path $PSScriptRoot '../entry/src/main/resources/base/media'
    $different=0
    foreach($path in $files){
        $entry=$zip.GetEntry($path)
        if(!$entry){ $different++; Write-Warning "Missing: $path"; continue }
        $inputStream=$entry.Open()
        try { $srcHash = (Get-FileHash -InputStream $inputStream -Algorithm SHA256).Hash }
        finally { $inputStream.Dispose() }
        $dstHash = (Get-FileHash -LiteralPath (Join-Path $media $entry.Name) -Algorithm SHA256).Hash
        if($srcHash -ne $dstHash){ $different++; Write-Warning "Mismatch: $path" }
    }
    Write-Output "Images checked = $($files.Count), mismatches = $different"
} finally {
    $zip.Dispose()
    Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue
}
