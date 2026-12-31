param([string]$ProjectDir="D:\YalaFix",[string]$FlutterRoot="C:\flutter")
$ErrorActionPreference="Continue"
$ts=Get-Date -Format "yyyyMMdd_HHmmss"
$logDir=Join-Path $ProjectDir "run_logs_$ts"
New-Item -ItemType Directory -Path $logDir -Force | Out-Null

function Exec-Step($Name,$Exe,$ArgsList,$WorkDir){
  $out=Join-Path $logDir "$Name.out.txt"
  $err=Join-Path $logDir "$Name.err.txt"
  Write-Host ">>> $Name"
  $p=Start-Process -FilePath $Exe -ArgumentList $ArgsList -WorkingDirectory $WorkDir -NoNewWindow -PassThru -RedirectStandardOutput $out -RedirectStandardError $err
  $done=$p.WaitForExit(300000)
  if(-not $done){
    & taskkill.exe /PID $p.Id /T /F 2>$null | Out-Null
    Write-Host "TIMEOUT: $Name"
    return $false
  }
  $code=$p.ExitCode
  Write-Host "EXIT($code): $Name"
  if($code -ne 0 -and (Test-Path $err)){ Get-Content $err -Tail 10 | ForEach-Object { Write-Host "  $_" } }
  return ($code -eq 0)
}

& taskkill.exe /F /IM dart.exe /T 2>$null | Out-Null
& taskkill.exe /F /IM java.exe /T 2>$null | Out-Null
Get-ChildItem (Join-Path $FlutterRoot "bin\cache") -Filter "*.lock" -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue

$env:FLUTTER_NO_VERSION_CHECK="1"
$env:PUB_ALLOW_PRERELEASE_SDK="quiet"

$flutter=Join-Path $FlutterRoot "bin\flutter.bat"
$android=Join-Path $ProjectDir "android"
$gradlew=Join-Path $android "gradlew.bat"

$okPub=Exec-Step "01_pub_offline" "cmd.exe" @("/c","`"$flutter`" --no-version-check --suppress-analytics pub get --offline") $ProjectDir
if(-not $okPub){ $null=Exec-Step "02_pub_online" "cmd.exe" @("/c","`"$flutter`" --no-version-check --suppress-analytics pub get") $ProjectDir }

$null=Exec-Step "03_analyze" "cmd.exe" @("/c","`"$flutter`" --no-version-check --suppress-analytics analyze") $ProjectDir
$null=Exec-Step "04_test" "cmd.exe" @("/c","`"$flutter`" --no-version-check --suppress-analytics test") $ProjectDir

$gHome=if($env:GRADLE_USER_HOME){$env:GRADLE_USER_HOME}else{Join-Path $env:USERPROFILE ".gradle"}
$hasCoro=(Get-ChildItem (Join-Path $gHome "caches") -Recurse -Filter "*kotlinx-coroutines-core-jvm*1.8.1*" -ErrorAction SilentlyContinue).Count -gt 0
$gArgs=if($hasCoro){@("/c","`"$gradlew`" :app:assembleDebug --offline")}else{@("/c","`"$gradlew`" :app:assembleDebug")}
$okGrad=Exec-Step "05_gradle_debug" "cmd.exe" $gArgs $android
if(-not $okGrad -and ($gArgs -contains "--offline")){ $null=Exec-Step "06_gradle_online" "cmd.exe" @("/c","`"$gradlew`" :app:assembleDebug") $android }

$apks=Get-ChildItem $ProjectDir -Recurse -Filter "*.apk" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending
if($apks){ $apks | ForEach-Object { Write-Host "APK: $($_.FullName)" } } else { Write-Host "APK: NONE" }
Write-Host "LOGS: $logDir"
