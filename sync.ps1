$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$source = Join-Path $repoRoot "ExtendedBags"
$dests = @(
    "E:\Games\World of Warcraft\_forever_\Interface\AddOns\ExtendedBags",
    "E:\Games\World of Warcraft\_retail_\Interface\AddOns\ExtendedBags"
)
$legacyDests = @(
    "E:\Games\World of Warcraft\_forever_\Interface\AddOns\DaylightUI_ExtendedBags",
    "E:\Games\World of Warcraft\_retail_\Interface\AddOns\DaylightUI_ExtendedBags"
)

if (-not (Test-Path $source)) {
    Write-Error "Source addon folder not found: $source"
    exit 1
}

foreach ($legacyDest in $legacyDests) {
    if (Test-Path $legacyDest) {
        Remove-Item -Path $legacyDest -Recurse -Force
        Write-Host "Removed legacy folder -> $legacyDest"
    }
}

foreach ($dest in $dests) {
    $parentDir = Split-Path -Parent $dest
    if (-not (Test-Path $parentDir)) {
        Write-Host "Skipped (AddOns folder not found) -> $parentDir"
        continue
    }

    New-Item -ItemType Directory -Force -Path $dest | Out-Null

    # Mirror only the addon folder into each WoW testing directory.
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
        Write-Error "robocopy failed for $dest with exit code $rc"
        exit $rc
    }

    Write-Host "Synced ExtendedBags -> $dest"
}
