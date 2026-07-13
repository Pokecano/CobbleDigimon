# CobbleDigimon BUILD script
# Produces distributable zips from the spec-compliant source in .\CobbleDigimon-addon
# (single 'cobblemon' namespace, per the official Cobblemon custom-Pokemon guide).
# For pushing straight into your own instance, use deploy.ps1 instead.
#
# Output (in .\dist):
#   CobbleDigimon-Resources.zip  -> a resource pack  (assets, pack_format 34)  goes in resourcepacks/
#   CobbleDigimon-Data.zip       -> a data pack      (data,   pack_format 48)  goes in datapacks/

$ErrorActionPreference = 'Stop'

$root   = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$source = Join-Path $root 'CobbleDigimon-addon'   # spec-compliant source of truth
$dist   = Join-Path $root 'dist'

Write-Host "Building CobbleDigimon from $source ..." -ForegroundColor Cyan

if (-not [System.IO.Directory]::Exists($source)) { throw "Source not found: $source" }

function Remove-BomFromJson($folder) {
    foreach ($f in [System.IO.Directory]::EnumerateFiles($folder, '*.json', 'AllDirectories')) {
        $b = [System.IO.File]::ReadAllBytes($f)
        if ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF) {
            [System.IO.File]::WriteAllBytes($f, [byte[]]($b[3..($b.Length-1)]))
        }
    }
}

# Build a zip from one subfolder of the source (e.g. 'assets' or 'data') plus an inline pack.mcmeta.
# Uses .NET with forward-slash entry names so it's valid on every platform
# (PowerShell's Compress-Archive writes backslashes, which Minecraft can't read).
function Build-Zip($subFolder, $packFormat, $description, $outZip) {
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    $src = Join-Path $source $subFolder
    if (-not [System.IO.Directory]::Exists($src)) { Write-Host "skip: no '$subFolder'" -ForegroundColor Yellow; return }
    [System.IO.Directory]::CreateDirectory((Split-Path $outZip)) | Out-Null
    if ([System.IO.File]::Exists($outZip)) { [System.IO.File]::Delete($outZip) }

    $fs  = [System.IO.File]::Open($outZip, [System.IO.FileMode]::Create)
    $zip = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        $meta = $zip.CreateEntry('pack.mcmeta')
        $sw = New-Object System.IO.StreamWriter($meta.Open())
        $sw.Write("{`n  `"pack`": {`n    `"pack_format`": $packFormat,`n    `"description`": `"$description`"`n  }`n}")
        $sw.Close()
        $base = (Resolve-Path $source).Path
        foreach ($f in [System.IO.Directory]::EnumerateFiles($src, '*', 'AllDirectories')) {
            $rel = $f.Substring($base.Length + 1).Replace('\', '/')
            $e = $zip.CreateEntry($rel, [System.IO.Compression.CompressionLevel]::Optimal)
            $es = $e.Open(); $bytes = [System.IO.File]::ReadAllBytes($f); $es.Write($bytes,0,$bytes.Length); $es.Close()
        }
    } finally { $zip.Dispose(); $fs.Close() }
    Write-Host "Built $outZip" -ForegroundColor Green
}

Remove-BomFromJson $source
Build-Zip 'assets' 34 'CobbleDigimon visual assets for Minecraft 1.21.1' (Join-Path $dist 'CobbleDigimon-Resources.zip')
Build-Zip 'data'   48 'CobbleDigimon data for Minecraft 1.21.1'          (Join-Path $dist 'CobbleDigimon-Data.zip')

Write-Host "`nDone. Share the two zips from .\dist (Resources -> resourcepacks, Data -> datapacks)." -ForegroundColor Cyan
