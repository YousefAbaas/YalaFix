param(
    [string]$ProjectDir  = "D:\YalaFix",
    [string]$FlutterRoot = "C:\flutter",
    [int]$ProbeSec       = 45
)

$ErrorActionPreference = "Continue"
$ts     = Get-Date -Format "yyyyMMdd_HHmmss"
$outDir = Join-Path $ProjectDir "core_diag_$ts"
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
$summary = Join-Path $outDir "summary.txt"
$log = New-Object System.Collections.Generic.List[string]

function Add-Line([string]$s) {
    $line = "[{0}] {1}" -f (Get-Date -Format "HH:mm:ss"), $s
    $log.Add($line)
    Write-Host $line
}

function Kill-Stuck {
    foreach ($n in @("dart", "java")) {
        Get-Process -Name $n -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    }
    Get-ChildItem (Join-Path $FlutterRoot "bin\cache") -Filter "*.lock" -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
}

function Invoke-Probe([string]$Name, [string]$Exe, [string[]]$CmdArgs, [string]$WorkDir) {
    Kill-Stuck
    $outFile = Join-Path $outDir "$Name.out.txt"
    $errFile = Join-Path $outDir "$Name.err.txt"
    Add-Line "PROBE $Name -> $Exe $($CmdArgs -join ' ')"

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $p = Start-Process -FilePath $Exe -ArgumentList $CmdArgs -WorkingDirectory $WorkDir `
        -NoNewWindow -PassThru -RedirectStandardOutput $outFile -RedirectStandardError $errFile

    $finished = $p.WaitForExit($ProbeSec * 1000)
    $sw.Stop()

    if (-not $finished) {
        $procs = Get-CimInstance Win32_Process | Where-Object { $_.Name -in @("cmd.exe","dart.exe","java.exe") } |
            Select-Object ProcessId, ParentProcessId, CommandLine
        $procs | Format-Table -AutoSize | Out-String | Add-Content -Path (Join-Path $outDir "$Name.procs.txt")
        & taskkill.exe /PID $p.Id /T /F 2>$null | Out-Null
        Add-Line "RESULT $Name -> HANG/TIMEOUT after $([math]::Round($sw.Elapsed.TotalSeconds,1))s"
        return
    }

    Add-Line "RESULT $Name -> EXIT=$($p.ExitCode) in $([math]::Round($sw.Elapsed.TotalSeconds,1))s"
    if (Test-Path $errFile) {
        $tail = @(Get-Content $errFile -Tail 8 -ErrorAction SilentlyContinue)
        foreach ($t in $tail) { Add-Line "  ERR: $t" }
    }
}

Add-Line "=== Flutter Core Diagnostic ==="
$env:FLUTTER_NO_VERSION_CHECK = "1"
$env:PUB_ALLOW_PRERELEASE_SDK = "quiet"

# 1. SDK & Env snapshot
$sdkGit = Join-Path $FlutterRoot ".git"
if (Test-Path $sdkGit) {
    $head = (& git -C $FlutterRoot rev-parse --short HEAD 2>$null)
    $dirty = @((& git -C $FlutterRoot status --porcelain 2>$null)).Count
    Add-Line "SDK GIT: HEAD=$head dirty_entries=$dirty"
}
Get-ChildItem Env: | Where-Object { $_.Name -match 'FLUTTER|PUB|DART|GRADLE|PROXY' } |
    Sort-Object Name | Format-Table Name, Value -AutoSize | Out-String |
    Set-Content -Path (Join-Path $outDir "env.txt") -Encoding Ascii

$flutterBat = Join-Path $FlutterRoot "bin\flutter.bat"
$dartExe    = Join-Path $FlutterRoot "bin\cache\dart-sdk\bin\dart.exe"
$cmdExe     = "$env:SystemRoot\System32\cmd.exe"

# 2. Core probes
Invoke-Probe "01_dart_version"       $dartExe @("--version") $ProjectDir
Invoke-Probe "02_flutter_version"    $cmdExe  @("/d","/s","/c","`"$flutterBat`" --no-version-check --suppress-analytics --version") $ProjectDir
Invoke-Probe "03_pub_get_offline"    $cmdExe  @("/d","/s","/c","`"$flutterBat`" --no-version-check --suppress-analytics pub get --offline --no-example") $ProjectDir
Invoke-Probe "04_dart_analyze_nopub" $dartExe @("analyze","--no-pub") $ProjectDir
Invoke-Probe "05_flutter_analyze"    $cmdExe  @("/d","/s","/c","`"$flutterBat`" --no-version-check --suppress-analytics analyze --no-pub") $ProjectDir
Invoke-Probe "06_flutter_test_nopub" $cmdExe  @("/d","/s","/c","`"$flutterBat`" --no-version-check --suppress-analytics test --no-pub") $ProjectDir

# 3. Cache artifacts check
$cacheDir = Join-Path $FlutterRoot "bin\cache"
$snapshots = @(Get-ChildItem $cacheDir -Filter "*.snapshot" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
Add-Line "CACHE SNAPSHOTS: $($snapshots -join ', ')"

$log -join "`r`n" | Set-Content -Path $summary -Encoding UTF8
Add-Line "SUMMARY: $summary"
