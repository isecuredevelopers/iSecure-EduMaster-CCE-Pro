param(
    [string]$PublicReleasesRepo = "isecuredevelopers/iSecure-EduMaster-CCE-Pro-Releases",
    [string]$PrivateSourceRepo = "isecuredevelopers/iSecure-EduMaster-CCE-Pro",
    [switch]$SkipBuild,
    [switch]$SyncFromPrivateCiTag
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host " iSecure EduMaster CCE Pro - Public Releases Publisher" -ForegroundColor Cyan
Write-Host " Private Source Repo : $PrivateSourceRepo"
Write-Host " Public Releases Repo: $PublicReleasesRepo"
Write-Host "==================================================================" -ForegroundColor Cyan

# 1. Read version & build from pubspec.yaml
$pubspec = Get-Content "$ProjectRoot\pubspec.yaml" -Raw
if ($pubspec -match '(?m)^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)') {
    $Version = $Matches[1]
    $BuildNum = [int]$Matches[2]
} else {
    throw "Could not parse version: X.Y.Z+B from pubspec.yaml"
}
$TagName = "v$Version"
Write-Host "`nDetected Version: $Version (build $BuildNum) | Tag: $TagName" -ForegroundColor Green

# 2. Verify GitHub CLI auth and destination public Releases repo
gh auth status | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw "GitHub CLI is not authenticated. Run 'gh auth login' first."
}

$repoCheck = gh repo view $PublicReleasesRepo --json name,isPrivate 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "`n[ACTION REQUIRED] Public Releases repo '$PublicReleasesRepo' does not exist yet." -ForegroundColor Yellow
    Write-Host "Create an empty PUBLIC repository named 'iSecure-EduMaster-CCE-Pro-Releases' under 'isecuredevelopers' (or run 'gh auth login' as isecuredevelopers & execute):"
    Write-Host "  gh repo create $PublicReleasesRepo --public --description `"Official public release binaries for iSecure EduMaster CCE Pro`"" -ForegroundColor White
    exit 1
}
$repoMeta = $repoCheck | ConvertFrom-Json
if ($repoMeta.isPrivate -eq $true) {
    throw "'$PublicReleasesRepo' must be PUBLIC so customer Windows & Android apps can download updates without exposing your private source repository."
}

# 3. Prepare staging output
$PublishDir = "$ProjectRoot\build\release_publish\$TagName"
if (Test-Path $PublishDir) {
    Remove-Item -Recurse -Force $PublishDir
}
New-Item -ItemType Directory -Path $PublishDir -Force | Out-Null

$ZipName = "iSecure-EduMaster-CCE-Pro-$TagName-Windows.zip"
$ApkName = "iSecure-EduMaster-CCE-Pro-$TagName-Android.apk"
$ZipPath = "$PublishDir\$ZipName"
$ApkPath = "$PublishDir\$ApkName"
$ManifestPath = "$PublishDir\version.json"

if ($SyncFromPrivateCiTag) {
    Write-Host "`nDownloading built CI binaries from private repo release $TagName..."
    gh release download $TagName -R $PrivateSourceRepo -p $ZipName -p $ApkName -D $PublishDir
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to download $TagName assets from $PrivateSourceRepo."
    }
} else {
    if (-not $SkipBuild) {
        Write-Host "`n[1/4] Building Windows Release executable..."
        flutter build windows --release
        if ($LASTEXITCODE -ne 0) { throw "flutter build windows --release failed." }

        Write-Host "`n[2/4] Building Android Release APK..."
        flutter build apk --release
        if ($LASTEXITCODE -ne 0) { throw "flutter build apk --release failed." }
    }

    $WinReleaseDir = "$ProjectRoot\build\windows\x64\runner\Release"
    $BuiltApkPath = "$ProjectRoot\build\app\outputs\flutter-apk\app-release.apk"
    if (-not (Test-Path "$WinReleaseDir\myschool.exe")) {
        throw "Windows release binary not found at $WinReleaseDir\myschool.exe"
    }
    if (-not (Test-Path $BuiltApkPath)) {
        throw "Android release APK not found at $BuiltApkPath"
    }

    Write-Host "`n[3/4] Packaging $ZipName and $ApkName..."
    Compress-Archive -Path "$WinReleaseDir\*" -DestinationPath $ZipPath -Force
    Copy-Item -Path $BuiltApkPath -Destination $ApkPath -Force
}

# 4. Compute SHA-256 digests and exact sizes
$ApkSize = (Get-Item $ApkPath).Length
$ZipSize = (Get-Item $ZipPath).Length
$ApkSha256 = (Get-FileHash -Path $ApkPath -Algorithm SHA256).Hash.ToLower()
$ZipSha256 = (Get-FileHash -Path $ZipPath -Algorithm SHA256).Hash.ToLower()

$ExistingManifest = Get-Content "$ProjectRoot\version.json" -Raw | ConvertFrom-Json
$ManifestObject = [ordered]@{
    version = $Version
    build = $BuildNum
    release_date = (Get-Date -Format "yyyy-MM-dd")
    title = "iSecure EduMaster CCE Pro $TagName"
    changelog = $ExistingManifest.changelog
    download_url = "https://github.com/$PublicReleasesRepo/releases/latest"
    android_download_url = "https://github.com/$PublicReleasesRepo/releases/download/$TagName/$ApkName"
    windows_download_url = "https://github.com/$PublicReleasesRepo/releases/download/$TagName/$ZipName"
    android_size_bytes = $ApkSize
    windows_size_bytes = $ZipSize
    android_sha256 = $ApkSha256
    windows_sha256 = $ZipSha256
    is_mandatory = [bool]$ExistingManifest.is_mandatory
}

$ManifestJson = $ManifestObject | ConvertTo-Json -Depth 4
[System.IO.File]::WriteAllText($ManifestPath, "$ManifestJson`n", (New-Object System.Text.UTF8Encoding $false))

Write-Host "`n[4/4] Publishing $TagName manifest & binaries to public repo $PublicReleasesRepo..."
# Sync version.json onto main branch of PublicReleasesRepo FIRST so completely empty repos initialize cleanly (zero source code)
$ManifestBase64 = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes("$ManifestJson`n"))
$ExistingRemoteFile = gh api "repos/$PublicReleasesRepo/contents/version.json" 2>$null
if ($LASTEXITCODE -eq 0 -and $ExistingRemoteFile) {
    $RemoteSha = ($ExistingRemoteFile | ConvertFrom-Json).sha
    gh api --method PUT "repos/$PublicReleasesRepo/contents/version.json" `
        -f message="chore: update release manifest to $TagName" `
        -f content="$ManifestBase64" `
        -f sha="$RemoteSha" | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Failed to update version.json in $PublicReleasesRepo" }
} else {
    gh api --method PUT "repos/$PublicReleasesRepo/contents/version.json" `
        -f message="chore: publish release manifest $TagName" `
        -f content="$ManifestBase64" | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Failed to initialize version.json in $PublicReleasesRepo" }
}

gh release view $TagName -R $PublicReleasesRepo *> $null
if ($LASTEXITCODE -eq 0) {
    gh release upload $TagName -R $PublicReleasesRepo $ZipPath $ApkPath $ManifestPath --clobber
    if ($LASTEXITCODE -ne 0) { throw "Failed to upload updated assets to $PublicReleasesRepo release $TagName" }
} else {
    $Notes = @"
## iSecure EduMaster CCE Pro $TagName (Official Release)
- **Android APK SHA-256:** ``$ApkSha256``
- **Windows ZIP SHA-256:** ``$ZipSha256``
"@
    gh release create $TagName -R $PublicReleasesRepo $ZipPath $ApkPath $ManifestPath --title "iSecure EduMaster CCE Pro $TagName" --notes $Notes
    if ($LASTEXITCODE -ne 0) { throw "Failed to create $PublicReleasesRepo release $TagName" }
}

Write-Host "`nSUCCESS! Public release $TagName published at:" -ForegroundColor Green
Write-Host "  https://github.com/$PublicReleasesRepo/releases/tag/$TagName" -ForegroundColor Green
