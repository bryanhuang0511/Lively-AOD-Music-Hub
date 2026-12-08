# build.ps1 - Clean isolated Lively Wallpaper ZIP packager (ASCII only)
param(
    [switch]$PackageZip,
    [string]$Version = "1.1.0"
)

$ErrorActionPreference = "Stop"
Push-Location -Path $PSScriptRoot
try {

Add-Type -AssemblyName System.IO.Compression.FileSystem

function Audit-ReleaseZip {
    param(
        [string]$ZipPath,
        [string[]]$RequiredEntries,
        [string[]]$ForbiddenSubstrings
    )
    $zip = [System.IO.Compression.ZipFile]::OpenRead($ZipPath)
    try {
        $entries = $zip.Entries | ForEach-Object { $_.FullName -replace '\\', '/' }
        foreach ($req in $RequiredEntries) {
            if ($entries -notcontains $req) {
                throw "ZIP missing required entry '$req': $ZipPath"
            }
        }
        foreach ($entry in $entries) {
            foreach ($bad in $ForbiddenSubstrings) {
                if ($entry.Contains($bad)) {
                    throw "Forbidden dev/temp entry '$entry' found inside release ZIP: $ZipPath"
                }
            }
        }
        $sizeKB = [math]::Round((Get-Item $ZipPath).Length / 1KB, 1)
        Write-Host "PACKAGED CLEAN RELEASE ZIP: $ZipPath ($($entries.Count) entries, $sizeKB KB)"
    } finally {
        $zip.Dispose()
    }
}

Write-Host "== [1/3] Validate root LivelyInfo.json metadata =="
$infoPath = Join-Path $PSScriptRoot "LivelyInfo.json"
if (-not (Test-Path $infoPath)) { throw "Missing LivelyInfo.json" }
$info = Get-Content -Path $infoPath -Raw -Encoding UTF8 | ConvertFrom-Json
if ($info.FileName -ne "index.html") { throw "LivelyInfo.json FileName must be 'index.html', got '$($info.FileName)'" }
if (-not $info.AppVersion.StartsWith($Version)) {
    throw "Version mismatch: LivelyInfo.json AppVersion '$($info.AppVersion)' does not start with '$Version'"
}
Write-Host "Metadata OK: Title='$($info.Title)' AppVersion='$($info.AppVersion)'"

Write-Host "== [2/3] Stage clean AOD Music Hub runtime files =="
$releasesDir = Join-Path $PSScriptRoot "releases"
New-Item -ItemType Directory -Path $releasesDir -Force | Out-Null
$zipName = "Lively_AOD_Music_Hub_v${Version}.zip"
$zipPath = Join-Path $releasesDir $zipName
Remove-Item -Force $zipPath -ErrorAction SilentlyContinue

$stageDir = Join-Path $PSScriptRoot "build\_package_stage"
if (Test-Path $stageDir) { Remove-Item -Recurse -Force $stageDir }
New-Item -ItemType Directory -Path $stageDir -Force | Out-Null

foreach ($folder in @("assets", "css", "js", "tools")) {
    $src = Join-Path $PSScriptRoot $folder
    if (Test-Path $src) {
        Copy-Item -Recurse -Force $src (Join-Path $stageDir $folder)
    }
}
foreach ($file in @("LivelyInfo.json", "index.html", "README.md", "LICENSE")) {
    $src = Join-Path $PSScriptRoot $file
    if (Test-Path $src) {
        Copy-Item -Force $src (Join-Path $stageDir $file)
    }
}

Write-Host "== [3/3] Compress & audit AOD Music Hub ZIP =="
Compress-Archive -Path "$stageDir\*" -DestinationPath $zipPath -CompressionLevel Optimal -Force
Audit-ReleaseZip -ZipPath $zipPath `
    -RequiredEntries @("LivelyInfo.json", "index.html", "assets/preview.png") `
    -ForbiddenSubstrings @("tests/", "docs/", "releases/", "build/", "scratch/", ".git/", "node_modules/", ".log", ".bak", ".tmp")

Remove-Item -Recurse -Force (Join-Path $PSScriptRoot "build") -ErrorAction SilentlyContinue

} finally {
    Pop-Location
}
