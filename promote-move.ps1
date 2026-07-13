# Promotes one flat WIP move folder into CobbleDigimon-addon.
#
# Usage:
#   .\promote-move.ps1 giga_destroyer
#   .\promote-move.ps1 WIP\MOVES\giga_destroyer
#   .\promote-move.ps1 giga_destroyer -DryRun
#
# Recognized files:
#   *.js       -> data\cobblemon\moves\
#   xx_yy.json -> merged into assets\cobblemon\lang\xx_yy.json
# Other files, including README.md, are ignored.

param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Move,

    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$root = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$addon = Join-Path $root 'CobbleDigimon-addon'
$defaultMoveRoot = Join-Path $root 'WIP\MOVES'
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Resolve-MoveFolder([string]$value) {
    if ([System.IO.Path]::IsPathRooted($value)) {
        $candidate = $value
    } elseif (Test-Path -LiteralPath (Join-Path $root $value) -PathType Container) {
        $candidate = Join-Path $root $value
    } else {
        $candidate = Join-Path $defaultMoveRoot $value
    }

    if (-not (Test-Path -LiteralPath $candidate -PathType Container)) {
        throw "Move folder not found: $candidate"
    }
    return (Resolve-Path -LiteralPath $candidate).Path
}

function Read-JsonObject([string]$path) {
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

function Merge-LanguageFile([System.IO.FileInfo]$source, [string]$destination) {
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

    if ($DryRun) {
        Write-Host "  would merge $($source.Name) -> $destination ($added added, $updated updated)" -ForegroundColor Yellow
        return
    }

    [System.IO.Directory]::CreateDirectory((Split-Path -Parent $destination)) | Out-Null
    $json = $merged | ConvertTo-Json -Depth 20
    [System.IO.File]::WriteAllText($destination, $json + [Environment]::NewLine, $utf8NoBom)
    Write-Host "  + localization $($source.Name) ($added added, $updated updated)" -ForegroundColor Green
}

if (-not (Test-Path -LiteralPath $addon -PathType Container)) {
    throw "CobbleDigimon-addon not found at $addon"
}

$sourceFolder = Resolve-MoveFolder $Move
$files = Get-ChildItem -LiteralPath $sourceFolder -File
$scripts = @($files | Where-Object { $_.Extension -ieq '.js' })
$languages = @($files | Where-Object { $_.Name -match '^[a-z]{2}_[a-z]{2}\.json$' })

if ($scripts.Count -eq 0) {
    throw "No move .js file found in $sourceFolder"
}
if ($scripts.Count -gt 1) {
    throw "Expected one move .js file in $sourceFolder, found $($scripts.Count): $($scripts.Name -join ', ')"
}

$script = $scripts[0]
$moveDestination = Join-Path $addon "data\cobblemon\moves\$($script.Name)"
Write-Host "Promoting move from $sourceFolder" -ForegroundColor Cyan

if ($DryRun) {
    Write-Host "  would copy $($script.Name) -> $moveDestination" -ForegroundColor Yellow
} else {
    [System.IO.Directory]::CreateDirectory((Split-Path -Parent $moveDestination)) | Out-Null
    Copy-Item -LiteralPath $script.FullName -Destination $moveDestination -Force
    Write-Host "  + move definition $($script.Name)" -ForegroundColor Green
}

if ($languages.Count -eq 0) {
    Write-Warning 'No localization files matching xx_yy.json were found.'
} else {
    foreach ($language in $languages) {
        $languageDestination = Join-Path $addon "assets\cobblemon\lang\$($language.Name)"
        Merge-LanguageFile $language $languageDestination
    }
}

if ($DryRun) {
    Write-Host 'Dry run complete; no files were changed.' -ForegroundColor Cyan
} else {
    Write-Host 'Move promotion complete.' -ForegroundColor Cyan
}
