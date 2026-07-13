# CobbleDigimon MAKE-POSER script
# Builds WIP\<mon>\poser.json from poser.template.json + the mon's model and animation files.
# It reads which animations the mon actually has and emits only the matching poses,
# picks the root bone and head bone from the model, and writes valid (quote-free) references.
#
# Usage:
#   make-poser.ps1 metalgreymon
# then tune portraitScale/Translation in game (F3+T) and run promote.bat metalgreymon

param([Parameter(Mandatory=$true)][string]$Mon)

$ErrorActionPreference = 'Stop'
$root = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$src  = Join-Path $root "WIP\$Mon"
$tpl  = Join-Path $root 'poser.template.json'
if (-not (Test-Path $src)) { throw "No WIP folder for '$Mon' at $src" }
if (-not (Test-Path $tpl)) { throw "Missing poser.template.json next to this script" }

$t = Get-Content $tpl -Raw | ConvertFrom-Json

function Num($x) { ([double]$x).ToString([System.Globalization.CultureInfo]::InvariantCulture) }
function Q($s)   { '"' + $s + '"' }

# --- model: root bone + bone list ---
$geo = Get-ChildItem $src -File -ErrorAction SilentlyContinue | Where-Object { $_.Name.ToLower().EndsWith('.geo.json') } | Select-Object -First 1
$rootBone = $Mon; $bones = @()
if ($geo) {
    $m = Get-Content $geo.FullName -Raw | ConvertFrom-Json
    $bones = @($m.'minecraft:geometry'[0].bones | ForEach-Object { $_.name })
    if ($bones.Count -gt 0) { $rootBone = $bones[0] }
} else { Write-Warning "no *.geo.json found - using rootBone '$Mon'" }

# head bone (for 'look')
$headBone = $null
foreach ($h in $t.headBoneCandidates) { if ($bones -contains $h) { $headBone = $h; break } }
$useLook = ($t.look -eq $true) -and $headBone

# --- animations available (short names, last segment of animation.X.Y) ---
$anim = Get-ChildItem $src -File -ErrorAction SilentlyContinue | Where-Object { $_.Name.ToLower().EndsWith('.animation.json') } | Select-Object -First 1
if (-not $anim) { throw "no *.animation.json in $src - can't build a poser" }
$a = Get-Content $anim.FullName -Raw | ConvertFrom-Json
$avail = @{}
foreach ($p in $a.animations.PSObject.Properties.Name) { $avail[($p -split '\.')[-1]] = $true }

# --- assemble poser JSON as text ---
$lines = New-Object System.Collections.Generic.List[string]
$lines.Add('{')
$f = $t.framing
$lines.Add('  "portraitScale": '       + (Num $f.portraitScale) + ',')
$lines.Add('  "portraitTranslation": [' + (($f.portraitTranslation | ForEach-Object { Num $_ }) -join ', ') + '],')
$lines.Add('  "profileScale": '        + (Num $f.profileScale) + ',')
$lines.Add('  "profileTranslation": [' + (($f.profileTranslation | ForEach-Object { Num $_ }) -join ', ') + '],')
if ($useLook) { $lines.Add('  "head": ' + (Q $headBone) + ',') }
if ($t.faintAnimation -and $avail[$t.faintAnimation]) { $lines.Add('  "faint": ' + (Q "bedrock($Mon, $($t.faintAnimation))") + ',') }
$lines.Add('  "rootBone": ' + (Q $rootBone) + ',')
$lines.Add('  "poses": {')

$blocks = New-Object System.Collections.Generic.List[string]
foreach ($pose in $t.poses) {
    $resolved = $null
    foreach ($cand in $pose.anim) { if ($avail[$cand]) { $resolved = $cand; break } }
    if (-not $resolved) { continue }
    $anims = @()
    if ($pose.look -and $useLook) { $anims += (Q 'look') }
    $anims += (Q "bedrock($Mon, $resolved)")
    $pt = ($pose.poseTypes | ForEach-Object { Q $_ }) -join ', '
    $blk  = '    ' + (Q $pose.name) + ": {`n"
    $blk += "      `"poseTypes`": [$pt],`n"
    if ($pose.isBattle) { $blk += "      `"isBattle`": true,`n" }
    $blk += '      "animations": [' + ($anims -join ', ') + "]`n"
    $blk += '    }'
    $blocks.Add($blk)
    Write-Host "  + $($pose.name)  ->  bedrock($Mon, $resolved)" -ForegroundColor Green
}
if ($blocks.Count -eq 0) { throw "None of the template poses matched this mon's animations: $($avail.Keys -join ', ')" }
$lines.Add(($blocks -join ",`n"))
$lines.Add('  }')
$lines.Add('}')

$out = Join-Path $src 'poser.json'
if (Test-Path $out) { Copy-Item $out "$out.bak" -Force; Write-Host "(existing poser.json backed up to poser.json.bak)" -ForegroundColor DarkGray }
[System.IO.File]::WriteAllText($out, ($lines -join "`n") + "`n")

Write-Host "`nWrote $out" -ForegroundColor Cyan
Write-Host ($(if ($useLook) { "head bone '$headBone' found - 'look' enabled" } else { "no head bone matched - 'look' skipped" })) -ForegroundColor DarkGray
Write-Host "Tune portraitScale/Translation in game (F3+T), then: promote.bat $Mon" -ForegroundColor Cyan
