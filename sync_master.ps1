param(
    [string]$RepoPath = "D:\YalaFix",
    [string]$Remote   = "origin"
)

$ErrorActionPreference = "Continue"
$sw = [System.Diagnostics.Stopwatch]::StartNew()
$report = New-Object System.Collections.Generic.List[string]

function Add-Line([string]$msg) { $report.Add($msg); Write-Host $msg }

if (-not (Test-Path (Join-Path $RepoPath ".git"))) {
    Add-Line "[FAIL] Not a git repository: $RepoPath"
    exit 1
}

Push-Location $RepoPath
try {
    $branch = (& git rev-parse --abbrev-ref HEAD 2>&1).Trim()
    Add-Line "Repo: $RepoPath | Branch: $branch"

    # 1. Fetch latest from GitHub
    $fetchOut = & git fetch $Remote --prune 2>&1
    $fetchExit = $LASTEXITCODE
    Add-Line ("[{0}] git fetch {1} (exit={2})" -f ($(if ($fetchExit -eq 0){"OK"}else{"FAIL"}), $Remote, $fetchExit))

    # 2. Detect master or main on remote
    $refs = (& git branch -r 2>&1) -join "`n"
    $targetRef = if ($refs -match "$Remote/master\b") { "$Remote/master" }
                 elseif ($refs -match "$Remote/main\b") { "$Remote/main" }
                 else { "" }

    if (-not $targetRef) {
        Add-Line "[FAIL] Neither $Remote/master nor $Remote/main found."
        exit 1
    }
    Add-Line "Target upstream: $targetRef"

    # 3. Stash local changes if dirty
    $dirty = (& git status --porcelain 2>&1)
    $stashed = $false
    if ($dirty) {
        $stashMsg = "auto_sync_" + (Get-Date -Format "yyyyMMdd_HHmmss")
        & git stash push -u -m $stashMsg 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            $stashed = $true
            Add-Line "[OK] Local changes stashed as: $stashMsg"
        }
    }

    # 4. Clean merge (ff-only first, fallback to no-ff merge)
    $beforeHead = (& git rev-parse --short HEAD 2>&1).Trim()
    $mergeOut = & git merge --ff-only $targetRef 2>&1
    $mergeMode = "ff-only"
    if ($LASTEXITCODE -ne 0) {
        $mergeMode = "merge"
        $mergeOut = & git merge --no-edit $targetRef 2>&1
    }
    $mergeExit = $LASTEXITCODE
    $afterHead = (& git rev-parse --short HEAD 2>&1).Trim()

    if ($mergeExit -eq 0) {
        Add-Line ("[OK] Synced via {0} ({1} -> {2})" -f $mergeMode, $beforeHead, $afterHead)
        if ($beforeHead -ne $afterHead) {
            Add-Line "--- Incoming Commits ---"
            (& git log --oneline "$beforeHead..$afterHead" 2>&1) | Select-Object -First 25 | ForEach-Object { Add-Line $_ }
            Add-Line "--- Changed Files (stat) ---"
            (& git diff --stat "$beforeHead..$afterHead" 2>&1) | ForEach-Object { Add-Line $_ }
        } else {
            Add-Line "Already up to date."
        }
    } else {
        Add-Line "[CONFLICT/FAIL] Merge did not complete cleanly:"
        ($mergeOut | Select-Object -Last 20) | ForEach-Object { Add-Line $_ }
        $conflicts = (& git diff --name-only --diff-filter=U 2>&1)
        if ($conflicts) {
            Add-Line "--- Conflicted Files ---"
            $conflicts | ForEach-Object { Add-Line $_ }
        }
    }

    # 5. Re-apply stash if we created one
    if ($stashed -and $mergeExit -eq 0) {
        $popOut = & git stash pop 2>&1
        if ($LASTEXITCODE -eq 0) {
            Add-Line "[OK] Stashed local changes re-applied cleanly."
        } else {
            Add-Line "[WARN] Stash pop had conflicts; inspect with 'git stash list':"
            ($popOut | Select-Object -Last 15) | ForEach-Object { Add-Line $_ }
        }
    }
}
finally {
    $sw.Stop()
    Add-Line ("Elapsed: {0}s" -f [math]::Round($sw.Elapsed.TotalSeconds, 2))
    $reportPath = Join-Path $RepoPath ("git_sync_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".txt")
    $report -join "`r`n" | Set-Content -Path $reportPath -Encoding UTF8
    Add-Line "Saved: $reportPath"
    Pop-Location
}
