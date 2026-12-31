param(
    [string]$ProjectDir      = "D:\YalaFix",
    [string]$FlutterRoot     = "C:\flutter",
    [int]$PubTimeoutSec      = 120,
    [int]$GradleTimeoutSec   = 600,
    [switch]$ForceOnlinePub,
    [switch]$CleanGradleLocks
)

$ErrorActionPreference = "Continue"
$stamp       = Get-Date -Format "yyyyMMdd_HHmmss"
$logDir      = Join-Path $ProjectDir "heal_logs_$stamp"
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$summaryPath = Join-Path $logDir "summary.txt"
$lines       = New-Object System.Collections.Generic.List[string]

function Log([string]$msg) {
    $line = "[{0}] {1}" -f (Get-Date -Format "HH:mm:ss"), $msg
    $lines.Add($line)
    Write-Host $line
}

function Run-Cmd {
    param(
        [Parameter(Mandatory = $true)][string]$Exe,
        [string[]]$CmdArgs = @("--version"),
        [Parameter(Mandatory = $true)][string]$WorkDir,
        [int]$TimeoutSec = 120,
        [Parameter(Mandatory = $true)][string]$Tag
    )
    $cleanArgs = @($CmdArgs | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
    if ($cleanArgs.Count -eq 0) { $cleanArgs = @("--version") }

    $outFile = Join-Path $logDir "$Tag.out.txt"
    $errFile = Join-Path $logDir "$Tag.err.txt"
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $timedOut = $false
    $exitCode = -1

    try {
        $p = Start-Process -FilePath $Exe -ArgumentList $cleanArgs -WorkingDirectory $WorkDir `
            -NoNewWindow -PassThru -RedirectStandardOutput $outFile -RedirectStandardError $errFile
        if (-not $p.WaitForExit($TimeoutSec * 1000)) {
            $timedOut = $true
            & taskkill.exe /PID $p.Id /T /F 2>&1 | Out-Null
        } else {
            $exitCode = $p.ExitCode
        }
    } catch {
        Log "[$Tag] ERR: $($_.Exception.Message)"
    } finally {
        $sw.Stop()
    }

    [PSCustomObject]@{
        Tag        = $Tag
        TimedOut   = $timedOut
        ExitCode   = $exitCode
        ElapsedSec = [math]::Round($sw.Elapsed.TotalSeconds, 2)
        OutFile    = $outFile
        ErrFile    = $errFile
    }
}

Log "=== YalaFix Heal v3 Started ==="

foreach ($n in @("dart", "java")) {
    Get-Process -Name $n -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
}
& taskkill.exe /F /IM flutter.bat /T 2>&1 | Out-Null
Get-ChildItem (Join-Path $FlutterRoot "bin\cache") -Filter "*.lock" -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue

if ($CleanGradleLocks) {
    $gHome = if ($env:GRADLE_USER_HOME) { $env:GRADLE_USER_HOME } else { Join-Path $env:USERPROFILE ".gradle" }
    Get-ChildItem $gHome -Filter "*.lock" -Recurse -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
    Log "Cleaned Gradle locks under $gHome"
}

$env:FLUTTER_NO_VERSION_CHECK = "1"
$env:PUB_ALLOW_PRERELEASE_SDK = "quiet"

$dartExe    = Join-Path $FlutterRoot "bin\cache\dart-sdk\bin\dart.exe"
$flutterBat = Join-Path $FlutterRoot "bin\flutter.bat"
$androidDir = Join-Path $ProjectDir "android"
$gradlew    = Join-Path $androidDir "gradlew.bat"

$results = @()

$rDart = Run-Cmd -Exe $dartExe -CmdArgs @("--version") -WorkDir $ProjectDir -TimeoutSec 20 -Tag "dart_ver"
$results += $rDart
Log "dart_ver: exit=$($rDart.ExitCode) elapsed=$($rDart.ElapsedSec)s"

$pubOk = $false
if (-not $ForceOnlinePub) {
    $rPubOff = Run-Cmd -Exe $flutterBat -CmdArgs @("--no-version-check","--suppress-analytics","pub","get","--offline") -WorkDir $ProjectDir -TimeoutSec $PubTimeoutSec -Tag "pub_offline"
    $results += $rPubOff
    Log "pub_offline: timedOut=$($rPubOff.TimedOut) exit=$($rPubOff.ExitCode) elapsed=$($rPubOff.ElapsedSec)s"
    if (-not $rPubOff.TimedOut -and $rPubOff.ExitCode -eq 0) { $pubOk = $true }
}
if (-not $pubOk) {
    $rPubOn = Run-Cmd -Exe $flutterBat -CmdArgs @("--no-version-check","--suppress-analytics","pub","get") -WorkDir $ProjectDir -TimeoutSec $PubTimeoutSec -Tag "pub_online"
    $results += $rPubOn
    Log "pub_online: timedOut=$($rPubOn.TimedOut) exit=$($rPubOn.ExitCode) elapsed=$($rPubOn.ElapsedSec)s"
}

$gHome = if ($env:GRADLE_USER_HOME) { $env:GRADLE_USER_HOME } else { Join-Path $env:USERPROFILE ".gradle" }
$coro = @(Get-ChildItem (Join-Path $gHome "caches") -Recurse -Filter "*kotlinx-coroutines-core-jvm*1.8.1*" -ErrorAction SilentlyContinue)
Log "kotlinx-coroutines-core-jvm:1.8.1 hits: $($coro.Count)"

$gArgs = if ($coro.Count -gt 0 -and -not $ForceOnlinePub) { @(":app:assembleDebug","--offline") } else { @(":app:assembleDebug") }
$rGrad = Run-Cmd -Exe $gradlew -CmdArgs $gArgs -WorkDir $androidDir -TimeoutSec $GradleTimeoutSec -Tag "gradle_debug"
$results += $rGrad
Log "gradle_debug: timedOut=$($rGrad.TimedOut) exit=$($rGrad.ExitCode) elapsed=$($rGrad.ElapsedSec)s"

if (($rGrad.TimedOut -or $rGrad.ExitCode -ne 0) -and ($gArgs -contains "--offline")) {
    $rGrad2 = Run-Cmd -Exe $gradlew -CmdArgs @(":app:assembleDebug") -WorkDir $androidDir -TimeoutSec $GradleTimeoutSec -Tag "gradle_debug_online"
    $results += $rGrad2
    Log "gradle_debug_online: timedOut=$($rGrad2.TimedOut) exit=$($rGrad2.ExitCode) elapsed=$($rGrad2.ElapsedSec)s"
}

$apks = @(Get-ChildItem $ProjectDir -Recurse -Filter "*.apk" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending)
if ($apks.Count -gt 0) {
    foreach ($a in $apks) { Log "APK: $($a.FullName) ($([math]::Round($a.Length/1KB,1)) KB)" }
} else {
    Log "APK: NONE"
}

foreach ($r in $results) {
    if ($r.TimedOut -or $r.ExitCode -ne 0) {
        foreach ($f in @($r.ErrFile, $r.OutFile)) {
            if ((Test-Path $f) -and ((Get-Item $f).Length -gt 0)) {
                Log "--- TAIL $(Split-Path $f -Leaf) ---"
                (Get-Content $f -Tail 12) | ForEach-Object { Log $_ }
            }
        }
    }
}

$lines -join "`r`n" | Set-Content -Path $summaryPath -Encoding UTF8
Log "Summary: $summaryPath"
