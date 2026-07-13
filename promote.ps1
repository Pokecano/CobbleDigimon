# CobbleDigimon PROMOTE script
# Takes a finished mon from WIP\<mon>\ and drops its files into CobbleDigimon-addon at the
# correct (spec-compliant) paths, auto-generating the boilerplate resolver.
#
# Usage:
#   promote.ps1            -> promotes every WIP mon that has a model (*.geo.json)
#   promote.ps1 greymon    -> promotes just that one
#
# Files inside WIP\<mon>\ are detected by TYPE, so any naming works:
#   animation : *.animation.json   (metalgreymon.animation.json OR animation.json)
#   model     : *.geo.json         (metalgreymon.geo.json       OR model.geo.json)
#   texture   : <mon>.png / texture.png / any *.png that isn't *_shiny
#   poser     : any .json with a "poses" block   (poser.json OR metalgreymon.json OR metalgreymon.poser.json)
#   species   : any .json with "baseStats"       (species.json OR metalgreymon.json)
#   language  : xx_yy.json                        (merged into assets/cobblemon/lang/xx_yy.json)
# The resolver is generated for you. notes.md / README are ignored.

param([string]$Mon)

$ErrorActionPreference = 'Stop'
$root  = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$wip   = Join-Path $root 'WIP'
$addon = Join-Path $root 'CobbleDigimon-addon'
$pk    = Join-Path $addon 'assets\cobblemon\bedrock\pokemon'
$tex   = Join-Path $addon 'assets\cobblemon\textures\pokemon'
$spec  = Join-Path $addon 'data\cobblemon\species\digimon'
$lang  = Join-Path $addon 'assets\cobblemon\lang'
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Save-Json($srcFile, $destFile, [bool]$stripQuotes) {
    $text = [System.IO.File]::ReadAllText($srcFile)
    if ($text.Length -gt 0 -and $text[0] -eq [char]0xFEFF) { $text = $text.Substring(1) }   # drop BOM
    if ($stripQuotes) { $text = $text.Replace("'", "") }                                     # bedrock(greymon, ...) not bedrock('greymon', ...)
    New-Item -ItemType Directory -Force -Path (Split-Path $destFile) | Out-Null
    [System.IO.File]::WriteAllText($destFile, $text)
}

function Read-JsonObject($path) {
    try {
        $object = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
    } catch {
        throw "Invalid JSON in '$path': $($_.Exception.Message)"
    }
    if ($null -eq $object -or $object -is [System.Array]) {
        throw "Localization file must contain one JSON object: $path"
    }
    return $object
}

function Merge-LanguageFile($source, $destination) {
    $incoming = Read-JsonObject $source.FullName
    $merged = [ordered]@{}

    if (Test-Path -LiteralPath $destination -PathType Leaf) {
        $existing = Read-JsonObject $destination
        foreach ($property in $existing.PSObject.Properties) {
            $merged[$property.Name] = $property.Value
        }
    }

    $added = 0
    $updated = 0
    foreach ($property in $incoming.PSObject.Properties) {
        if ($merged.Contains($property.Name)) { $updated++ } else { $added++ }
        $merged[$property.Name] = $property.Value
    }

    [System.IO.Directory]::CreateDirectory((Split-Path -Parent $destination)) | Out-Null
    $jsonText = $merged | ConvertTo-Json -Depth 20
    [System.IO.File]::WriteAllText($destination, $jsonText + [Environment]::NewLine, $utf8NoBom)
    Write-Host "  + localization ($($source.Name): $added added, $updated updated)" -ForegroundColor Green
}

function Has-GeoModel($dir) {
    return [bool](Get-ChildItem -Path $dir -File -ErrorAction SilentlyContinue |
                  Where-Object { $_.Name.ToLower().EndsWith('.geo.json') } | Select-Object -First 1)
}

function Promote-Mon($m) {
    $src = Join-Path $wip $m
    if (-not (Test-Path $src)) { throw "No WIP folder for '$m' at $src" }
    Write-Host "Promoting $m ..." -ForegroundColor Cyan

    $files = Get-ChildItem -Path $src -File -ErrorAction SilentlyContinue
    $json  = $files | Where-Object { $_.Name.ToLower().EndsWith('.json') }
    $languages = $json | Where-Object { $_.Name -match '^[a-z]{2}_[a-z]{2}\.json$' }

    # animation: *.animation.json  (or the bare generic name)
    $anim  = $json | Where-Object { $_.Name.ToLower().EndsWith('.animation.json') -or $_.Name -ieq 'animation.json' } | Select-Object -First 1
    # model: *.geo.json
    $model = $json | Where-Object { $_.Name.ToLower().EndsWith('.geo.json') } | Select-Object -First 1
    # texture: prefer <mon>.png / texture.png, else first non-shiny png
    $png   = $files | Where-Object { $_.Name.ToLower().EndsWith('.png') }
    $texture = $png | Where-Object { $_.Name -ieq "$m.png" -or $_.Name -ieq 'texture.png' } | Select-Object -First 1
    if (-not $texture) { $texture = $png | Where-Object { $_.Name -notlike '*_shiny*' } | Select-Object -First 1 }

    # poser vs species: the remaining .json (not animation/model), told apart by content
    $poser = $null; $species = $null
    foreach ($j in $json) {
        if ($anim  -and $j.FullName -eq $anim.FullName)  { continue }
        if ($model -and $j.FullName -eq $model.FullName) { continue }
        if ($j.Name -match '^[a-z]{2}_[a-z]{2}\.json$') { continue }
        $c = Get-Content $j.FullName -Raw
        if     ($c -match '"poses"\s*:')                                   { if (-not $poser)   { $poser   = $j } }
        elseif ($c -match '"baseStats"\s*:' -or $c -match '"primaryType"') { if (-not $species) { $species = $j } }
        # a hand-made resolver (has "variations") is ignored - we generate our own
    }

    if ($anim)    { Save-Json $anim.FullName    (Join-Path $pk "animations\$m\$m.animation.json") $false; Write-Host "  + animation  ($($anim.Name))"    -ForegroundColor Green } else { Write-Warning "  no *.animation.json found" }
    if ($model)   { Save-Json $model.FullName   (Join-Path $pk "models\$m\$m.geo.json")           $false; Write-Host "  + model      ($($model.Name))"   -ForegroundColor Green } else { Write-Warning "  no *.geo.json found" }
    if ($poser)   { Save-Json $poser.FullName   (Join-Path $pk "posers\$m.json")                  $true;  Write-Host "  + poser      ($($poser.Name))"   -ForegroundColor Green } else { Write-Warning "  no poser (.json with a `"poses`" block) found" }
    if ($species) { Save-Json $species.FullName (Join-Path $spec "$m.json")                       $false; Write-Host "  + species    ($($species.Name))" -ForegroundColor Green } else { Write-Warning "  no species (.json with `"baseStats`") found" }
    if ($texture) {
        $dt = Join-Path $tex "$m\$m.png"
        New-Item -ItemType Directory -Force -Path (Split-Path $dt) | Out-Null
        Copy-Item $texture.FullName $dt -Force; Write-Host "  + texture    ($($texture.Name))" -ForegroundColor Green
    } else { Write-Warning "  no texture .png found" }

    if ($languages) {
        foreach ($language in $languages) {
            Merge-LanguageFile $language (Join-Path $lang $language.Name)
        }
    } else {
        Write-Warning "  no localization files matching xx_yy.json found"
    }

    # resolver (generated)
    $resolver = "{`n  `"species`": `"cobblemon:$m`",`n  `"order`": 0,`n  `"variations`": [`n    {`n      `"aspects`": [],`n      `"poser`": `"cobblemon:$m`",`n      `"model`": `"cobblemon:$m.geo`",`n      `"texture`": `"cobblemon:textures/pokemon/$m/$m.png`"`n    }`n  ]`n}"
    $rd = Join-Path $pk "resolvers\$m\0_$($m)_base.json"
    New-Item -ItemType Directory -Force -Path (Split-Path $rd) | Out-Null
    [System.IO.File]::WriteAllText($rd, $resolver)
    Write-Host "  + resolver   (generated)" -ForegroundColor Green
}

if (-not (Test-Path $addon)) { throw "CobbleDigimon-addon not found at $addon" }

if ($Mon) {
    Promote-Mon $Mon
} else {
    $mons = Get-ChildItem -Path $wip -Directory |
            Where-Object { $_.Name -notlike '_*' -and (Has-GeoModel $_.FullName) } |
            Select-Object -ExpandProperty Name
    if (-not $mons) { Write-Host "No promotable mons (none have a *.geo.json yet)." -ForegroundColor Yellow; return }
    Write-Host "Promoting: $($mons -join ', ')" -ForegroundColor Cyan
    foreach ($m in $mons) { Promote-Mon $m }
}

Write-Host "`nDone. Now run build.bat (share) or deploy.bat (push to your instance)." -ForegroundColor Cyan
