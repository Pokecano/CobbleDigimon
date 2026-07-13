# CobbleDigimon DEPLOY script
# Pushes the spec-compliant source (.\CobbleDigimon-addon) straight into the live instance.
# Close Minecraft before running (the game rewrites options.txt on exit).
# For shareable zips instead, use build.ps1.
#
#   assets -> <instance>\resourcepacks\CobbleDigimon.zip  (pack_format 34) + enabled in options.txt
#   data   -> <instance>\datapacks\CobbleDigimon.zip      (pack_format 48)

$ErrorActionPreference = 'Stop'

$root   = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$source = Join-Path $root 'CobbleDigimon-addon'

Write-Host "Deploying CobbleDigimon to the live instance ..." -ForegroundColor Cyan

# --- EDIT THIS if your instance ever moves ---
$instance = "C:\Users\pokec\AppData\Roaming\ModrinthApp\profiles\COBBLEVERSE - Pokemon Adventure [Cobblemon] (1)"

$rpZip = Join-Path $instance 'resourcepacks\CobbleDigimon.zip'
$dpZip = Join-Path $instance 'datapacks\CobbleDigimon.zip'
$optionsFile = Join-Path $instance 'options.txt'
$rpEntry = 'file/CobbleDigimon.zip'   # how an enabled resourcepacks/ zip is named in options.txt

# NOTE: the instance path contains "[Cobblemon]"; PowerShell treats [ ] as wildcards, so we use
# .NET methods (literal paths) throughout.

function Remove-BomFromJson($folder) {
    foreach ($f in [System.IO.Directory]::EnumerateFiles($folder, '*.json', 'AllDirectories')) {
        $b = [System.IO.File]::ReadAllBytes($f)
        if ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF) {
            [System.IO.File]::WriteAllBytes($f, [byte[]]($b[3..($b.Length-1)]))
        }
    }
}

function Build-Zip($subFolder, $packFormat, $description, $outZip) {
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    $src = Join-Path $source $subFolder
    if (-not [System.IO.Directory]::Exists($src)) { throw "No '$subFolder' folder in source" }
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
}

# Make sure the resource pack is enabled in options.txt (insert before the closing ] if missing).
function Enable-ResourcePack {
    if (-not [System.IO.File]::Exists($optionsFile)) { Write-Host "no options.txt - enable the pack in-game once" -ForegroundColor Yellow; return }
    $lines = [System.IO.File]::ReadAllLines($optionsFile)
    for ($i=0; $i -lt $lines.Count; $i++) {
        if ($lines[$i].StartsWith('resourcePacks:')) {
            if ($lines[$i].Contains($rpEntry)) { Write-Host "already enabled in options.txt" -ForegroundColor DarkGray; return }
            $lines[$i] = $lines[$i].TrimEnd().TrimEnd(']') + ",`"$rpEntry`"]"
            [System.IO.File]::WriteAllLines($optionsFile, $lines)
            Write-Host "enabled $rpEntry in options.txt" -ForegroundColor Green
            return
        }
    }
    Write-Host "couldn't find resourcePacks line in options.txt - enable the pack in-game once" -ForegroundColor Yellow
}

if (-not [System.IO.Directory]::Exists($instance)) { throw "Instance not found:`n  $instance" }
if (-not [System.IO.Directory]::Exists($source))   { throw "Source not found:`n  $source" }

Remove-BomFromJson $source
Build-Zip 'assets' 34 'CobbleDigimon visual assets for Minecraft 1.21.1' $rpZip
Write-Host "Resource pack -> $rpZip" -ForegroundColor Green
Build-Zip 'data'   48 'CobbleDigimon data for Minecraft 1.21.1'          $dpZip
Write-Host "Datapack      -> $dpZip" -ForegroundColor Green
Enable-ResourcePack

Write-Host "`nDone. Launch (or F3+T if already running) to see changes. Datapack changes need a world reload." -ForegroundColor Cyan
