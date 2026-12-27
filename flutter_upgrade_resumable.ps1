param(
[string]$FlutterDir = "C:\flutter",
[string]$TargetVersion = "3.50.4",
[string]$EngineRev = "9cd60c2018612c4602571f959abc20236181c996",
[string]$WorkDir = "D:\flutter_cache_tmp",
[int]$MaxRetries = 15
)

$ErrorActionPreference = "Stop"

New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null
$StateFile = Join-Path $WorkDir "upgrade_state.json"
$LogFile   = Join-Path $WorkDir "upgrade.log"

function Write-Log {
param([string]$Msg, [string]$Color = "Cyan")
$line = "[{0}] {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Msg
Write-Host $line -ForegroundColor $Color
Add-Content -Path $LogFile -Value $line -Encoding UTF8
}

function Load-State {
if (Test-Path $StateFile) {
    return Get-Content $StateFile -Raw -Encoding UTF8 | ConvertFrom-Json
}
return [pscustomobject]@{
    target_version  = $TargetVersion
    engine_rev      = $EngineRev
    git_fetched     = $false
    dart_downloaded = $false
    dart_extracted  = $false
    flutter_doctor  = $false
}
}

function Save-State($state) {
$state | ConvertTo-Json -Depth 4 | Set-Content -Path $StateFile -Encoding UTF8
}

function Download-Resumable {
param([string]$Url, [string]$OutFile)
$attempt = 0
while ($attempt -lt $MaxRetries) {
    $attempt++
    Write-Log "Downloading (attempt $attempt/$MaxRetries): $Url -> $OutFile" "Yellow"
    & curl.exe -L -C - --retry 5 --retry-delay 3 --progress-bar -o $OutFile $Url
    if ($LASTEXITCODE -eq 0 -and (Test-Path $OutFile) -and ((Get-Item $OutFile).Length -gt 0)) {
        Write-Log "Download completed: $OutFile" "Green"
        return
    }
    Write-Log "Interrupted or failed (ExitCode=$LASTEXITCODE). Retrying in 5s..." "Red"
    Start-Sleep -Seconds 5
}
throw "Download failed after $MaxRetries attempts: $Url"
}

$state = Load-State
Write-Log "Starting resumable upgrade to Flutter $TargetVersion (Engine: $EngineRev)" "Magenta"

if (-not $state.git_fetched) {
Write-Log "[1/4] Fetching Git tags and checking out $TargetVersion..." "Cyan"
Push-Location $FlutterDir
try {
    $prevPref = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    git fetch --tags --progress 2>&1 | Tee-Object -FilePath $LogFile -Append
    $exitFetch = $LASTEXITCODE
    git checkout $TargetVersion 2>&1 | Tee-Object -FilePath $LogFile -Append
    $exitCheckout = $LASTEXITCODE
    $ErrorActionPreference = $prevPref

    if ($exitFetch -ne 0) { throw "git fetch failed with exit code $exitFetch" }
    if ($exitCheckout -ne 0) { throw "git checkout failed with exit code $exitCheckout" }

    $state.git_fetched = $true
    Save-State $state
} finally {
    Pop-Location
}
} else {
Write-Log "[1/4] Skipping Git (already done)." "DarkGray"
}

$arch = if ($env:PROCESSOR_ARCHITECTURE -eq "ARM64") { "arm64" } else { "x64" }
$dartZip = Join-Path $WorkDir "dart-sdk-windows-$arch-$EngineRev.zip"
$dartUrl = "https://storage.googleapis.com/flutter_infra_release/flutter/$EngineRev/dart-sdk-windows-$arch.zip"

if (-not $state.dart_downloaded) {
Write-Log "[2/4] Downloading Dart SDK to cache..." "Cyan"
Download-Resumable -Url $dartUrl -OutFile $dartZip
$state.dart_downloaded = $true
Save-State $state
} else {
Write-Log "[2/4] Skipping Dart SDK download (already done)." "DarkGray"
}

$dartCacheDir = Join-Path $FlutterDir "bin\cache\dart-sdk"
if (-not $state.dart_extracted) {
Write-Log "[3/4] Extracting Dart SDK to $dartCacheDir..." "Cyan"
if (Test-Path $dartCacheDir) { Remove-Item -Recurse -Force $dartCacheDir }
Expand-Archive -Path $dartZip -DestinationPath (Join-Path $FlutterDir "bin\cache") -Force
$state.dart_extracted = $true
Save-State $state
} else {
Write-Log "[3/4] Skipping extraction (already done)." "DarkGray"
}

if (-not $state.flutter_doctor) {
Write-Log "[4/4] Verifying Flutter version..." "Cyan"
& (Join-Path $FlutterDir "bin\flutter.bat") --version 2>&1 | Tee-Object -FilePath $LogFile -Append
$state.flutter_doctor = $true
Save-State $state
}

Write-Log "Done. Log: $LogFile" "Green"