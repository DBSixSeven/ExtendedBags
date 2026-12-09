$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$source = Join-Path $repoRoot "ExtendedBags"
$dest = "E:\Games\World of Warcraft\_forever_\Interface\AddOns\ExtendedBags"
$legacyDest = "E:\Games\World of Warcraft\_forever_\Interface\AddOns\DaylightUI_ExtendedBags"

if (-not (Test-Path $source)) {
    Write-Error "Source addon folder not found: $source"
    exit 1
}

if (Test-Path $legacyDest) {
    Remove-Item -Path $legacyDest -Recurse -Force
    Write-Host "Removed legacy folder -> $legacyDest"
}

New-Item -ItemType Directory -Force -Path $dest | Out-Null

# Mirror only the addon folder into the WoW testing directory.
$robocopyArgs = @(
    $source,
    $dest,
    "/MIR",
    "/NFL",
    "/NDL",
    "/NJH",
    "/NJS",
    "/NP"
)

& robocopy @robocopyArgs | Out-Null
$rc = $LASTEXITCODE
if ($rc -ge 8) {
    Write-Error "robocopy failed with exit code $rc"
    exit $rc
}

Write-Host "Synced ExtendedBags -> $dest"
