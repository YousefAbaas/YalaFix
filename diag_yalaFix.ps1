param(
    [int]$FlutterTimeoutSec = 45,
    [int]$PubTimeoutSec     = 90,
    [int]$GradleTimeoutSec  = 120
)

$ErrorActionPreference = "Continue"
$projectRoot = "D:\yalaFix"
$androidDir  = Join-Path $projectRoot "android"
$gradleXml   = Join-Path $projectRoot ".idea\gradle.xml"
$cacheDir    = "C:\flutter\bin\cache"
$flutterBat  = "C:\flutter\bin\flutter.bat"
$dartExe     = Join-Path $cacheDir "dart-sdk\bin\dart.exe"
$stampJson   = Join-Path $cacheDir "engine_stamp.json"
$revFile     = Join-Path $cacheDir "dart-sdk\revision"
$lockFile    = Join-Path $cacheDir "flutter.bat.lock"

$stampRun   = Get-Date -Format "yyyyMMdd_HHmmss"
$reportPath = Join-Path $projectRoot "diag_report_$stampRun.txt"
$results    = New-Object System.Collections.Generic.List[object]

function Kill-ProcessTree([int]$RootPid) {
    if ($RootPid -le 0) { return }
    & taskkill.exe /PID $RootPid /T /F 2>&1 | Out-Null
}

function Invoke-TimedStep {
    param(
        [string]$Name,
        [string]$FilePath,
        [string[]]$ArgumentList,
        [string]$WorkingDirectory,
        [int]$TimeoutSec
    )

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $status = "OK"
    $exitCode = -1
    $tail = ""

    try {
        if (-not (Test-Path $FilePath)) {
            $sw.Stop()
            $entry = [PSCustomObject]@{
                Step = $Name; Status = "MISSING_EXE"; Sec = [math]::Round($sw.Elapsed.TotalSeconds, 2); Exit = $exitCode; Detail = "Not found: $FilePath"
            }
            $results.Add($entry)
            return $entry
        }

        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $FilePath
        $psi.WorkingDirectory = $WorkingDirectory
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true

        $escapedArgs = foreach ($a in $ArgumentList) {
            if ($a -match '\s|"&|;') { '"' + ($a -replace '"', '\"') + '"' } else { $a }
        }
        $psi.Arguments = ($escapedArgs -join " ")

        $p = New-Object System.Diagnostics.Process
        $p.StartInfo = $psi

        $stdOutBuilder = New-Object System.Text.StringBuilder
        $stdErrBuilder = New-Object System.Text.StringBuilder

        $outHandler = { if ($EventArgs.Data) { [void]$stdOutBuilder.AppendLine($EventArgs.Data) } }
        $errHandler = { if ($EventArgs.Data) { [void]$stdErrBuilder.AppendLine($EventArgs.Data) } }

        $p.add_OutputDataReceived($outHandler)
        $p.add_ErrorDataReceived($errHandler)

        [void]$p.Start()
        $p.BeginOutputReadLine()
        $p.BeginErrorReadLine()

        $finished = $p.WaitForExit($TimeoutSec * 1000)
        if (-not $finished) {
            $status = "TIMEOUT"
            Kill-ProcessTree -RootPid $p.Id
            [void]$p.WaitForExit(5000)
        } else {
            [void]$p.WaitForExit()
            $exitCode = $p.ExitCode
            $status = if ($exitCode -eq 0) { "OK" } else { "FAIL" }
        }

        $combined = ($stdOutBuilder.ToString() + "`n" + $stdErrBuilder.ToString()).Trim()
        $tail = ($combined -split "`r?`n" | Where-Object { $_ -ne "" } | Select-Object -Last 12) -join " | "
        if ([string]::IsNullOrWhiteSpace($tail)) { $tail = "(no output)" }
    }
    catch {
        $status = "ERROR"
        $tail = $_.Exception.Message
    }
    finally {
        $sw.Stop()
    }

    $entry = [PSCustomObject]@{
        Step   = $Name
        Status = $status
        Sec    = [math]::Round($sw.Elapsed.TotalSeconds, 2)
        Exit   = $exitCode
        Detail = $tail
    }
    $results.Add($entry)
    Write-Host ("[{0}] {1} ({2}s, exit={3})" -f $entry.Status, $entry.Step, $entry.Sec, $entry.Exit)
    return $entry
}

$swXml = [System.Diagnostics.Stopwatch]::StartNew()
if (Test-Path $gradleXml) {
    $xmlText = Get-Content $gradleXml -Raw
    if ($xmlText -match '\$PROJECT_DIR\$/android/\.gradle') {
        Copy-Item $gradleXml "$gradleXml.bak_$stampRun" -Force
        $xmlText = $xmlText -replace '\$PROJECT_DIR\$/android/\.gradle', '$PROJECT_DIR$/android'
        Set-Content $gradleXml -Value $xmlText -NoNewline
        $results.Add([PSCustomObject]@{ Step="gradle.xml"; Status="FIXED"; Sec=[math]::Round($swXml.Elapsed.TotalSeconds,2); Exit=0; Detail="Replaced /android/.gradle with /android" })
    } else {
        $results.Add([PSCustomObject]@{ Step="gradle.xml"; Status="OK"; Sec=[math]::Round($swXml.Elapsed.TotalSeconds,2); Exit=0; Detail="Path already clean" })
    }
} else {
    $results.Add([PSCustomObject]@{ Step="gradle.xml"; Status="MISSING"; Sec=[math]::Round($swXml.Elapsed.TotalSeconds,2); Exit=-1; Detail="gradle.xml not found" })
}

$swCache = [System.Diagnostics.Stopwatch]::StartNew()
$cacheNotes = New-Object System.Collections.Generic.List[string]
foreach ($tmpName in @("dart-sdk.tmp", "dart-sdk-windows-x64.zip", "_dart_extract")) {
    $tp = Join-Path $cacheDir $tmpName
    if (Test-Path $tp) {
        Remove-Item $tp -Recurse -Force -ErrorAction SilentlyContinue
        if (Test-Path $tp) { $cacheNotes.Add("LOCKED:$tmpName") } else { $cacheNotes.Add("REMOVED:$tmpName") }
    }
}
if (Test-Path $lockFile) {
    Remove-Item $lockFile -Force -ErrorAction SilentlyContinue
    if (Test-Path $lockFile) { $cacheNotes.Add("LOCKED:flutter.bat.lock") } else { $cacheNotes.Add("REMOVED:flutter.bat.lock") }
} else {
    $cacheNotes.Add("NO_LOCK")
}
$results.Add([PSCustomObject]@{ Step="cache_cleanup"; Status="INFO"; Sec=[math]::Round($swCache.Elapsed.TotalSeconds,2); Exit=0; Detail=($cacheNotes -join ", ") })

$swRev = [System.Diagnostics.Stopwatch]::StartNew()
$stampRev = ""
if (Test-Path $stampJson) {
    try { $stampRev = (Get-Content $stampJson -Raw | ConvertFrom-Json).git_revision } catch {}
}
$dartRev = if (Test-Path $revFile) { (Get-Content $revFile -Raw).Trim() } else { "" }
if ($stampRev -and ($dartRev -ne $stampRev)) {
    try {
        Set-Content $revFile -Value $stampRev -NoNewline
        $dartRev = $stampRev
        $revStatus = "ALIGNED"
    } catch {
        $revStatus = "LOCKED_MISMATCH"
    }
} else {
    $revStatus = if ($stampRev) { "MATCH" } else { "NO_STAMP" }
}
$results.Add([PSCustomObject]@{ Step="revision_check"; Status=$revStatus; Sec=[math]::Round($swRev.Elapsed.TotalSeconds,2); Exit=0; Detail="stamp=$stampRev | dart=$dartRev" })

$procs = Get-CimInstance Win32_Process -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -in @("cmd.exe","java.exe","dart.exe") -and ($_.CommandLine -match 'flutter|gradle|dart|yalaFix' -or $_.Name -eq 'cmd.exe') } |
    Select-Object ProcessId, Name, @{N='Cmd';E={ if ($_.CommandLine) { ($_.CommandLine -replace '\s+',' ').Substring(0, [Math]::Min(90, $_.CommandLine.Length)) } else { "" } }}

$env:FLUTTER_NO_VERSION_CHECK = "1"
Invoke-TimedStep -Name "dart_version" -FilePath $dartExe -ArgumentList @("--version") -WorkingDirectory $projectRoot -TimeoutSec 20 | Out-Null
Invoke-TimedStep -Name "flutter_version" -FilePath "cmd.exe" -ArgumentList @("/c", "set NO_VERSION_CHECK=1 && `"$flutterBat`" --suppress-analytics --version") -WorkingDirectory $projectRoot -TimeoutSec $FlutterTimeoutSec | Out-Null
Invoke-TimedStep -Name "dart_pub_get" -FilePath $dartExe -ArgumentList @("pub", "get") -WorkingDirectory $projectRoot -TimeoutSec $PubTimeoutSec | Out-Null

$gradlew = Join-Path $androidDir "gradlew.bat"
Invoke-TimedStep -Name "gradle_stop" -FilePath $gradlew -ArgumentList @("--stop") -WorkingDirectory $androidDir -TimeoutSec 30 | Out-Null
Invoke-TimedStep -Name "gradle_dry_run" -FilePath $gradlew -ArgumentList @("tasks", "--dry-run", "--offline") -WorkingDirectory $androidDir -TimeoutSec $GradleTimeoutSec | Out-Null

$lockPath = Join-Path $projectRoot "pubspec.lock"
$geoInfo = "not found"
if (Test-Path $lockPath) {
    $lockText = Get-Content $lockPath -Raw
    if ($lockText -match '(?ms)geolocator:.*?version:\s*"([^"]+)"') { $geoInfo = "geolocator=" + $Matches[1] }
    if ($lockText -match '(?ms)geolocator_android:.*?version:\s*"([^"]+)"') { $geoInfo += " | geolocator_android=" + $Matches[1] }
}

$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("=== yalaFix Auto-Timed Diagnostic Report ($stampRun) ===")
$lines.Add("Timeouts: flutter=${FlutterTimeoutSec}s, pub=${PubTimeoutSec}s, gradle=${GradleTimeoutSec}s")
$lines.Add("Pubspec lock: $geoInfo")
$lines.Add("")
foreach ($r in $results) {
    $lines.Add(("{0,-15} | {1,-14} | {2,6}s | exit={3,3} | {4}" -f $r.Step, $r.Status, $r.Sec, $r.Exit, $r.Detail))
}
$lines.Add("")
$lines.Add("--- Active Processes (cmd/java/dart) ---")
foreach ($pr in ($procs | Select-Object -First 20)) {
    $lines.Add(("{0} {1}: {2}" -f $pr.ProcessId, $pr.Name, $pr.Cmd))
}

$reportText = $lines -join "`r`n"
Set-Content -Path $reportPath -Value $reportText -Encoding UTF8

Write-Host "`n--- COPY BELOW ---" -ForegroundColor Cyan
Write-Output $reportText
Write-Host "--- END COPY (Saved: $reportPath) ---" -ForegroundColor Cyan
