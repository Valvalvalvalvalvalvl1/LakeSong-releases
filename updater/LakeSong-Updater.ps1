<#
LakeSong Updater
Place LakeSong-Updater.vbs, LakeSong-Updater.bat, and
LakeSong-Updater.ps1 in the same folder as LakeSong.exe.
Preferred launcher: double-click LakeSong-Updater.vbs. A small
"LakeSong Updater" window appears (Checking for Updates /
Downloading Updates / Updating LakeSong /
Launching LakeSong) with a progress bar. No cmd or PowerShell
console window is shown. LakeSong-Updater.bat is retained for
compatibility; a brief cmd flash is inherent to .bat files.

The updater checks the public GitHub Releases repository, downloads
a newer LakeSong.exe only when the published SHA-256 differs,
verifies the download, backs up the previous LakeSong.exe with a
dated name, replaces LakeSong.exe only after verification, then
launches LakeSong. On any failure or cancellation the current
LakeSong.exe is left untouched and an error window with a Close
button is shown. There is no "Press any key" pause.

Updater self-update: on each run (except -CheckOnly) the latest
LakeSong-Updater.zip is downloaded and its .bat/.ps1/.vbs are
staged as .new files beside the exe after content checks. A hidden
helper swaps the staged files in after this updater process exits,
because a running script cannot safely replace itself. If
self-update staging fails, the current updater files are left
untouched and the game update still proceeds. One-time manual
step: updater versions before v2026.12.14.3 cannot self-update, so
extract LakeSong-Updater.bat, LakeSong-Updater.ps1, and
LakeSong-Updater.vbs from the latest LakeSong-Windows.zip (or
LakeSong-Updater.zip) over the old updater files once; from then
on the updater keeps itself current automatically.

Options: -CheckOnly (console report only), -NoLaunch (update
without launching), -Console (text output instead of the window),
-ChooseBackupRetention (ask the backup-retention question again
before updating). On the first update run with no saved choice,
the player chooses Keep latest 1 backup each, Keep latest 3
backups each, or Keep backups until manual deletion before any
download or replacement. Escape/X/Defer saves no choice, deletes
nothing, and asks again next update. Retention applies after a
successful verified update, or after a successful already-current
check when installed Godot source is current/repaired, only to
exact LakeSong-backup-<stamp>[-run].exe and
LakeSong-Godot-backup-<stamp>[-run] names beside LakeSong.exe.
It never applies after cancellation, failure, deferral, or a
manual-retention choice.
Updater .old rollback files are bounded to the latest one each
after a successful update or already-current check. Each game backup is about 110 MB.
Updater/launch/error logs rotate at 256 KiB with one .1 copy.
Single-instance protection is scoped to the install folder with a
named mutex. A second launch announces that the updater is already
running, signals the running window to come forward, and exits
without prompts, downloads, replacement, or deletion. Temporary,
staging, backup, settings, manifest, and log writes are unique or
collision-safe so concurrent/legacy processes cannot create the
same file.
GUI launchers use PowerShell -STA and normal process show-state;
on Windows build 22000+ they use conhost --headless when present
so no PowerShell console flashes, with the previous hidden-window
launch as fallback on older Windows.
the form then forces itself normal, centered, visible, taskbar,
and foreground. Startup and failures append lakesong-updater.log
and are shown; there is no silent GUI exit path. ResizeRedraw/double-buffering are set inside native Form/Panel
subclasses through Control.SetStyle because those Control
properties are protected and cannot be assigned from PowerShell.
Installed Godot
source that already matches the manifest hash list is checked
locally and is not downloaded, backed up, or reinstalled.

Downloads use a 30-second no-byte stall timeout, up to 3 attempts
(HttpClient, then an HttpWebRequest fallback), periodic file
flushes, byte-level progress below 1 percent, and responsive
cancellation. A stalled attempt is aborted and retried with a
clear status instead of sitting at 0 bytes indefinitely.

Blind accessibility (guidance: Princeton OIT, Write Accessible
Code, https://oit.princeton.edu/services/digital-accessibility/write-accessible-code):
native WinForms controls only (Form, Label, ProgressBar, Button),
so assistive technology gets name, role, and value. Status
transitions are announced once; download progress is announced
only at 0/25/50/75/100 percent milestones, never on every chunk,
and progress updates never steal keyboard focus. Keyboard:
Tab/Shift+Tab, Enter/Space on the focused button, Escape cancels
during check/download and closes the error/cancel window,
Alt+C cancels, Alt+L closes. The window is resizable and
DPI-autoscales for Windows text scaling. NVDA/JAWS/Narrator
behavior on Windows still requires partner testing; no WCAG
certification is claimed.
#>
param(
    [switch]$CheckOnly,
    [switch]$NoLaunch,
    [switch]$Console,
    [switch]$ChooseBackupRetention
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$Repo = 'Valvalvalvalvalvalvl1/LakeSong-releases'
$ManifestUrl = "https://github.com/$Repo/releases/latest/download/lakesong-version.json"
$ExeUrl = "https://github.com/$Repo/releases/latest/download/LakeSong.exe"
$UpdaterZipUrl = "https://github.com/$Repo/releases/latest/download/LakeSong-Updater.zip"
$Folder = Split-Path -Parent $MyInvocation.MyCommand.Path
$ExePath = Join-Path $Folder 'LakeSong.exe'
$VersionPath = Join-Path $Folder 'lakesong-version.json'
$script:RunId = [Guid]::NewGuid().ToString('N').Substring(0, 12)
$TempExe = Join-Path $Folder "LakeSong-download-$script:RunId.tmp.exe"
$TempManifest = Join-Path $Folder "lakesong-version-download-$script:RunId.tmp.json"
$BatPath = Join-Path $Folder 'LakeSong-Updater.bat'
$Ps1Path = Join-Path $Folder 'LakeSong-Updater.ps1'
$VbsPath = Join-Path $Folder 'LakeSong-Updater.vbs'
$BatNewPath = Join-Path $Folder 'LakeSong-Updater.bat.new'
$Ps1NewPath = Join-Path $Folder 'LakeSong-Updater.ps1.new'
$VbsNewPath = Join-Path $Folder 'LakeSong-Updater.vbs.new'
$TempUpdaterZip = Join-Path $Folder "LakeSong-Updater-download-$script:RunId.tmp.zip"
$UpdaterStagingDir = Join-Path $Folder "LakeSong-Updater-staging-$script:RunId.tmp"
$OutLog = Join-Path $Folder 'lakesong-launch.log'
$ErrLog = Join-Path $Folder 'lakesong-launch-error.log'
$UpdaterLog = Join-Path $Folder 'lakesong-updater.log'
$PreviousVersionPath = Join-Path $Folder 'lakesong-previous-version.txt'
$SourceUrl = "https://github.com/$Repo/releases/latest/download/LakeSong-source.zip"
$ShaSumsUrl = "https://github.com/$Repo/releases/latest/download/SHA256SUMS.txt"
$GodotFolder = Join-Path $Folder 'LakeSong-Godot'
$UpdaterSettingsPath = Join-Path $Folder 'lakesong-updater-settings.json'
$TempSourceZip = Join-Path $Folder "LakeSong-source-download-$script:RunId.tmp.zip"
$TempShaSums = Join-Path $Folder "SHA256SUMS-download-$script:RunId.tmp.txt"
$SourceStagingDir = Join-Path $Folder "LakeSong-Godot-staging-$script:RunId.tmp"
$script:GodotDownloadChosen = $false
$script:GodotPromptAnswered = $false
$script:BackupRetention = ''
$script:BackupRetentionAnswered = $false
$script:BackupCreated = $false
$script:GameUpdateOutcome = 'not-started'
$script:GodotSourceOutcome = 'not-started'
$script:ExeReplacementState = 'not-started'
$script:ExeRollbackPath = ''
$script:CurrentStage = 'startup'
$script:LogMaxBytes = 262144
$script:UpdaterMutex = $null
$script:UpdaterMutexHeld = $false
$script:UpdaterWakeEvent = $null
$script:UpdaterScopeId = ''
$script:ActiveForm = $null
$script:WakeTimer = $null
$script:LastWakeCheckUtc = [DateTime]::MinValue

$script:GuiMode = (-not $Console) -and (-not $CheckOnly)
$script:Busy = $false
$script:Cancellable = $true
$script:CancelRequested = $false
$script:ExitCode = 0
$script:Marquee = $false
$script:LastAnnouncedStatus = ''
$script:LastAnnouncedMilestone = -1
$script:LastShownPercent = -1
$script:FullStatusText = 'Checking for Updates'

function Hide-OwnConsoleWindow {
    # Fallback launchers cannot always prevent powershell.exe from
    # creating a console before -WindowStyle Hidden applies. Hide
    # it immediately, but only when this process is the sole owner
    # of that console; never hide a user's terminal window.
    if (-not $script:GuiMode) { return }
    try {
        if (-not ('LakeSongConsoleWindow' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class LakeSongConsoleWindow {
    [DllImport("kernel32.dll")] public static extern IntPtr GetConsoleWindow();
    [DllImport("kernel32.dll")] public static extern uint GetConsoleProcessList(uint[] processList, uint processCount);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
}
'@
        }
        $Owners = New-Object 'uint32[]' 4
        $OwnerCount = [LakeSongConsoleWindow]::GetConsoleProcessList($Owners, 4)
        $Handle = [LakeSongConsoleWindow]::GetConsoleWindow()
        if ($OwnerCount -eq 1 -and $Handle -ne [IntPtr]::Zero) {
            [void][LakeSongConsoleWindow]::ShowWindow($Handle, 0)
        }
    } catch { }
}
Hide-OwnConsoleWindow

function Rotate-LogIfNeeded($Path) {
    # Bounded diagnostics: at 256 KiB, keep one previous .1 copy.
    # Exact log path beside the exe only; never follow a reparse point.
    try {
        if (-not (Test-Path -LiteralPath $Path)) { return }
        $Item = Get-Item -LiteralPath $Path -Force
        if ($Item.PSIsContainer -or ($Item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { return }
        if ($Item.Length -lt $script:LogMaxBytes) { return }
        $Rotated = "$Path.1"
        if (Test-Path -LiteralPath $Rotated) {
            $Old = Get-Item -LiteralPath $Rotated -Force
            if ($Old.PSIsContainer -or ($Old.Attributes -band [IO.FileAttributes]::ReparsePoint)) { return }
            Remove-Item -LiteralPath $Rotated -Force
        }
        Move-Item -LiteralPath $Path -Destination $Rotated -Force
    } catch { }
}
function Write-BoundedLogLine($Path, $Message) {
    # Exactly one append per event. Retry only failures that occur
    # before any bytes are written; retrying after a successful
    # write duplicated every line in the failed candidate.
    $Bytes = [System.Text.Encoding]::UTF8.GetBytes([string]$Message + "`r`n")
    for ($Attempt = 0; $Attempt -lt 20; $Attempt++) {
        $Stream = $null
        $Wrote = $false
        try {
            Rotate-LogIfNeeded $Path
            $Stream = New-Object System.IO.FileStream($Path, [System.IO.FileMode]::Append, [System.IO.FileAccess]::Write, [System.IO.FileShare]::ReadWrite)
            $Stream.Write($Bytes, 0, $Bytes.Length)
            $Wrote = $true
            $Stream.Flush()
            return
        } catch {
            if ($Wrote) { return }
            Start-Sleep -Milliseconds 50
        } finally {
            if ($Stream) { $Stream.Dispose() }
        }
    }
}
function Write-TextAtomically($Path, $Text, $EncodingName) {
    # Unique same-folder temp + replace/move. Readers never see a
    # half-written settings/manifest/previous-version file, and a
    # concurrent writer cannot collide on the temp name.
    $Encoding = if ($EncodingName -eq 'ASCII') { [System.Text.Encoding]::ASCII } else { New-Object System.Text.UTF8Encoding($false) }
    $TempPath = "$Path.tmp-$script:RunId-" + [Guid]::NewGuid().ToString('N').Substring(0, 8)
    try {
        [System.IO.File]::WriteAllText($TempPath, [string]$Text, $Encoding)
        if (Test-Path -LiteralPath $Path) {
            try {
                [System.IO.File]::Replace($TempPath, $Path, $null, $true)
            } catch {
                # Never Move-Item -Force onto an existing file.
                $SwapBackup = "$Path.swap-$script:RunId-" + [Guid]::NewGuid().ToString('N').Substring(0, 8)
                [IO.File]::Replace($TempPath, $Path, $SwapBackup, $true)
                if (Test-Path -LiteralPath $SwapBackup) { Remove-Item -LiteralPath $SwapBackup -Force -ErrorAction SilentlyContinue }
            }
        } else {
            [IO.File]::Move($TempPath, $Path)
        }
    } finally {
        if (Test-Path -LiteralPath $TempPath) { Remove-Item -LiteralPath $TempPath -Force -ErrorAction SilentlyContinue }
    }
}
function New-UniqueStagingDirectory($BaseName) {
    for ($Attempt = 0; $Attempt -lt 50; $Attempt++) {
        $Candidate = Join-Path $Folder ($BaseName + '-' + [Guid]::NewGuid().ToString('N').Substring(0, 12) + '.tmp')
        if (-not (Test-Path -LiteralPath $Candidate)) {
            try {
                [void][System.IO.Directory]::CreateDirectory($Candidate)
                if (Test-Path -LiteralPath $Candidate) { return $Candidate }
            } catch { }
        }
    }
    throw "Could not create a unique staging folder for $BaseName. Nothing was replaced."
}
function Get-UniqueBackupPath($Prefix, $Suffix) {
    # Timestamp keeps retention sorting; run suffix prevents the
    # same-second/existing-file collision. Never returns an
    # existing path and callers copy/move without -Force.
    for ($Attempt = 0; $Attempt -lt 100; $Attempt++) {
        $Stamp = Get-Date -Format 'yyyy-MM-dd-HHmmss'
        $Candidate = Join-Path $Folder ("$Prefix$Stamp-$script:RunId$Suffix")
        if (-not (Test-Path -LiteralPath $Candidate)) { return $Candidate }
        Start-Sleep -Milliseconds 20
    }
    throw "Could not choose an unused backup name for $Prefix. Nothing was replaced."
}
function Write-UpdaterLog($Message) {
    $Stamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    Write-BoundedLogLine $UpdaterLog "$Stamp $Message"
}

function Get-ExceptionDetail($ErrorRecord) {
    if (-not $ErrorRecord) { return '' }
    $Ex = $ErrorRecord.Exception
    if (-not $Ex) { return [string]$ErrorRecord }
    $Inner = ''
    if ($Ex.InnerException) { $Inner = " Inner=$($Ex.InnerException.GetType().FullName): $($Ex.InnerException.Message)" }
    return "Exception=$($Ex.GetType().FullName) Message=$($Ex.Message)$Inner"
}
function Write-StageLog($Stage, $Status, $Path, $ErrorRecord) {
    $script:CurrentStage = $Stage
    $Detail = ''
    if ($ErrorRecord) { $Detail = ' ' + (Get-ExceptionDetail $ErrorRecord) }
    Write-UpdaterLog "Stage=$Stage Status=$Status Path=$Path$Detail"
}
function Clear-ReadOnlyAttribute($Path, $Stage) {
    # Only ever called for LakeSong.exe itself. A read-only exe
    # (copied from backup/media) makes replacement fail with a
    # misleading already-exists error in Windows PowerShell.
    try {
        if (-not (Test-Path -LiteralPath $Path)) { return }
        $Item = Get-Item -LiteralPath $Path -Force
        Write-StageLog $Stage "attributes-before=$($Item.Attributes)" $Path $null
        if ($Item.Attributes -band [IO.FileAttributes]::ReadOnly) {
            [IO.File]::SetAttributes($Path, ($Item.Attributes -band (-bnot [IO.FileAttributes]::ReadOnly)))
            Write-StageLog $Stage 'read-only-cleared' $Path $null
        }
    } catch { Write-StageLog $Stage 'read-only-clear-failed' $Path $_ }
}
function Get-RunningGameProcesses {
    $Found = @()
    try {
        foreach ($Proc in @(Get-Process -Name 'LakeSong' -ErrorAction SilentlyContinue)) {
            try {
                $ProcPath = $Proc.Path
                if ($ProcPath -and ([IO.Path]::GetFullPath($ProcPath) -ieq [IO.Path]::GetFullPath($ExePath))) { $Found += $Proc }
            } catch { }
        }
    } catch { }
    return $Found
}
function Wait-ForGameExit($Stage) {
    # Never kill anything. If LakeSong from this exact folder is
    # still running (for example Check for Updates exit lagging, or
    # a second copy), wait up to 120 seconds for a clean close.
    $Running = @(Get-RunningGameProcesses)
    if ($Running.Count -eq 0) { Write-StageLog $Stage 'no-running-game-process' $ExePath $null; return }
    $Ids = ($Running | ForEach-Object { $_.Id }) -join ','
    Write-StageLog $Stage "waiting-for-game-exit pids=$Ids" $ExePath $null
    if ($script:GuiMode -and (Get-Command Set-Status -ErrorAction SilentlyContinue)) {
        Set-Status 'Updating to the most recent version' 'LakeSong is still running from this folder. Close LakeSong so the update can replace LakeSong.exe safely. Waiting up to 2 minutes; nothing will be forced closed.' $true
    } else {
        Write-Host 'LakeSong is still running from this folder. Close LakeSong so the update can continue. Waiting up to 2 minutes.'
    }
    $Deadline = [DateTime]::UtcNow.AddSeconds(120)
    while ([DateTime]::UtcNow -lt $Deadline) {
        Start-Sleep -Milliseconds 500
        if ($script:GuiMode) { try { [System.Windows.Forms.Application]::DoEvents() } catch { } }
        if (@(Get-RunningGameProcesses).Count -eq 0) {
            Write-StageLog $Stage 'game-process-exited' $ExePath $null
            return
        }
    }
    throw 'LakeSong is still running from this folder after waiting 2 minutes. Close LakeSong and run the updater again. Nothing was replaced.'
}
function Restore-RollbackExe($RollbackPath) {
    if (-not $RollbackPath -or -not (Test-Path -LiteralPath $RollbackPath)) {
        $script:ExeReplacementState = 'rollback-unavailable'
        Write-StageLog 'exe-rollback' 'rollback-file-missing' $RollbackPath $null
        return $false
    }
    try {
        Clear-ReadOnlyAttribute $ExePath 'exe-rollback'
        if (Test-Path -LiteralPath $ExePath) {
            $FailedPath = Join-Path $Folder ("LakeSong-failed-$script:RunId-" + [Guid]::NewGuid().ToString('N').Substring(0,8) + '.tmp.exe')
            [IO.File]::Replace($RollbackPath, $ExePath, $FailedPath, $true)
            if (Test-Path -LiteralPath $FailedPath) { Remove-Item -LiteralPath $FailedPath -Force -ErrorAction SilentlyContinue }
        } else {
            [IO.File]::Move($RollbackPath, $ExePath)
        }
        $script:ExeReplacementState = 'rolled-back'
        $script:ExeRollbackPath = ''
        Write-StageLog 'exe-rollback' 'previous-exe-restored' $ExePath $null
        return $true
    } catch {
        $script:ExeReplacementState = 'rollback-failed'
        Write-StageLog 'exe-rollback' 'failed' $ExePath $_
        return $false
    }
}
function Replace-GameExeTransaction($ExpectedHash) {
    # Robust replacement: never Move-Item -Force onto an existing
    # LakeSong.exe (Windows PowerShell reports that as "Cannot
    # create a file when that file already exists"). Use
    # File.Replace with a unique rollback file, verify the hash,
    # and keep the rollback until the manifest write also succeeds.
    Write-StageLog 'exe-replacement' 'before' $ExePath $null
    Wait-ForGameExit 'exe-replacement'
    Clear-ReadOnlyAttribute $ExePath 'exe-replacement'
    $RollbackPath = Join-Path $Folder ("LakeSong-rollback-$script:RunId-" + [Guid]::NewGuid().ToString('N').Substring(0,8) + '.tmp.exe')
    try {
        if (Test-Path -LiteralPath $ExePath) {
            try {
                [IO.File]::Replace($TempExe, $ExePath, $RollbackPath, $true)
                Write-StageLog 'exe-replacement' 'file-replace-succeeded' $ExePath $null
            } catch {
                Write-StageLog 'exe-replacement' 'file-replace-failed-trying-move-swap' $ExePath $_
                if (-not (Test-Path -LiteralPath $TempExe)) { throw }
                # Fallback swap: current -> rollback, temp -> current.
                if (Test-Path -LiteralPath $RollbackPath) { Remove-Item -LiteralPath $RollbackPath -Force }
                [IO.File]::Move($ExePath, $RollbackPath)
                try {
                    [IO.File]::Move($TempExe, $ExePath)
                } catch {
                    Write-StageLog 'exe-replacement' 'move-swap-failed-restoring' $ExePath $_
                    [void](Restore-RollbackExe $RollbackPath)
                    throw
                }
                Write-StageLog 'exe-replacement' 'move-swap-succeeded' $ExePath $null
            }
        } else {
            [IO.File]::Move($TempExe, $ExePath)
            $RollbackPath = ''
            Write-StageLog 'exe-replacement' 'installed-where-none-existed' $ExePath $null
        }
        $script:ExeReplacementState = 'replaced-pending-manifest'
        $script:ExeRollbackPath = $RollbackPath
        $ActualHash = (Get-FileHash -LiteralPath $ExePath -Algorithm SHA256).Hash.ToLower()
        Write-StageLog 'exe-replacement' "hash-verify actual=$ActualHash expected=$ExpectedHash" $ExePath $null
        if ($ActualHash -ne ([string]$ExpectedHash).ToLower()) {
            [void](Restore-RollbackExe $RollbackPath)
            throw 'Replaced LakeSong.exe did not match the published SHA-256. Previous LakeSong.exe was restored.'
        }
        Write-StageLog 'exe-replacement' 'after-verified' $ExePath $null
        return $RollbackPath
    } catch {
        Write-StageLog 'exe-replacement' 'failed' $ExePath $_
        if ($script:ExeReplacementState -eq 'replaced-pending-manifest' -and $RollbackPath) {
            [void](Restore-RollbackExe $RollbackPath)
        } elseif ($script:ExeReplacementState -eq 'not-started') {
            $script:ExeReplacementState = 'not-replaced'
        }
        throw
    }
}
function Complete-ExeTransaction($RollbackPath) {
    if ($RollbackPath -and (Test-Path -LiteralPath $RollbackPath)) {
        Remove-Item -LiteralPath $RollbackPath -Force -ErrorAction SilentlyContinue
    }
    $script:ExeRollbackPath = ''
    $script:ExeReplacementState = 'committed'
    Write-StageLog 'exe-replacement' 'committed-rollback-removed' $ExePath $null
}
function Get-FailureExeStateText {
    switch ($script:ExeReplacementState) {
        'committed' { return 'LakeSong.exe was updated and verified.' }
        'rolled-back' { return 'The previous LakeSong.exe was restored.' }
        'rollback-failed' { return 'WARNING: rollback did not complete. Check LakeSong.exe and the dated backup beside it before launching.' }
        'rollback-unavailable' { return 'WARNING: rollback file was unavailable. Check LakeSong.exe and the dated backup beside it before launching.' }
        'replaced-pending-manifest' { return 'LakeSong.exe was replaced but the update did not finish. Check the log before launching.' }
        default { return 'The current LakeSong.exe was left untouched.' }
    }
}

function Show-UpdaterStartupError($Message) {
    Write-UpdaterLog "ERROR $Message"
    Write-BoundedLogLine $ErrLog $Message
    if ($script:GuiMode) {
        try {
            Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
            [void][System.Windows.Forms.MessageBox]::Show(
                "LakeSong Updater could not start.`r`n`r`n$Message`r`n`r`nDetails are in lakesong-updater.log beside LakeSong.exe.",
                'LakeSong Updater', 'OK', 'Error')
        } catch { }
    } else {
        Write-Host "Update failed: $Message"
    }
}
function Get-UpdaterScopeId {
    $Normalized = [System.IO.Path]::GetFullPath($Folder).TrimEnd('\').ToLowerInvariant()
    $Sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $Hash = $Sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($Normalized))
        return ([BitConverter]::ToString($Hash).Replace('-', '').ToLowerInvariant()).Substring(0, 24)
    } finally { $Sha.Dispose() }
}
function Release-UpdaterSingleInstance {
    try {
        if ($script:UpdaterMutexHeld -and $script:UpdaterMutex) {
            $script:UpdaterMutex.ReleaseMutex()
        }
    } catch { }
    $script:UpdaterMutexHeld = $false
    try { if ($script:UpdaterMutex) { $script:UpdaterMutex.Dispose() } } catch { }
    try { if ($script:UpdaterWakeEvent) { $script:UpdaterWakeEvent.Dispose() } } catch { }
    $script:UpdaterMutex = $null
    $script:UpdaterWakeEvent = $null
}
function Acquire-UpdaterSingleInstance {
    # Named mutex scoped to this install folder. Abandoned mutex
    # (previous updater killed/crashed) is treated as acquired:
    # stale recovery is automatic and no lock file can strand it.
    $script:UpdaterScopeId = Get-UpdaterScopeId
    $MutexName = "Local\LakeSongUpdater-$script:UpdaterScopeId"
    $EventName = "Local\LakeSongUpdaterWake-$script:UpdaterScopeId"
    $CreatedNew = $false
    $script:UpdaterMutex = New-Object System.Threading.Mutex($false, $MutexName, [ref]$CreatedNew)
    try {
        $script:UpdaterMutexHeld = $script:UpdaterMutex.WaitOne(0)
    } catch [System.Threading.AbandonedMutexException] {
        $script:UpdaterMutexHeld = $true
        Write-UpdaterLog 'Recovered abandoned updater mutex from a previous updater process.'
    }
    if ($script:UpdaterMutexHeld) {
        $EventCreated = $false
        $script:UpdaterWakeEvent = New-Object System.Threading.EventWaitHandle($false, [System.Threading.EventResetMode]::AutoReset, $EventName, [ref]$EventCreated)
        return $true
    }
    # Second launch: wake the running window, announce clearly, and
    # exit before prompts/downloads/deletion/settings writes.
    try {
        $Wake = [System.Threading.EventWaitHandle]::OpenExisting($EventName)
        try { [void]$Wake.Set() } finally { $Wake.Dispose() }
    } catch { }
    $Message = 'LakeSong Updater is already running for this folder. The running updater window has been brought forward. This second launch will exit without checking, downloading, prompting, or deleting anything.'
    Write-UpdaterLog "Second updater launch refused by single-instance mutex. Scope=$script:UpdaterScopeId"
    if ($script:GuiMode) {
        try {
            Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
            [void][System.Windows.Forms.MessageBox]::Show($Message, 'LakeSong Updater already running', 'OK', 'Information')
        } catch { Write-Host $Message }
    } else {
        Write-Host $Message
    }
    try { $script:UpdaterMutex.Dispose() } catch { }
    $script:UpdaterMutex = $null
    return $false
}
# Catch GUI construction/startup failures too, not only update work.
# A hidden-console double-click must log and show the failure.
trap {
    Show-UpdaterStartupError $_.Exception.Message
    exit 1
}
if (-not (Acquire-UpdaterSingleInstance)) { exit 0 }
Write-UpdaterLog "Updater start. GuiMode=$script:GuiMode Console=$Console CheckOnly=$CheckOnly RunId=$script:RunId Scope=$script:UpdaterScopeId Apartment=$([System.Threading.Thread]::CurrentThread.GetApartmentState())"

# ---------- GUI (Win98 popup, palette color-hex 1054902) ----------
# Palette: #008689 teal to #3fb0da sky title gradient, #8ec582
# green segmented loading blocks, #dd6541 orange error accent
# only, #ffd700 gold only if an accent is needed. Kept Win98
# parts: light gray #C0C0C0 body, status/version/detail areas,
# raised Cancel/Close and title buttons, black text, white
# sunken track, white/black/gray bevels. Fixed initial 520x300
# centered window, never maximized/fullscreen, maximum size capped.
# Native controls only for interaction (Form, Panel, Label, native
# ProgressBar, Button): screen readers get name, role, and value.
# The title strip and bevels are decorative paint on panels; the
# minimize/maximize/close glyphs are native Buttons with accessible
# names. Announcements, keyboard, and focus behavior are unchanged.
function Center-FormInWorkingArea($TargetForm) {
    try {
        $Area = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
        $Width = [Math]::Min($TargetForm.Width, $Area.Width)
        $Height = [Math]::Min($TargetForm.Height, $Area.Height)
        $TargetForm.Location = New-Object System.Drawing.Point(
            ($Area.X + [Math]::Max(0, [int](($Area.Width - $Width) / 2))),
            ($Area.Y + [Math]::Max(0, [int](($Area.Height - $Height) / 2))))
    } catch { Write-UpdaterLog "Center form failed: $($_.Exception.Message)" }
}
function Show-FormNormalForeground($TargetForm) {
    $script:ActiveForm = $TargetForm
    # Inherited hidden/minimized process show-state must never leave
    # the prompt or updater invisible. Force normal + taskbar +
    # foreground, then log the resulting state as evidence.
    $TargetForm.WindowState = 'Normal'
    $TargetForm.ShowInTaskbar = $true
    Center-FormInWorkingArea $TargetForm
    if ($TargetForm.PSObject.Methods['ForceVisibleNormal']) {
        $TargetForm.ForceVisibleNormal()
    } else {
        $TargetForm.Visible = $true
        $TargetForm.Show()
        $TargetForm.WindowState = 'Normal'
        $TargetForm.TopMost = $true
        $TargetForm.Activate()
        $TargetForm.BringToFront()
        $TargetForm.TopMost = $false
        $TargetForm.Activate()
    }
    Write-UpdaterLog "Form shown. Title=$($TargetForm.Text) Visible=$($TargetForm.Visible) WindowState=$($TargetForm.WindowState) Bounds=$($TargetForm.Bounds) ShowInTaskbar=$($TargetForm.ShowInTaskbar)"
    if ($script:GuiMode -and -not $script:WakeTimer) {
        # Modal prompts do not call Pump-Ui. A WinForms timer still
        # ticks during ShowDialog, so a second launch can restore
        # the prompt/updater instead of leaving it behind Explorer.
        $script:WakeTimer = New-Object System.Windows.Forms.Timer
        $script:WakeTimer.Interval = 400
        $script:WakeTimer.Add_Tick({ Test-UpdaterWakeRequest })
        $script:WakeTimer.Start()
    }
}
function Test-UpdaterWakeRequest {
    if (-not $script:GuiMode -or -not $script:UpdaterWakeEvent) { return }
    $Now = [DateTime]::UtcNow
    if (($Now - $script:LastWakeCheckUtc).TotalMilliseconds -lt 200) { return }
    $script:LastWakeCheckUtc = $Now
    try {
        if ($script:UpdaterWakeEvent.WaitOne(0) -and $script:ActiveForm) {
            Write-UpdaterLog 'Second launch requested foreground; restoring running updater window.'
            Show-FormNormalForeground $script:ActiveForm
        }
    } catch { }
}
function Flash-UpdaterTaskbar {
    if (-not $script:GuiMode -or -not $script:ActiveForm) { return }
    try {
        if ($script:ActiveForm.PSObject.Methods['FlashTaskbarIfNotForeground']) {
            $script:ActiveForm.FlashTaskbarIfNotForeground()
        }
    } catch { }
}
if ($script:GuiMode) {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    # Borderless Win98 frame removes the native minimize/system-menu
    # styles even when MinimizeBox is true, which can leave the
    # taskbar button unable to restore the window. This native Form
    # subclass restores WS_MINIMIZEBOX | WS_SYSMENU and handles
    # SC_MINIMIZE/SC_RESTORE explicitly; download work continues in
    # Pump-Ui while minimized.
    if (-not ('LakeSongUpdaterForm' -as [type]) -or -not ('LakeSongUpdaterPanel' -as [type])) {
        Add-Type -ReferencedAssemblies System.Windows.Forms -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Windows.Forms;
public class LakeSongUpdaterPanel : Panel {
    public LakeSongUpdaterPanel() {
        // Control.ResizeRedraw and Control.DoubleBuffered are
        // protected, so PowerShell cannot assign them directly.
        // SetStyle is the supported subclass route.
        SetStyle(ControlStyles.ResizeRedraw |
                 ControlStyles.OptimizedDoubleBuffer |
                 ControlStyles.AllPaintingInWmPaint, true);
        UpdateStyles();
    }
}
public class LakeSongUpdaterForm : Form {
    public LakeSongUpdaterForm() {
        SetStyle(ControlStyles.ResizeRedraw |
                 ControlStyles.OptimizedDoubleBuffer |
                 ControlStyles.AllPaintingInWmPaint, true);
        UpdateStyles();
    }
    private const int WS_MINIMIZEBOX = 0x00020000;
    private const int WS_SYSMENU = 0x00080000;
    private const int WM_SYSCOMMAND = 0x0112;
    private const int SC_MINIMIZE = 0xF020;
    private const int SC_RESTORE = 0xF120;
    private const int SW_SHOWNORMAL = 1;
    [DllImport("user32.dll")] private static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] private static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] private static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] private static extern bool FlashWindowEx(ref FLASHWINFO pwfi);
    [StructLayout(LayoutKind.Sequential)]
    private struct FLASHWINFO {
        public uint cbSize;
        public IntPtr hwnd;
        public uint dwFlags;
        public uint uCount;
        public uint dwTimeout;
    }
    public void FlashTaskbarIfNotForeground() {
        if (!Visible || GetForegroundWindow() == Handle) return;
        FLASHWINFO info = new FLASHWINFO();
        info.cbSize = (uint)Marshal.SizeOf(info);
        info.hwnd = Handle;
        info.dwFlags = 0x00000003 | 0x0000000C; // FLASHW_ALL | FLASHW_TIMERNOFG
        info.uCount = 3;
        info.dwTimeout = 0;
        FlashWindowEx(ref info);
    }
    public void ForceVisibleNormal() {
        WindowState = FormWindowState.Normal;
        ShowInTaskbar = true;
        Visible = true;
        Show();
        ShowWindow(Handle, SW_SHOWNORMAL);
        WindowState = FormWindowState.Normal;
        TopMost = true;
        Activate();
        BringToFront();
        SetForegroundWindow(Handle);
        TopMost = false;
        Activate();
    }
    protected override CreateParams CreateParams {
        get {
            CreateParams cp = base.CreateParams;
            cp.Style |= WS_MINIMIZEBOX | WS_SYSMENU;
            return cp;
        }
    }
    protected override void WndProc(ref Message m) {
        if (m.Msg == WM_SYSCOMMAND) {
            int cmd = m.WParam.ToInt32() & 0xFFF0;
            if (cmd == SC_MINIMIZE) {
                WindowState = FormWindowState.Minimized;
                return;
            }
            if (cmd == SC_RESTORE) {
                ForceVisibleNormal();
                return;
            }
        }
        base.WndProc(ref m);
    }
}
'@
    }
    # No EnableVisualStyles: classic raised/sunken bevels, dotted
    # focus rectangle, and segmented ProgressBar blocks.
    $Teal = [System.Drawing.Color]::FromArgb(0, 134, 137)      # #008689
    $Gold = [System.Drawing.Color]::FromArgb(255, 215, 0)      # #ffd700
    $Sky = [System.Drawing.Color]::FromArgb(63, 176, 218)      # #3fb0da
    $Orange = [System.Drawing.Color]::FromArgb(221, 101, 65)   # #dd6541
    $Green = [System.Drawing.Color]::FromArgb(142, 197, 130)   # #8ec582
    $Gray = [System.Drawing.Color]::FromArgb(192, 192, 192)    # #C0C0C0 kept Win98 gray
    $Black = [System.Drawing.Color]::Black
    $White = [System.Drawing.Color]::White
    $script:Win98NormalSize = New-Object System.Drawing.Size(520, 300)
    $script:Win98MaxSize = New-Object System.Drawing.Size(760, 520)
    $script:Win98Maximized = $false
    $script:Win98Minimized = $false
    $script:Win98RestoreSize = $script:Win98NormalSize
    $script:DragOffset = $null
    $script:ResizeStart = $null

    $script:Form = New-Object LakeSongUpdaterForm
    $script:Form.Text = 'LakeSong Updater'
    $script:Form.AccessibleName = 'LakeSong Updater'
    $script:Form.AccessibleDescription = 'LakeSong update progress window. Current status: Checking for Updates.'
    $script:Form.AutoScaleDimensions = New-Object System.Drawing.SizeF(96, 96)
    $script:Form.AutoScaleMode = 'Dpi'
    $script:Form.ClientSize = $script:Win98NormalSize
    $script:Form.MinimumSize = New-Object System.Drawing.Size(440, 280)
    $script:Form.MaximumSize = $script:Win98MaxSize
    $script:Form.WindowState = 'Normal'
    $script:Form.FormBorderStyle = 'None'
    $script:Form.MaximizeBox = $false
    $script:Form.MinimizeBox = $true
    $script:Form.ShowInTaskbar = $true
    $script:Form.StartPosition = 'Manual'
    $script:Form.Visible = $false
    $script:Form.BackColor = $Gray
    $script:Form.ForeColor = $Black
    $script:Form.Font = New-Object System.Drawing.Font('Tahoma', 11)
    # White/black raised bevel around the window body (decorative).
    $script:Form.Add_Paint({
        param($sender, $e)
        $r = $script:Form.ClientRectangle
        $e.Graphics.DrawRectangle([System.Drawing.Pens]::White, 0, 0, $r.Width - 1, $r.Height - 1)
        $e.Graphics.DrawRectangle([System.Drawing.Pens]::Black, 1, 1, $r.Width - 3, $r.Height - 3)
    })

    # Root/content TableLayoutPanels distribute extra height at the
    # capped maximized size instead of leaving a vast empty middle.
    $script:RootLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $script:RootLayout.Dock = 'Fill'
    $script:RootLayout.Margin = New-Object System.Windows.Forms.Padding(0)
    $script:RootLayout.Padding = New-Object System.Windows.Forms.Padding(4)
    $script:RootLayout.ColumnCount = 1
    $script:RootLayout.RowCount = 2
    [void]$script:RootLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Percent', 100)))
    [void]$script:RootLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Absolute', 34)))
    [void]$script:RootLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Percent', 100)))
    $script:RootLayout.BackColor = $Gray
    $script:RootLayout.TabStop = $false
    $script:RootLayout.AccessibleName = 'Updater layout'
    $script:Form.Controls.Add($script:RootLayout)

    $script:ContentLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $script:ContentLayout.Dock = 'Fill'
    $script:ContentLayout.Margin = New-Object System.Windows.Forms.Padding(0)
    $script:ContentLayout.Padding = New-Object System.Windows.Forms.Padding(18, 8, 18, 12)
    $script:ContentLayout.ColumnCount = 1
    $script:ContentLayout.RowCount = 5
    [void]$script:ContentLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Percent', 100)))
    foreach ($RowPercent in @(16, 10, 15, 39, 20)) {
        [void]$script:ContentLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Percent', $RowPercent)))
    }
    $script:ContentLayout.BackColor = $Gray
    $script:ContentLayout.TabStop = $false
    $script:ContentLayout.AccessibleName = 'Updater content layout'
    $script:RootLayout.Controls.Add($script:ContentLayout, 0, 1)

    # Title strip: teal-to-sky gradient (decorative paint), white
    # title text, gray native glyph buttons.
    $script:TitlePanel = New-Object LakeSongUpdaterPanel
    $script:TitlePanel.Dock = 'Fill'
    $script:TitlePanel.Margin = New-Object System.Windows.Forms.Padding(0)
    $script:TitlePanel.TabStop = $false
    $script:TitlePanel.AccessibleName = 'LakeSong Updater title bar'
    $script:TitlePanel.AccessibleDescription = 'Window title bar. Drag to move the window.'
    $script:TitlePanel.Add_Paint({
        param($sender, $e)
        $rect = $script:TitlePanel.ClientRectangle
        $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, $Teal, $Sky, [System.Drawing.Drawing2D.LinearGradientMode]::Horizontal)
        try { $e.Graphics.FillRectangle($brush, $rect) } finally { $brush.Dispose() }
    })
    $script:TitlePanel.Add_MouseDown({
        param($sender, $e)
        if ($e.Button -eq [System.Windows.Forms.MouseButtons]::Left) {
            $script:DragOffset = New-Object System.Drawing.Point($e.X, $e.Y)
        }
    })
    $script:TitlePanel.Add_MouseMove({
        param($sender, $e)
        if ($script:DragOffset -and $e.Button -eq [System.Windows.Forms.MouseButtons]::Left) {
            $p = $script:Form.PointToScreen((New-Object System.Drawing.Point($e.X, $e.Y)))
            $script:Form.Location = New-Object System.Drawing.Point(($p.X - $script:DragOffset.X - 4), ($p.Y - $script:DragOffset.Y - 4))
        }
    })
    $script:TitlePanel.Add_MouseUp({ $script:DragOffset = $null })
    $script:RootLayout.Controls.Add($script:TitlePanel, 0, 0)

    $script:TitleLabel = New-Object System.Windows.Forms.Label
    $script:TitleLabel.Text = 'LakeSong Updater'
    $script:TitleLabel.AccessibleName = 'LakeSong Updater'
    $script:TitleLabel.AccessibleDescription = 'Window title.'
    $script:TitleLabel.Font = New-Object System.Drawing.Font('Tahoma', 11, [System.Drawing.FontStyle]::Bold)
    $script:TitleLabel.ForeColor = $White
    $script:TitleLabel.BackColor = [System.Drawing.Color]::Transparent
    $script:TitleLabel.Location = New-Object System.Drawing.Point(8, 5)
    $script:TitleLabel.Size = New-Object System.Drawing.Size(360, 22)
    $script:TitleLabel.Anchor = 'Top, Left, Right'
    $script:TitleLabel.TabStop = $false
    $script:TitleLabel.UseMnemonic = $false
    $script:TitleLabel.Add_MouseDown({
        param($sender, $e)
        if ($e.Button -eq [System.Windows.Forms.MouseButtons]::Left) {
            $script:DragOffset = New-Object System.Drawing.Point(($e.X + 8), ($e.Y + 5))
        }
    })
    $script:TitleLabel.Add_MouseMove({
        param($sender, $e)
        if ($script:DragOffset -and $e.Button -eq [System.Windows.Forms.MouseButtons]::Left) {
            $p = $script:TitleLabel.PointToScreen((New-Object System.Drawing.Point($e.X, $e.Y)))
            $script:Form.Location = New-Object System.Drawing.Point(($p.X - $script:DragOffset.X - 4), ($p.Y - $script:DragOffset.Y - 4))
        }
    })
    $script:TitleLabel.Add_MouseUp({ $script:DragOffset = $null })
    $script:TitlePanel.Controls.Add($script:TitleLabel)

    function New-TitleButton($Glyph, $AccName, $AccDesc, $X, $Tab) {
        $b = New-Object System.Windows.Forms.Button
        $b.Text = $Glyph
        $b.AccessibleName = $AccName
        $b.AccessibleDescription = $AccDesc
        $b.Location = New-Object System.Drawing.Point($X, 4)
        $b.Size = New-Object System.Drawing.Size(24, 22)
        $b.Anchor = 'Top, Right'
        $b.TabIndex = $Tab
        $b.TabStop = $true
        $b.FlatStyle = 'Popup'
        $b.UseVisualStyleBackColor = $false
        $b.BackColor = $Gray
        $b.ForeColor = $Black
        $b.Font = New-Object System.Drawing.Font('Tahoma', 10, [System.Drawing.FontStyle]::Bold)
        $script:TitlePanel.Controls.Add($b)
        return $b
    }
    $script:MinimizeButton = New-TitleButton '_' 'Minimize updater window' 'Minimizes the LakeSong Updater window. The update continues.' 428 5
    $script:MinimizeButton.Add_Click({ $script:Win98RestoreSize = $script:Form.ClientSize; $script:Form.WindowState = 'Minimized' })
    $script:MaximizeButton = New-TitleButton ([char]0x25A1) 'Maximize updater window' 'Enlarges the LakeSong Updater window to its maximum capped size. It never fills the whole screen.' 454 6
    $script:MaximizeButton.Add_Click({
        if ($script:Win98Maximized) {
            $script:Form.ClientSize = $script:Win98RestoreSize
            $script:Win98Maximized = $false
            $script:MaximizeButton.AccessibleName = 'Maximize updater window'
        } else {
            $script:Win98RestoreSize = $script:Form.ClientSize
            $script:Form.ClientSize = $script:Win98MaxSize
            $script:Win98Maximized = $true
            $script:MaximizeButton.AccessibleName = 'Restore updater window size'
        }
        $area = [System.Windows.Forms.Screen]::FromControl($script:Form).WorkingArea
        $script:Form.Location = New-Object System.Drawing.Point(
            ($area.X + [int](($area.Width - $script:Form.Width) / 2)),
            ($area.Y + [int](($area.Height - $script:Form.Height) / 2)))
    })
    $script:TitleCloseButton = New-TitleButton 'X' 'Close updater window' 'Cancels checking or downloading, or closes the window when the update has finished or failed. The current LakeSong.exe is left untouched on cancel.' 480 7
    $script:TitleCloseButton.Add_Click({ $script:Form.Close() })

    $script:StatusLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $script:StatusLayout.Dock = 'Fill'
    $script:StatusLayout.Margin = New-Object System.Windows.Forms.Padding(0)
    $script:StatusLayout.ColumnCount = 2
    $script:StatusLayout.RowCount = 1
    [void]$script:StatusLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Absolute', 16)))
    [void]$script:StatusLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Percent', 100)))
    [void]$script:StatusLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Percent', 100)))
    $script:StatusLayout.BackColor = $Gray
    $script:StatusLayout.TabStop = $false
    $script:ContentLayout.Controls.Add($script:StatusLayout, 0, 0)

    # Orange error accent bar, hidden unless an error is shown.
    $script:ErrorAccent = New-Object LakeSongUpdaterPanel
    $script:ErrorAccent.BackColor = $Orange
    $script:ErrorAccent.Dock = 'Fill'
    $script:ErrorAccent.Margin = New-Object System.Windows.Forms.Padding(0, 8, 8, 8)
    $script:ErrorAccent.TabStop = $false
    $script:ErrorAccent.Visible = $false
    $script:ErrorAccent.AccessibleName = 'Error indicator'
    $script:ErrorAccent.AccessibleDescription = 'Orange bar shown only when an error occurred. The error is also given as text.'
    $script:StatusLayout.Controls.Add($script:ErrorAccent, 0, 0)

    $script:StatusLabel = New-Object System.Windows.Forms.Label
    $script:StatusLabel.Text = 'Checking for Updates'
    $script:StatusLabel.AccessibleName = 'Update status: Checking for Updates'
    $script:StatusLabel.AccessibleDescription = 'Current update status.'
    $script:StatusLabel.TabIndex = 0
    $script:StatusLabel.TabStop = $false
    $script:StatusLabel.Dock = 'Fill'
    $script:StatusLabel.AutoSize = $false
    $script:StatusLabel.Margin = New-Object System.Windows.Forms.Padding(0)
    $script:StatusLabel.TextAlign = 'MiddleLeft'
    $script:StatusLabel.Font = New-Object System.Drawing.Font('Tahoma', 14, [System.Drawing.FontStyle]::Bold)
    $script:StatusLabel.UseCompatibleTextRendering = $false
    $script:StatusLabel.ForeColor = $Black
    $script:StatusLabel.BackColor = $Gray
    $script:StatusLabel.UseMnemonic = $false
    $script:StatusLayout.Controls.Add($script:StatusLabel, 1, 0)

    $script:VersionLabel = New-Object System.Windows.Forms.Label
    $script:VersionLabel.Text = ''
    $script:VersionLabel.AccessibleName = 'Latest version: not known yet'
    $script:VersionLabel.AccessibleDescription = 'Latest LakeSong version found by the updater.'
    $script:VersionLabel.TabIndex = 1
    $script:VersionLabel.TabStop = $false
    $script:VersionLabel.Dock = 'Fill'
    $script:VersionLabel.Margin = New-Object System.Windows.Forms.Padding(0)
    $script:VersionLabel.AutoSize = $false
    $script:VersionLabel.UseCompatibleTextRendering = $false
    $script:VersionLabel.TextAlign = 'MiddleLeft'
    $script:VersionLabel.ForeColor = $Black
    $script:VersionLabel.BackColor = $Gray
    $script:VersionLabel.UseMnemonic = $false
    $script:ContentLayout.Controls.Add($script:VersionLabel, 0, 1)

    $script:ProgressLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $script:ProgressLayout.Dock = 'Fill'
    $script:ProgressLayout.Margin = New-Object System.Windows.Forms.Padding(0)
    $script:ProgressLayout.ColumnCount = 1
    $script:ProgressLayout.RowCount = 3
    [void]$script:ProgressLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Percent', 100)))
    [void]$script:ProgressLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Percent', 50)))
    [void]$script:ProgressLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Absolute', 34)))
    [void]$script:ProgressLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Percent', 50)))
    $script:ProgressLayout.BackColor = $Gray
    $script:ProgressLayout.TabStop = $false
    $script:ContentLayout.Controls.Add($script:ProgressLayout, 0, 2)

    # Sunken white track panel behind the native ProgressBar.
    $script:ProgressTrack = New-Object LakeSongUpdaterPanel
    $script:ProgressTrack.BorderStyle = 'Fixed3D'
    $script:ProgressTrack.BackColor = $White
    $script:ProgressTrack.Dock = 'Fill'
    $script:ProgressTrack.Margin = New-Object System.Windows.Forms.Padding(0)
    $script:ProgressTrack.TabStop = $false
    $script:ProgressTrack.AccessibleName = 'Progress track'
    $script:ProgressTrack.AccessibleDescription = 'Sunken track containing the update progress bar.'
    $script:ProgressLayout.Controls.Add($script:ProgressTrack, 0, 1)

    # Native ProgressBar, segmented green blocks: screen readers
    # get name, role, and value; percent/MB text is not color alone.
    $script:ProgressBar = New-Object System.Windows.Forms.ProgressBar
    $script:ProgressBar.AccessibleName = 'Update download progress'
    $script:ProgressBar.AccessibleDescription = 'Checking for updates. Progress is not measured yet.'
    $script:ProgressBar.AccessibleRole = 'ProgressBar'
    $script:ProgressBar.Dock = 'Fill'
    $script:ProgressBar.Margin = New-Object System.Windows.Forms.Padding(4)
    $script:ProgressBar.TabIndex = 2
    $script:ProgressBar.TabStop = $false
    $script:ProgressBar.Minimum = 0
    $script:ProgressBar.Maximum = 100
    $script:ProgressBar.Value = 0
    $script:ProgressBar.Style = 'Marquee'
    $script:ProgressBar.MarqueeAnimationSpeed = 30
    $script:ProgressBar.ForeColor = $Green
    $script:ProgressBar.BackColor = $White
    $script:ProgressTrack.Controls.Add($script:ProgressBar)

    $script:DetailLabel = New-Object System.Windows.Forms.Label
    $script:DetailLabel.Text = ''
    $script:DetailLabel.AccessibleName = 'Update detail'
    $script:DetailLabel.AccessibleDescription = 'Details for the current update step, as text.'
    $script:DetailLabel.TabIndex = 3
    $script:DetailLabel.TabStop = $false
    $script:DetailLabel.Dock = 'Fill'
    $script:DetailLabel.AutoSize = $false
    $script:DetailLabel.Margin = New-Object System.Windows.Forms.Padding(0, 6, 0, 6)
    $script:DetailLabel.UseCompatibleTextRendering = $false
    $script:DetailLabel.Padding = New-Object System.Windows.Forms.Padding(8)
    $script:DetailLabel.BorderStyle = 'Fixed3D'
    $script:DetailLabel.TextAlign = 'TopLeft'
    $script:DetailLabel.ForeColor = $Black
    $script:DetailLabel.BackColor = $Gray
    $script:DetailLabel.UseMnemonic = $false
    $script:ContentLayout.Controls.Add($script:DetailLabel, 0, 3)

    $script:ButtonLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $script:ButtonLayout.Dock = 'Fill'
    $script:ButtonLayout.Margin = New-Object System.Windows.Forms.Padding(0)
    $script:ButtonLayout.ColumnCount = 2
    $script:ButtonLayout.RowCount = 3
    [void]$script:ButtonLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Percent', 100)))
    [void]$script:ButtonLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Absolute', 120)))
    [void]$script:ButtonLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Percent', 50)))
    [void]$script:ButtonLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Absolute', 36)))
    [void]$script:ButtonLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Percent', 50)))
    $script:ButtonLayout.BackColor = $Gray
    $script:ButtonLayout.TabStop = $false
    $script:ContentLayout.Controls.Add($script:ButtonLayout, 0, 4)

    $script:CancelButton = New-Object System.Windows.Forms.Button
    $script:CancelButton.Text = '&Cancel.'
    $script:CancelButton.AccessibleName = 'Cancel update (Alt+C)'
    $script:CancelButton.AccessibleDescription = 'Cancels checking or downloading. The current LakeSong.exe is left untouched.'
    $script:CancelButton.Dock = 'Fill'
    $script:CancelButton.Margin = New-Object System.Windows.Forms.Padding(0)
    $script:CancelButton.TabIndex = 4
    $script:CancelButton.TabStop = $true
    $script:CancelButton.FlatStyle = 'Popup'
    $script:CancelButton.UseVisualStyleBackColor = $false
    $script:CancelButton.BackColor = $Gray
    $script:CancelButton.ForeColor = $Black
    $script:CancelButton.Font = New-Object System.Drawing.Font('Tahoma', 11)
    $script:CancelButton.Add_Click({
        if ($script:Cancellable) {
            $script:CancelRequested = $true
            $script:CancelButton.Enabled = $false
            $script:CancelButton.AccessibleDescription = 'Cancellation requested. Waiting for the updater to stop safely.'
            $script:DetailLabel.Text = 'Cancelling...'
            $script:DetailLabel.AccessibleDescription = 'Cancelling. The current LakeSong.exe will be left untouched.'
        }
    })
    $script:ButtonLayout.Controls.Add($script:CancelButton, 1, 1)
    $script:Form.CancelButton = $script:CancelButton
    $script:Form.AcceptButton = $null

    $script:CloseButton = New-Object System.Windows.Forms.Button
    $script:CloseButton.Text = 'C&lose.'
    $script:CloseButton.AccessibleName = 'Close updater (Alt+L)'
    $script:CloseButton.AccessibleDescription = 'Closes the LakeSong Updater window.'
    $script:CloseButton.Dock = 'Fill'
    $script:CloseButton.Margin = New-Object System.Windows.Forms.Padding(0)
    $script:CloseButton.TabIndex = 4
    $script:CloseButton.TabStop = $true
    $script:CloseButton.FlatStyle = 'Popup'
    $script:CloseButton.UseVisualStyleBackColor = $false
    $script:CloseButton.BackColor = $Gray
    $script:CloseButton.ForeColor = $Black
    $script:CloseButton.Font = New-Object System.Drawing.Font('Tahoma', 11)
    $script:CloseButton.Visible = $false
    $script:CloseButton.Add_Click({ $script:Form.Close() })
    $script:ButtonLayout.Controls.Add($script:CloseButton, 1, 1)

    # Resize grip (mouse only; keyboard users use the maximize
    # button). Window size stays within the minimum/maximum cap.
    $script:ResizeGrip = New-Object LakeSongUpdaterPanel
    $script:ResizeGrip.Location = New-Object System.Drawing.Point(500, 280)
    $script:ResizeGrip.Size = New-Object System.Drawing.Size(16, 16)
    $script:ResizeGrip.Anchor = 'Bottom, Right'
    $script:ResizeGrip.Cursor = [System.Windows.Forms.Cursors]::SizeNWSE
    $script:ResizeGrip.TabStop = $false
    $script:ResizeGrip.AccessibleName = 'Resize handle'
    $script:ResizeGrip.AccessibleDescription = 'Drag to resize the updater window within its size limits. Keyboard alternative: the maximize button in the title bar.'
    $script:ResizeGrip.Add_Paint({
        param($sender, $e)
        foreach ($i in 0..2) {
            $o = 4 + ($i * 4)
            $e.Graphics.DrawLine([System.Drawing.Pens]::White, (16 - $o), 15, 15, (16 - $o))
            $e.Graphics.DrawLine([System.Drawing.Pens]::Black, (15 - $o), 15, 15, (15 - $o))
        }
    })
    $script:ResizeGrip.Add_MouseDown({
        param($sender, $e)
        if ($e.Button -eq [System.Windows.Forms.MouseButtons]::Left) {
            $script:ResizeStart = @{ Point = [System.Windows.Forms.Cursor]::Position; Size = $script:Form.ClientSize }
        }
    })
    $script:ResizeGrip.Add_MouseMove({
        param($sender, $e)
        if ($script:ResizeStart -and $e.Button -eq [System.Windows.Forms.MouseButtons]::Left) {
            $now = [System.Windows.Forms.Cursor]::Position
            $w = $script:ResizeStart.Size.Width + ($now.X - $script:ResizeStart.Point.X)
            $h = $script:ResizeStart.Size.Height + ($now.Y - $script:ResizeStart.Point.Y)
            $w = [Math]::Max($script:Form.MinimumSize.Width, [Math]::Min($script:Form.MaximumSize.Width, $w))
            $h = [Math]::Max($script:Form.MinimumSize.Height, [Math]::Min($script:Form.MaximumSize.Height, $h))
            $script:Form.ClientSize = New-Object System.Drawing.Size($w, $h)
            $script:Win98Maximized = $false
        }
    })
    $script:ResizeGrip.Add_MouseUp({ $script:ResizeStart = $null })
    $script:Form.Controls.Add($script:ResizeGrip)
    $script:ResizeGrip.BringToFront()

    $script:Form.Add_Resize({
        # Full invalidation prevents stale bevel/gradient lines at
        # the old size after maximize/restore/minimize.
        $script:Form.Invalidate($true)
        try { $script:ContentLayout.PerformLayout() } catch { }
        if ($script:Form.WindowState -eq 'Minimized') {
            $script:Win98Minimized = $true
            return
        }
        if ($script:Win98Minimized) {
            $script:Win98Minimized = $false
            Show-FormNormalForeground $script:Form
            if ($script:CloseButton.Visible) { [void]$script:CloseButton.Focus() }
            elseif ($script:CancelButton.Enabled) { [void]$script:CancelButton.Focus() }
            Announce-Accessible "$($script:StatusLabel.Text). $($script:DetailLabel.Text)" $false
        }
    })
    $script:Form.Add_FormClosing({
        param($sender, $e)
        if ($script:Busy) {
            $e.Cancel = $true
            if ($script:Cancellable) {
                $script:CancelRequested = $true
                $script:CancelButton.Enabled = $false
                $script:CancelButton.AccessibleDescription = 'Cancellation requested. Waiting for the updater to stop safely.'
                $script:DetailLabel.Text = 'Cancelling...'
                $script:DetailLabel.AccessibleDescription = 'Cancelling. The current LakeSong.exe will be left untouched.'
            } else {
                $script:DetailLabel.Text = 'Updating cannot be cancelled safely while verifying, backing up, and replacing LakeSong.exe. The window closes when done.'
                $script:DetailLabel.AccessibleDescription = $script:DetailLabel.Text
            }
        }
    })
}

function Pump-Ui {
    if (-not $script:GuiMode) { return }
    Test-UpdaterWakeRequest
    [System.Windows.Forms.Application]::DoEvents()
}

function Announce-Accessible($Message, $Important) {
    # Sparse screen-reader announcements: status transitions and
    # download milestones only. Uses a UI Automation notification
    # when the runtime supports it; otherwise the accessible name
    # and description updates in Set-Status/Set-ProgressPercent are
    # the fallback. Never moves keyboard focus.
    if (-not $script:GuiMode -or -not $Message) { return }
    try {
        Add-Type -AssemblyName UIAutomationClient -ErrorAction Stop
        Add-Type -AssemblyName UIAutomationTypes -ErrorAction Stop
        $Element = [System.Windows.Automation.AutomationElement]::FromHandle($script:Form.Handle)
        if ($Element) {
            $Kind = [System.Windows.Automation.AutomationNotificationKind]::ActionCompleted
            if ($Important) {
                $Processing = [System.Windows.Automation.AutomationNotificationProcessing]::ImportantAll
            } else {
                $Processing = [System.Windows.Automation.AutomationNotificationProcessing]::ImportantMostRecent
            }
            $Element.RaiseNotificationEvent($Kind, $Processing, $Message, 'LakeSongUpdaterStatus')
        }
    }
    catch {
        # Older runtime without UIA notifications: accessible
        # name/description updates remain available to browse.
    }
}

function Get-DisplayStatusText($Text) {
    # Visible heading fits 520x300 and the 440px minimum at Tahoma
    # 14 bold. Full status remains in AccessibleName, form
    # description, announcements, and logs.
    if ($Text -eq 'Updating to the most recent version') { return 'Updating LakeSong' }
    return $Text
}
function Set-Status($Text, $Detail, $ForceAnnounce) {
    $script:FullStatusText = $Text
    if ($script:GuiMode) {
        $script:StatusLabel.Text = Get-DisplayStatusText $Text
        $script:StatusLabel.AccessibleName = "Update status: $Text"
        if ($null -ne $Detail) {
            $script:DetailLabel.Text = $Detail
            $script:DetailLabel.AccessibleDescription = $Detail
            $script:StatusLabel.AccessibleDescription = $Detail
        }
        $script:Form.AccessibleDescription = "LakeSong update progress window. Current status: $Text."
        if ($Text -ne $script:LastAnnouncedStatus) {
            $script:LastAnnouncedStatus = $Text
            $Message = $Text
            if ($Text -eq 'Downloading Updates' -and $script:VersionLabel.Text) {
                $Message = "Downloading Updates, version $($script:VersionLabel.Text)"
            }
            Announce-Accessible $Message $false
            Flash-UpdaterTaskbar
        }
        elseif ($ForceAnnounce -and $Detail) {
            Announce-Accessible $Detail $true
        }
        Pump-Ui
    } else {
        Write-Host $Text
        if ($Detail) { Write-Host $Detail }
    }
}

function Set-Version($Text) {
    if ($script:GuiMode) {
        $script:VersionLabel.Text = $Text
        if ($Text) {
            $script:VersionLabel.AccessibleName = "Latest version: $Text"
            $script:VersionLabel.AccessibleDescription = "Latest LakeSong version found by the updater: $Text"
        }
        Pump-Ui
    } elseif ($Text) {
        Write-Host $Text
    }
}

function Set-ProgressMarquee {
    $script:Marquee = $true
    if ($script:GuiMode) {
        $script:ProgressBar.Style = 'Marquee'
        $script:ProgressBar.AccessibleDescription = "$($script:FullStatusText). Progress is not measured for this step."
        Pump-Ui
    }
}

function Set-ProgressPercent($Percent, $Detail) {
    $script:Marquee = $false
    if ($script:GuiMode) {
        if ($Percent -lt 0) { $Percent = 0 }
        if ($Percent -gt 100) { $Percent = 100 }
        $script:ProgressBar.Style = 'Blocks'
        $script:ProgressBar.Value = $Percent
        if ($null -ne $Detail) { $script:DetailLabel.Text = $Detail }
        # Accessible value text and announcements only at
        # 0/25/50/75/100 milestones: no flooding, no focus theft.
        $Milestone = [int][Math]::Floor($Percent / 25) * 25
        if ($Percent -ge 100) { $Milestone = 100 }
        if ($Milestone -ne $script:LastAnnouncedMilestone) {
            $script:LastAnnouncedMilestone = $Milestone
            if ($Detail) {
                $script:ProgressBar.AccessibleDescription = $Detail
                $script:DetailLabel.AccessibleDescription = $Detail
            }
            if ($script:StatusLabel.Text -eq 'Downloading Updates') {
                Announce-Accessible "Download $Milestone percent complete." $false
            }
        }
        Pump-Ui
    }
}

function Show-TerminalState($Status, $Detail) {
    # Error/cancel end state: specific text, announced once as
    # important, focus moved to Close so keyboard and screen
    # reader users land on the only action.
    $script:Marquee = $false
    $script:FullStatusText = $Status
    $script:StatusLabel.Text = Get-DisplayStatusText $Status
    $script:StatusLabel.AccessibleName = "Update status: $Status"
    $script:StatusLabel.AccessibleDescription = $Detail
    $script:DetailLabel.Text = $Detail
    $script:DetailLabel.AccessibleDescription = $Detail
    $script:Form.AccessibleDescription = "LakeSong update progress window. Current status: $Status. $Detail"
    $script:ProgressBar.Style = 'Blocks'
    $script:ProgressBar.Value = 0
    if ($script:ErrorAccent) { $script:ErrorAccent.Visible = ($Status -eq 'Update failed') }
    $script:ProgressBar.AccessibleDescription = "$Status. No download is in progress."
    $script:CancelButton.Visible = $false
    $script:CloseButton.Visible = $true
    $script:Form.AcceptButton = $script:CloseButton
    $script:Form.CancelButton = $script:CloseButton
    [void]$script:CloseButton.Focus()
    $script:LastAnnouncedStatus = $Status
    Write-UpdaterLog "$Status $Detail"
    Announce-Accessible "$Status. $Detail" $true
    Pump-Ui
}

$script:DownloadStallTimeoutSeconds = 30
$script:DownloadMaxAttempts = 3

function Wait-DownloadTask($Task, $Deadline, $StallMessage, $CancelSource) {
    while (-not $Task.IsCompleted) {
        if ($script:CancelRequested) {
            if ($CancelSource) { try { $CancelSource.Cancel() } catch { } }
            throw 'Update cancelled by user.'
        }
        if ([DateTime]::UtcNow -ge $Deadline) {
            if ($CancelSource) { try { $CancelSource.Cancel() } catch { } }
            throw $StallMessage
        }
        Pump-Ui
        Start-Sleep -Milliseconds 25
    }
    if ($script:CancelRequested) { throw 'Update cancelled by user.' }
    if ($Task.IsFaulted) {
        $Inner = $Task.Exception.InnerException
        if ($Inner) { throw $Inner }
        throw $Task.Exception
    }
    if ($Task.IsCanceled) {
        if ([DateTime]::UtcNow -ge $Deadline) { throw $StallMessage }
        throw 'Update cancelled by user.'
    }
    return $Task.Result
}

function Wait-DownloadDelay($Seconds) {
    $Until = [DateTime]::UtcNow.AddSeconds($Seconds)
    while ([DateTime]::UtcNow -lt $Until) {
        if ($script:CancelRequested) { throw 'Update cancelled by user.' }
        Pump-Ui
        Start-Sleep -Milliseconds 50
    }
}

function Set-DownloadProgress($Label, $Downloaded, $Total, $ElapsedSeconds, $Attempt, $ShowProgress) {
    if (-not $ShowProgress) { Pump-Ui; return }
    $Culture = [System.Globalization.CultureInfo]::InvariantCulture
    $BytesText = ([int64]$Downloaded).ToString('N0', $Culture)
    $MbText = ($Downloaded / 1MB).ToString('0.0', $Culture)
    if ($Total -gt 0) {
        $PercentValue = [Math]::Min(100.0, ($Downloaded * 100.0 / $Total))
        $Percent = [int][Math]::Floor($PercentValue)
        $PercentText = $PercentValue.ToString('0.0', $Culture)
        $TotalMbText = ($Total / 1MB).ToString('0.0', $Culture)
        $Detail = "$Label`: $PercentText% - $BytesText bytes ($MbText MB) of $TotalMbText MB - ${ElapsedSeconds}s - attempt $Attempt of $script:DownloadMaxAttempts"
    } else {
        $Percent = 0
        $Detail = "$Label`: $BytesText bytes ($MbText MB) - ${ElapsedSeconds}s - attempt $Attempt of $script:DownloadMaxAttempts"
    }
    # Byte detail updates below 1 percent; accessible milestone
    # announcements remain sparse inside Set-ProgressPercent.
    $script:LastShownPercent = $Percent
    Set-ProgressPercent $Percent $Detail
}

function Copy-DownloadStream($InStream, $OutFile, $Total, $ExpectedSize, $ShowProgress, $Label, $Attempt, $CancelSource) {
    $OutStream = New-Object System.IO.FileStream($OutFile, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write, [System.IO.FileShare]::Read, 81920, [System.IO.FileOptions]::SequentialScan)
    try {
        $Buffer = New-Object byte[] 81920
        [int64]$Downloaded = 0
        $Started = [DateTime]::UtcNow
        $LastByteAt = $Started
        $LastProgressAt = [DateTime]::MinValue
        Set-DownloadProgress $Label 0 $Total 0 $Attempt $ShowProgress
        while ($true) {
            if ($script:CancelRequested) {
                if ($CancelSource) { try { $CancelSource.Cancel() } catch { } }
                throw 'Update cancelled by user.'
            }
            $Deadline = $LastByteAt.AddSeconds($script:DownloadStallTimeoutSeconds)
            $StallMessage = "$Label download stalled: no bytes received for $script:DownloadStallTimeoutSeconds seconds."
            if ($CancelSource) {
                $ReadTask = $InStream.ReadAsync($Buffer, 0, $Buffer.Length, $CancelSource.Token)
            } else {
                $ReadTask = $InStream.ReadAsync($Buffer, 0, $Buffer.Length)
            }
            $Read = Wait-DownloadTask $ReadTask $Deadline $StallMessage $CancelSource
            if ($Read -le 0) { break }
            $OutStream.Write($Buffer, 0, $Read)
            # Flush every chunk so the temporary file size visibly
            # grows instead of remaining at 0 bytes in Explorer.
            $OutStream.Flush()
            $Downloaded += $Read
            $LastByteAt = [DateTime]::UtcNow
            if (($LastByteAt - $LastProgressAt).TotalMilliseconds -ge 250) {
                $LastProgressAt = $LastByteAt
                $Elapsed = [int][Math]::Floor(($LastByteAt - $Started).TotalSeconds)
                Set-DownloadProgress $Label $Downloaded $Total $Elapsed $Attempt $ShowProgress
            } else {
                Pump-Ui
            }
        }
        $OutStream.Flush($true)
        $Elapsed = [int][Math]::Floor(([DateTime]::UtcNow - $Started).TotalSeconds)
        Set-DownloadProgress $Label $Downloaded $Total $Elapsed $Attempt $ShowProgress
        if ($ExpectedSize -gt 0 -and $Downloaded -ne [int64]$ExpectedSize) {
            throw "$Label download size mismatch: received $Downloaded bytes, expected $ExpectedSize bytes."
        }
        if ($Total -gt 0 -and $Downloaded -ne [int64]$Total) {
            throw "$Label download ended early: received $Downloaded of $Total bytes."
        }
        return $Downloaded
    } finally {
        $OutStream.Dispose()
    }
}

function Download-FileHttpClientOnce($Url, $OutFile, $ExpectedSize, $ShowProgress, $Label, $Attempt) {
    Add-Type -AssemblyName System.Net.Http
    $Handler = New-Object System.Net.Http.HttpClientHandler
    $Handler.AllowAutoRedirect = $true
    $Handler.MaxAutomaticRedirections = 10
    $Handler.AutomaticDecompression = [System.Net.DecompressionMethods]::None
    $Handler.UseProxy = $true
    $Client = New-Object System.Net.Http.HttpClient($Handler, $true)
    $Client.DefaultRequestHeaders.UserAgent.ParseAdd('LakeSong-Updater')
    $Client.DefaultRequestHeaders.Accept.ParseAdd('*/*')
    [void]$Client.DefaultRequestHeaders.TryAddWithoutValidation('Accept-Encoding', 'identity')
    $Client.DefaultRequestHeaders.CacheControl = New-Object System.Net.Http.Headers.CacheControlHeaderValue
    $Client.DefaultRequestHeaders.CacheControl.NoCache = $true
    # Stall deadlines below replace a long whole-download timeout.
    $Client.Timeout = [System.Threading.Timeout]::InfiniteTimeSpan
    $CancelSource = New-Object System.Threading.CancellationTokenSource
    $Response = $null
    $InStream = $null
    try {
        $Deadline = [DateTime]::UtcNow.AddSeconds($script:DownloadStallTimeoutSeconds)
        $StallMessage = "$Label download stalled: no response headers received for $script:DownloadStallTimeoutSeconds seconds."
        $Response = Wait-DownloadTask ($Client.GetAsync($Url, [System.Net.Http.HttpCompletionOption]::ResponseHeadersRead, $CancelSource.Token)) $Deadline $StallMessage $CancelSource
        $Response.EnsureSuccessStatusCode() | Out-Null
        $Total = $ExpectedSize
        if ($Response.Content.Headers.ContentLength) {
            $Total = [int64]$Response.Content.Headers.ContentLength
        }
        $Deadline = [DateTime]::UtcNow.AddSeconds($script:DownloadStallTimeoutSeconds)
        $InStream = Wait-DownloadTask ($Response.Content.ReadAsStreamAsync()) $Deadline "$Label download stalled before the response stream opened." $CancelSource
        [void](Copy-DownloadStream $InStream $OutFile $Total $ExpectedSize $ShowProgress $Label $Attempt $CancelSource)
    } finally {
        if ($InStream) { $InStream.Dispose() }
        if ($Response) { $Response.Dispose() }
        $CancelSource.Dispose()
        $Client.Dispose()
    }
}

function Download-FileHttpWebRequestOnce($Url, $OutFile, $ExpectedSize, $ShowProgress, $Label, $Attempt) {
    # Fallback transport for the final attempt. This still streams
    # to disk with the same stall/cancel/flush/progress behavior and
    # does not use a PowerShell web cmdlet, so no blue progress
    # bar can appear.
    $Request = [System.Net.HttpWebRequest]::Create($Url)
    $Request.Method = 'GET'
    $Request.AllowAutoRedirect = $true
    $Request.MaximumAutomaticRedirections = 10
    $Request.UserAgent = 'LakeSong-Updater'
    $Request.Accept = '*/*'
    $Request.Headers.Set('Accept-Encoding', 'identity')
    $Request.CachePolicy = New-Object System.Net.Cache.RequestCachePolicy([System.Net.Cache.RequestCacheLevel]::NoCacheNoStore)
    $Request.Timeout = $script:DownloadStallTimeoutSeconds * 1000
    $Request.ReadWriteTimeout = $script:DownloadStallTimeoutSeconds * 1000
    $Request.KeepAlive = $false
    $CancelSource = New-Object System.Threading.CancellationTokenSource
    $Response = $null
    $InStream = $null
    $Completed = $false
    try {
        $Async = $Request.BeginGetResponse($null, $null)
        $Deadline = [DateTime]::UtcNow.AddSeconds($script:DownloadStallTimeoutSeconds)
        while (-not $Async.IsCompleted) {
            if ($script:CancelRequested) {
                try { $CancelSource.Cancel() } catch { }
                try { $Request.Abort() } catch { }
                throw 'Update cancelled by user.'
            }
            if ([DateTime]::UtcNow -ge $Deadline) {
                try { $Request.Abort() } catch { }
                throw "$Label download stalled: no response headers received for $script:DownloadStallTimeoutSeconds seconds."
            }
            Pump-Ui
            Start-Sleep -Milliseconds 25
        }
        $Response = $Request.EndGetResponse($Async)
        if ([int]$Response.StatusCode -lt 200 -or [int]$Response.StatusCode -ge 300) {
            throw "$Label download failed with HTTP $([int]$Response.StatusCode)."
        }
        $Total = $ExpectedSize
        if ($Response.ContentLength -gt 0) { $Total = [int64]$Response.ContentLength }
        $InStream = $Response.GetResponseStream()
        [void](Copy-DownloadStream $InStream $OutFile $Total $ExpectedSize $ShowProgress $Label $Attempt $CancelSource)
        $Completed = $true
    } finally {
        if (-not $Completed) { try { $Request.Abort() } catch { } }
        if ($InStream) { $InStream.Dispose() }
        if ($Response) { $Response.Dispose() }
        $CancelSource.Dispose()
    }
}

function Assert-DownloadedFile($Path, $ExpectedSize, $Label) {
    if (-not (Test-Path -LiteralPath $Path)) {
        throw "$Label download did not produce file: $Path. Nothing was replaced."
    }
    $Item = Get-Item -LiteralPath $Path
    if ($Item.Length -le 0) {
        throw "$Label download produced an empty file: $Path. Nothing was replaced."
    }
    if ($ExpectedSize -gt 0 -and $Item.Length -ne [int64]$ExpectedSize) {
        throw "$Label download size mismatch: received $($Item.Length) bytes, expected $ExpectedSize bytes. Nothing was replaced."
    }
}
function Download-File($Url, $OutFile, $ExpectedSize, $ShowProgress, $Label, $StatusText) {
    # Transaction: download to attempt-unique file -> verify ->
    # commit by move to explicit destination -> verify destination.
    # No return value: callers must not receive pipeline pollution.
    if (-not $Label) { $Label = Split-Path -Leaf $OutFile }
    if (-not $StatusText) { $StatusText = 'Downloading Updates' }
    $LastError = $null
    for ($Attempt = 1; $Attempt -le $script:DownloadMaxAttempts; $Attempt++) {
        if ($script:CancelRequested) { throw 'Update cancelled by user.' }
        $AttemptFile = "$OutFile.attempt$Attempt-" + [Guid]::NewGuid().ToString('N').Substring(0, 8)
        if ($ShowProgress) {
            $script:LastAnnouncedMilestone = -1
            $script:LastShownPercent = -1
            Set-DownloadProgress $Label 0 $ExpectedSize 0 $Attempt $true
        }
        try {
            if ($Attempt -lt $script:DownloadMaxAttempts) {
                Download-FileHttpClientOnce $Url $AttemptFile $ExpectedSize $ShowProgress $Label $Attempt
            } else {
                Download-FileHttpWebRequestOnce $Url $AttemptFile $ExpectedSize $ShowProgress $Label $Attempt
            }
            Assert-DownloadedFile $AttemptFile $ExpectedSize $Label
            if (Test-Path -LiteralPath $OutFile) { Remove-Item -LiteralPath $OutFile -Force }
            Move-Item -LiteralPath $AttemptFile -Destination $OutFile
            Assert-DownloadedFile $OutFile $ExpectedSize $Label
            return
        } catch {
            if (Test-Path -LiteralPath $AttemptFile) { Remove-Item -LiteralPath $AttemptFile -Force -ErrorAction SilentlyContinue }
            if ($script:CancelRequested -or $_.Exception.Message -eq 'Update cancelled by user.') {
                throw 'Update cancelled by user.'
            }
            $LastError = $_.Exception.Message
            if ($Attempt -ge $script:DownloadMaxAttempts) { break }
            $Delay = if ($Attempt -eq 1) { 2 } else { 5 }
            $RetryDetail = "$Label download stalled or failed. Retrying attempt $($Attempt + 1) of $script:DownloadMaxAttempts in $Delay seconds. Last error: $LastError"
            Set-Status $StatusText $RetryDetail $true
            if ($ShowProgress) { Set-DownloadProgress $Label 0 $ExpectedSize 0 ($Attempt + 1) $true }
            Wait-DownloadDelay $Delay
            Set-Status $StatusText "$Label download retry attempt $($Attempt + 1) of $script:DownloadMaxAttempts started." $true
        }
    }
    throw "$Label download failed after $script:DownloadMaxAttempts attempts. Last error: $LastError Nothing was replaced."
}
function Read-UpdateManifest($Path) {
    Assert-DownloadedFile $Path 0 'Update information'
    try {
        $Manifest = Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json
    } catch {
        throw "Update information could not be read: $($_.Exception.Message) Nothing was changed."
    } finally {
        if (Test-Path -LiteralPath $Path) { Remove-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue }
    }
    if (-not $Manifest.version -or -not $Manifest.sha256) {
        throw 'The update information was incomplete. Nothing was changed.'
    }
    return $Manifest
}
function Remove-StagedUpdater {
    # Only this run's temp/staging. Fixed .new files may belong to a
    # swap helper or game installer and are never deleted here.
    foreach ($Path in @($TempUpdaterZip)) {
        if (Test-Path $Path) { Remove-Item $Path -Force -ErrorAction SilentlyContinue }
    }
    if (Test-Path $UpdaterStagingDir) {
        Remove-Item $UpdaterStagingDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Stage-UpdaterSelfUpdate {
    # Non-fatal by design: any failure here leaves the current updater
    # files untouched and the game update still proceeds.
    try {
        Set-Status 'Checking for Updates' 'Checking for updater self-update.'
        Set-ProgressMarquee
        $script:UpdaterStagingDir = New-UniqueStagingDirectory 'LakeSong-Updater-staging'
        Download-File $UpdaterZipUrl $TempUpdaterZip 0 $false 'Updater package' 'Checking for Updates'
        Expand-Archive -Path $TempUpdaterZip -DestinationPath $UpdaterStagingDir -Force

        $Staged = @{}
        foreach ($Name in @('LakeSong-Updater.bat', 'LakeSong-Updater.ps1', 'LakeSong-Updater.vbs')) {
            $Found = Get-ChildItem -Path $UpdaterStagingDir -Recurse -Filter $Name | Select-Object -First 1
            if (-not $Found -or $Found.Length -eq 0) {
                throw "downloaded updater package has no $Name"
            }
            $Staged[$Name] = $Found
        }
        if ((Get-Content -Path $Staged['LakeSong-Updater.bat'].FullName -Raw) -notmatch 'LakeSong-Updater\.ps1') {
            throw 'downloaded LakeSong-Updater.bat did not look like the LakeSong updater'
        }
        if ((Get-Content -Path $Staged['LakeSong-Updater.ps1'].FullName -Raw) -notmatch 'LakeSong Updater') {
            throw 'downloaded LakeSong-Updater.ps1 did not look like the LakeSong updater'
        }
        if ((Get-Content -Path $Staged['LakeSong-Updater.vbs'].FullName -Raw) -notmatch 'LakeSong-Updater\.ps1') {
            throw 'downloaded LakeSong-Updater.vbs did not look like the LakeSong updater'
        }

        $Pairs = @(
            @($Staged['LakeSong-Updater.bat'].FullName, $BatPath, $BatNewPath),
            @($Staged['LakeSong-Updater.ps1'].FullName, $Ps1Path, $Ps1NewPath),
            @($Staged['LakeSong-Updater.vbs'].FullName, $VbsPath, $VbsNewPath)
        )
        $AllSame = $true
        foreach ($Pair in $Pairs) {
            $Same = (Test-Path $Pair[1]) -and
                ((Get-FileHash -Path $Pair[0] -Algorithm SHA256).Hash -eq
                 (Get-FileHash -Path $Pair[1] -Algorithm SHA256).Hash)
            if (-not $Same) { $AllSame = $false }
        }
        if ($AllSame) { return }

        foreach ($Pair in $Pairs) {
            if (Test-Path -LiteralPath $Pair[2]) {
                $ExistingHash = (Get-FileHash -LiteralPath $Pair[2] -Algorithm SHA256).Hash
                $WantedHash = (Get-FileHash -LiteralPath $Pair[0] -Algorithm SHA256).Hash
                if ($ExistingHash -eq $WantedHash) { continue }
                throw "staged updater file already exists with different content: $(Split-Path -Leaf $Pair[2]); current updater left untouched"
            }
            $UniqueNew = "$($Pair[2])-$script:RunId-" + [Guid]::NewGuid().ToString('N').Substring(0, 8)
            try {
                Copy-Item -LiteralPath $Pair[0] -Destination $UniqueNew
                Move-Item -LiteralPath $UniqueNew -Destination $Pair[2]
            } finally {
                if (Test-Path -LiteralPath $UniqueNew) { Remove-Item -LiteralPath $UniqueNew -Force -ErrorAction SilentlyContinue }
            }
            if ((Get-Item $Pair[2]).Length -eq 0) { throw 'staged updater files were empty' }
        }
    }
    catch {
        if ($script:CancelRequested) { throw }
        Remove-StagedUpdater
        Set-Status 'Checking for Updates' "Updater self-update failed; current updater left untouched. $($_.Exception.Message)" $true
    }
    finally {
        if (Test-Path $TempUpdaterZip) { Remove-Item $TempUpdaterZip -Force -ErrorAction SilentlyContinue }
        if (Test-Path $UpdaterStagingDir) {
            Remove-Item $UpdaterStagingDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

function Start-SelfUpdateHelper {
    # Swap staged .new updater files after this process exits. The
    # helper acquires the same folder-scoped mutex first, so it can
    # never race a newly launched updater. It moves the current
    # file to a unique dated rollback name and moves .new into
    # place without overwriting; failure leaves .new for retry.
    $Pairs = @(@($BatNewPath, $BatPath), @($Ps1NewPath, $Ps1Path), @($VbsNewPath, $VbsPath))
    $Pending = @($Pairs | Where-Object { Test-Path $_[0] })
    if ($Pending.Count -eq 0) { return }
    $Lines = @(
        "`$mutex = New-Object System.Threading.Mutex(`$false, 'Local\LakeSongUpdater-$script:UpdaterScopeId')",
        "`$held = `$false",
        "try { `$held = `$mutex.WaitOne(600000) } catch [System.Threading.AbandonedMutexException] { `$held = `$true }",
        "if (-not `$held) { exit 0 }",
        "try {"
    )
    foreach ($Pair in $Pending) {
        $From = $Pair[0].Replace("'", "''")
        $To = $Pair[1].Replace("'", "''")
        $Lines += "  if (Test-Path -LiteralPath '$From') {"
        $Lines += "    `$backup = `$null"
        $Lines += "    if (Test-Path -LiteralPath '$To') { `$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'; `$backup = '$To.old-' + `$stamp + '-' + [Guid]::NewGuid().ToString('N').Substring(0,6); Move-Item -LiteralPath '$To' -Destination `$backup }"
        $Lines += "    try { Move-Item -LiteralPath '$From' -Destination '$To' } catch { if (`$backup -and (Test-Path -LiteralPath `$backup) -and -not (Test-Path -LiteralPath '$To')) { Move-Item -LiteralPath `$backup -Destination '$To' } }"
        $Lines += "  }"
    }
    $Lines += "} finally { try { `$mutex.ReleaseMutex() } catch { }; `$mutex.Dispose() }"
    $Encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($Lines -join "`r`n"))
    $Conhost = Join-Path $env:SystemRoot 'System32\conhost.exe'
    $Build = 0
    try { $Build = [int][Environment]::OSVersion.Version.Build } catch { }
    if ($Build -ge 22000 -and (Test-Path -LiteralPath $Conhost)) {
        Start-Process $Conhost -ArgumentList @('--headless', 'powershell', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-EncodedCommand', $Encoded)
    } else {
        Start-Process powershell -WindowStyle Hidden -ArgumentList @(
            '-NoProfile', '-ExecutionPolicy', 'Bypass', '-EncodedCommand', $Encoded
        )
    }
}

function Test-GodotSourceInstalled {
    return (Test-Path (Join-Path $GodotFolder 'project.godot')) -and (Test-Path (Join-Path $GodotFolder 'scenes')) -and (Test-Path (Join-Path $GodotFolder 'scripts'))
}
function Get-UpdaterSettings {
    $Result = [ordered]@{ do_not_mention_godot_files = $false; previous_version = ''; installed_version = ''; backup_retention = '' }
    try {
        if (Test-Path $UpdaterSettingsPath) {
            $Data = Get-Content -Path $UpdaterSettingsPath -Raw | ConvertFrom-Json
            foreach ($Prop in $Data.PSObject.Properties) { $Result[$Prop.Name] = $Prop.Value }
            $Result.do_not_mention_godot_files = [bool]$Data.do_not_mention_godot_files
            if ($Data.previous_version) { $Result.previous_version = ([string]$Data.previous_version).Trim().TrimStart('v') } else { $Result.previous_version = '' }
            if ($Data.installed_version) { $Result.installed_version = ([string]$Data.installed_version).Trim().TrimStart('v') } else { $Result.installed_version = '' }
            $Retention = ([string]$Data.backup_retention).Trim().ToLower()
            if ($Retention -in @('1', '3', 'manual')) { $Result.backup_retention = $Retention } else { $Result.backup_retention = '' }
        }
    } catch { Write-UpdaterLog "Updater settings read failed: $($_.Exception.Message)" }
    return $Result
}
function Save-UpdaterSettings($DoNotMention, $PreviousVersion, $InstalledVersion, $BackupRetention) {
    try {
        $Current = Get-UpdaterSettings
        if ($null -ne $DoNotMention) { $Current.do_not_mention_godot_files = [bool]$DoNotMention }
        if ($PreviousVersion) { $Current.previous_version = ([string]$PreviousVersion).Trim().TrimStart('v') }
        if ($InstalledVersion) { $Current.installed_version = ([string]$InstalledVersion).Trim().TrimStart('v') }
        if ($null -ne $BackupRetention) {
            $Retention = ([string]$BackupRetention).Trim().ToLower()
            if ($Retention -in @('1', '3', 'manual')) { $Current.backup_retention = $Retention }
            elseif ($Retention -eq '') { $Current.backup_retention = '' }
        }
        Write-TextAtomically $UpdaterSettingsPath (($Current | ConvertTo-Json -Depth 6) + "`r`n") 'UTF8'
    } catch { Write-UpdaterLog "Updater settings save failed: $($_.Exception.Message)" }
}
function Get-VersionFromJsonFile($Path, $Field) {
    try {
        if (Test-Path $Path) {
            $Data = Get-Content -Path $Path -Raw | ConvertFrom-Json
            $Value = $Data.$Field
            if ($Value -and ([string]$Value).Trim().TrimStart('v') -match '^\d+\.\d+\.\d+$') {
                return ([string]$Value).Trim().TrimStart('v')
            }
        }
    } catch { }
    return ''
}
function Get-InstalledVersionBeforeUpdate {
    # Previous-version handoff must not depend on one manifest that
    # older updaters may not have written. Check, in order: prior
    # updater manifest, updater settings, previous-version record,
    # Godot user settings, installed Godot source manifest/version.
    $Candidates = @()
    $Candidates += Get-VersionFromJsonFile $VersionPath 'version'
    $Settings = Get-UpdaterSettings
    if ($Settings.installed_version) { $Candidates += $Settings.installed_version }
    try {
        if (Test-Path $PreviousVersionPath) {
            $Recorded = (Get-Content -Path $PreviousVersionPath -Raw).Trim().TrimStart('v')
            if ($Recorded -match '^\d+\.\d+\.\d+$') { $Candidates += $Recorded }
        }
    } catch { }
    foreach ($Base in @($env:APPDATA, $env:LOCALAPPDATA)) {
        if ($Base) {
            $Cfg = Join-Path $Base 'Godot\app_userdata\LakeSong\lakesong_settings.cfg'
            try {
                if (Test-Path $Cfg) {
                    $Text = Get-Content -Path $Cfg -Raw
                    if ($Text -match 'last_launched_version\s*=\s*"?v?(\d+\.\d+\.\d+)"?') { $Candidates += $Matches[1] }
                    elseif ($Text -match 'previous_version\s*=\s*"?v?(\d+\.\d+\.\d+)"?') { $Candidates += $Matches[1] }
                }
            } catch { }
        }
    }
    $Candidates += Get-VersionFromJsonFile (Join-Path $GodotFolder 'updater\lakesong-version.json') 'version'
    try {
        $VersionInfo = Join-Path $GodotFolder 'scripts\systems\version_info.gd'
        if (Test-Path $VersionInfo) {
            $Text = Get-Content -Path $VersionInfo -Raw
            if ($Text -match 'const VERSION := "(\d+\.\d+\.\d+)"') { $Candidates += $Matches[1] }
        }
    } catch { }
    foreach ($Candidate in $Candidates) {
        if ($Candidate -and $Candidate -match '^\d+\.\d+\.\d+$') { return $Candidate }
    }
    return ''
}
function Get-RecordedPreviousVersion($ExcludeVersion) {
    # Meaningful previous version is distinct from installed/current.
    # Prefer updater settings, then previous-version record, then
    # Godot user settings previous_version. Never use last_launched
    # here: on an already-current launch that equals current and
    # would erase the version the player updated from.
    $Exclude = ([string]$ExcludeVersion).Trim().TrimStart('v')
    $Candidates = @()
    $Settings = Get-UpdaterSettings
    if ($Settings.previous_version) { $Candidates += $Settings.previous_version }
    try {
        if (Test-Path $PreviousVersionPath) {
            $Recorded = (Get-Content -Path $PreviousVersionPath -Raw).Trim().TrimStart('v')
            if ($Recorded -match '^\d+\.\d+\.\d+$') { $Candidates += $Recorded }
        }
    } catch { }
    foreach ($Base in @($env:APPDATA, $env:LOCALAPPDATA)) {
        if ($Base) {
            $Cfg = Join-Path $Base 'Godot\app_userdata\LakeSong\lakesong_settings.cfg'
            try {
                if (Test-Path $Cfg) {
                    $Text = Get-Content -Path $Cfg -Raw
                    if ($Text -match 'previous_version\s*=\s*"?v?(\d+\.\d+\.\d+)"?') { $Candidates += $Matches[1] }
                }
            } catch { }
        }
    }
    foreach ($Candidate in $Candidates) {
        if ($Candidate -and $Candidate -match '^\d+\.\d+\.\d+$' -and $Candidate -ne $Exclude) { return $Candidate }
    }
    return ''
}
function Save-PreviousVersionRecord($PriorVersion, $LatestVersion) {
    # Before replacement: record only where the update came from.
    # installed_version must not claim the new version until the
    # exe replacement and manifest write are both verified. On an
    # already-current check, preserve the meaningful recorded
    # previous version instead of overwriting it with current.
    $Latest = ([string]$LatestVersion).Trim().TrimStart('v')
    Write-StageLog 'previous-version-record' 'before' $PreviousVersionPath $null
    if ($PriorVersion -and $PriorVersion -ne $Latest) {
        try { Write-TextAtomically $PreviousVersionPath ($PriorVersion + "`r`n") 'ASCII' } catch { Write-StageLog 'previous-version-record' 'record-save-failed' $PreviousVersionPath $_ }
        Save-UpdaterSettings $null $PriorVersion $null
        Write-UpdaterLog "Previous version record saved. Previous=$PriorVersion PendingInstalled=$Latest"
    } else {
        $Preserved = Get-RecordedPreviousVersion $Latest
        if ($Preserved) {
            try { Write-TextAtomically $PreviousVersionPath ($Preserved + "`r`n") 'ASCII' } catch { Write-StageLog 'previous-version-record' 'record-save-failed' $PreviousVersionPath $_ }
            Save-UpdaterSettings $null $Preserved $null
            Write-UpdaterLog "Previous version record preserved. Previous=$Preserved Installed=$Latest"
        } else {
            Write-UpdaterLog "Previous version record unchanged. Previous=unknown Installed=$Latest"
        }
    }
    Write-StageLog 'previous-version-record' 'after' $PreviousVersionPath $null
}
function Save-InstalledVersionHandoff($PriorVersion, $LatestVersion) {
    # After verified replacement + manifest, or after an
    # already-current hash/manifest check. Previous remains the
    # version updated from, never the current version.
    $Latest = ([string]$LatestVersion).Trim().TrimStart('v')
    Write-StageLog 'installed-version-handoff' 'before' $UpdaterSettingsPath $null
    if ($PriorVersion -and $PriorVersion -ne $Latest) {
        Save-UpdaterSettings $null $PriorVersion $Latest
        Write-UpdaterLog "Previous version handoff saved. Previous=$PriorVersion Installed=$Latest"
    } else {
        $Preserved = Get-RecordedPreviousVersion $Latest
        if ($Preserved) {
            Save-UpdaterSettings $null $Preserved $Latest
            Write-UpdaterLog "Installed version handoff saved. Installed=$Latest PreviousPreserved=$Preserved"
        } else {
            Save-UpdaterSettings $null $null $Latest
            Write-UpdaterLog "Installed version handoff saved. Installed=$Latest PreviousPreserved=unknown"
        }
    }
    Write-StageLog 'installed-version-handoff' 'after' $UpdaterSettingsPath $null
}
function Resolve-BackupRetentionPrompt {
    # First-update choice, before Godot-files prompt and before any
    # checking/download/replacement. Defer/Escape/X saves nothing,
    # deletes nothing, allows this update, and asks again next time.
    $Settings = Get-UpdaterSettings
    $script:BackupRetention = [string]$Settings.backup_retention
    if ($script:BackupRetention -and -not $ChooseBackupRetention) {
        $script:BackupRetentionAnswered = $true
        return
    }
    if ($CheckOnly) {
        $script:BackupRetention = ''
        Write-UpdaterLog 'Backup retention choice deferred in CheckOnly mode; nothing deleted.'
        return
    }
    $Question = 'How many update backups should LakeSong keep?'
    $Detail = "Each game backup is about 110 MB. This choice applies to game backups and LakeSong-Godot editing-file backups. Older backups are removed only after a successful verified update, or a successful already-current check with current Godot files. No update runs until this prompt is answered. Deferring saves no choice, deletes nothing, and asks again during the next update."
    if (-not $script:GuiMode) {
        if ([Console]::IsInputRedirected) {
            $script:BackupRetention = ''
            Write-Host 'Backup retention choice deferred because console input is not interactive. Nothing will be deleted.'
            Write-UpdaterLog 'Backup retention choice deferred: noninteractive console; nothing deleted.'
            return
        }
        Write-Host $Question
        Write-Host $Detail
        Write-Host '1. Keep latest 1 backup each.'
        Write-Host '2. Keep latest 3 backups each.'
        Write-Host '3. Keep backups until manual deletion.'
        Write-Host 'Press Enter to defer and decide during the next update.'
        $Answer = (Read-Host 'Backup retention choice').Trim()
        $Choice = ''
        if ($Answer -eq '1') { $Choice = '1' }
        elseif ($Answer -eq '2') { $Choice = '3' }
        elseif ($Answer -eq '3') { $Choice = 'manual' }
        if ($Choice) {
            $script:BackupRetention = $Choice
            $script:BackupRetentionAnswered = $true
            Save-UpdaterSettings $null $null $null $Choice
            Write-Host "Backup retention saved: $Choice."
            Write-UpdaterLog "Backup retention choice saved. Retention=$Choice"
        } else {
            $script:BackupRetention = ''
            Write-Host 'Backup retention choice deferred. Nothing will be deleted.'
            Write-UpdaterLog 'Backup retention choice deferred in console; nothing deleted.'
        }
        return
    }
    $Prompt = New-Object LakeSongUpdaterForm
    $Prompt.Text = 'LakeSong backup retention'
    $Prompt.AccessibleName = 'LakeSong backup retention prompt'
    $Prompt.AccessibleDescription = "$Question $Detail"
    $Prompt.AutoScaleDimensions = New-Object System.Drawing.SizeF(96, 96)
    $Prompt.AutoScaleMode = 'Dpi'
    $Prompt.ClientSize = New-Object System.Drawing.Size(560, 420)
    $Prompt.MinimumSize = New-Object System.Drawing.Size(460, 360)
    $Prompt.MaximumSize = New-Object System.Drawing.Size(760, 560)
    $Prompt.StartPosition = 'Manual'
    $Prompt.WindowState = 'Normal'
    $Prompt.Visible = $false
    $Prompt.BackColor = [System.Drawing.Color]::FromArgb(192,192,192)
    $Prompt.Font = New-Object System.Drawing.Font('Tahoma', 11)
    $Prompt.MinimizeBox = $true
    $Prompt.MaximizeBox = $true
    $Prompt.ShowInTaskbar = $true
    $Layout = New-Object System.Windows.Forms.TableLayoutPanel
    $Layout.Dock = 'Fill'
    $Layout.Margin = New-Object System.Windows.Forms.Padding(0)
    $Layout.Padding = New-Object System.Windows.Forms.Padding(18, 18, 18, 16)
    $Layout.ColumnCount = 1
    $Layout.RowCount = 5
    [void]$Layout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Percent', 100)))
    foreach ($RowPercent in @(48, 13, 13, 13, 13)) {
        [void]$Layout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Percent', $RowPercent)))
    }
    $Layout.BackColor = $Prompt.BackColor
    $Layout.TabStop = $false
    $Layout.AccessibleName = 'Backup retention prompt layout'
    $Prompt.Controls.Add($Layout)
    $Label = New-Object System.Windows.Forms.Label
    $Label.Text = "$Question`r`n`r`n$Detail"
    $Label.AccessibleName = 'Backup retention question'
    $Label.AccessibleDescription = $Label.Text
    $Label.Dock = 'Fill'
    $Label.AutoSize = $false
    $Label.Margin = New-Object System.Windows.Forms.Padding(0, 0, 0, 8)
    $Label.Padding = New-Object System.Windows.Forms.Padding(10)
    $Label.BorderStyle = 'Fixed3D'
    $Label.TextAlign = 'TopLeft'
    $Label.UseCompatibleTextRendering = $false
    $Layout.Controls.Add($Label, 0, 0)
    $Choices = @(
        @('Keep latest &1 backup each.', 'Keep latest 1 backup each.', 'Keep the newest game backup and newest LakeSong-Godot backup. Remove older exact LakeSong backups after a successful verified update.', '1'),
        @('Keep latest &3 backups each.', 'Keep latest 3 backups each.', 'Keep the newest three game backups and newest three LakeSong-Godot backups. Remove older exact LakeSong backups after a successful verified update.', '3'),
        @('Keep backups until &manual deletion.', 'Keep backups until manual deletion.', 'Keep every game backup and LakeSong-Godot backup until manual deletion. Storage use can grow by about 110 MB per game update.', 'manual'),
        @('&Defer this choice.', 'Defer this choice.', 'Save no choice, delete nothing, continue this update, and ask again during the next update. Escape or closing this prompt also defers.', '')
    )
    $Buttons = @()
    for ($Index = 0; $Index -lt $Choices.Count; $Index++) {
        $ChoiceData = $Choices[$Index]
        $Button = New-Object System.Windows.Forms.Button
        $Button.Text = $ChoiceData[0]
        $Button.AccessibleName = $ChoiceData[1]
        $Button.AccessibleDescription = $ChoiceData[2]
        $Button.Dock = 'Fill'
        $Button.Margin = New-Object System.Windows.Forms.Padding(0, 4, 0, 4)
        $Button.TabIndex = $Index
        $Button.Tag = $ChoiceData[3]
        $Button.Add_Click({
            $Chosen = [string]$this.Tag
            if ($Chosen) {
                $script:BackupRetention = $Chosen
                $script:BackupRetentionAnswered = $true
                Save-UpdaterSettings $null $null $null $Chosen
                Write-UpdaterLog "Backup retention choice saved. Retention=$Chosen"
            } else {
                $script:BackupRetention = ''
                Write-UpdaterLog 'Backup retention choice deferred; nothing deleted.'
            }
            $Prompt.Close()
        })
        $Layout.Controls.Add($Button, 0, $Index + 1)
        $Buttons += $Button
    }
    $Prompt.CancelButton = $Buttons[3]
    $Prompt.Add_FormClosing({
        if (-not $script:BackupRetentionAnswered -and $script:BackupRetention -eq '') {
            Write-UpdaterLog 'Backup retention prompt closed or Escape pressed; choice deferred, nothing deleted.'
        }
    })
    $script:RetentionPromptMinimized = $false
    $Prompt.Add_Resize({
        $Prompt.Invalidate($true)
        if ($Prompt.WindowState -eq 'Minimized') { $script:RetentionPromptMinimized = $true; return }
        if ($script:RetentionPromptMinimized) {
            $script:RetentionPromptMinimized = $false
            Show-FormNormalForeground $Prompt
            [void]$Buttons[0].Focus()
            Announce-Accessible $Question $false
        }
    })
    $Prompt.Add_Shown({ Show-FormNormalForeground $Prompt; [void]$Buttons[0].Focus(); Announce-Accessible $Question $true })
    [void]$Prompt.ShowDialog()
}
function Get-ItemParentPath($Item) {
    # DirectoryInfo.DirectoryName is empty; directories expose the
    # parent through .Parent. Using DirectoryName for both made
    # every Godot-source backup directory fail the safety check,
    # so game backups pruned and Godot backups accumulated.
    if ($Item.PSIsContainer) {
        if ($null -eq $Item.Parent) { return '' }
        return $Item.Parent.FullName
    }
    return $Item.DirectoryName
}
function Test-SafeBackupItem($Item, $Pattern, $WantDirectory) {
    try {
        if ($Item.Name -notmatch $Pattern) { return $false }
        if ([bool]$Item.PSIsContainer -ne [bool]$WantDirectory) { return $false }
        if ($Item.Attributes -band [IO.FileAttributes]::ReparsePoint) { return $false }
        $ParentPath = Get-ItemParentPath $Item
        if (-not $ParentPath) { return $false }
        $Parent = [IO.Path]::GetFullPath($ParentPath).TrimEnd('\')
        $ExpectedParent = [IO.Path]::GetFullPath($Folder).TrimEnd('\')
        return $Parent -eq $ExpectedParent
    } catch { return $false }
}
function Remove-SafeBackupItem($Item, $Pattern, $WantDirectory) {
    # Re-verify immediately before deletion. Nested reparse points
    # stop recursive deletion; read-only attributes inside an exact
    # verified backup are cleared so retention cannot silently fail.
    if (-not (Test-SafeBackupItem $Item $Pattern $WantDirectory)) {
        throw "refused unsafe backup path $($Item.FullName)"
    }
    if ($Item.PSIsContainer) {
        $Descendants = @(Get-ChildItem -LiteralPath $Item.FullName -Force -Recurse)
        foreach ($Child in $Descendants) {
            if ($Child.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                throw "refused backup containing reparse point $($Child.FullName)"
            }
        }
        foreach ($Child in @($Descendants | Sort-Object { $_.FullName.Length } -Descending)) {
            if ($Child.Attributes -band [IO.FileAttributes]::ReadOnly) {
                [IO.File]::SetAttributes($Child.FullName, ($Child.Attributes -band (-bnot [IO.FileAttributes]::ReadOnly)))
            }
        }
    }
    if ($Item.Attributes -band [IO.FileAttributes]::ReadOnly) {
        [IO.File]::SetAttributes($Item.FullName, ($Item.Attributes -band (-bnot [IO.FileAttributes]::ReadOnly)))
    }
    if ($Item.PSIsContainer) { Remove-Item -LiteralPath $Item.FullName -Recurse -Force }
    else { Remove-Item -LiteralPath $Item.FullName -Force }
}
function Invoke-UpdaterRollbackPrune {
    # Bounded storage independent of game/Godot backup choice:
    # embedded installer and self-update helper can each create a
    # dated .old rollback. Keep latest one per updater file after
    # a successful update or already-current check. Exact names
    # beside LakeSong.exe only; current files never match.
    foreach ($Name in @('LakeSong-Updater.bat', 'LakeSong-Updater.ps1', 'LakeSong-Updater.vbs')) {
        try {
            $Pattern = '^' + [Regex]::Escape($Name) + '\.old-\d{8}-\d{6}(-[0-9a-f]{6,12})?$'
            $Items = @(Get-ChildItem -LiteralPath $Folder -Force | Where-Object {
                Test-SafeBackupItem $_ $Pattern $false
            } | Sort-Object @{Expression = 'Name'; Descending = $true}, @{Expression = 'LastWriteTime'; Descending = $true})
            $Removed = 0
            foreach ($Item in @($Items | Select-Object -Skip 1)) {
                try {
                    Remove-SafeBackupItem $Item $Pattern $false
                    $Removed++
                    Write-UpdaterLog "Updater rollback retention removed old file: $($Item.Name)"
                } catch { Write-UpdaterLog "Updater rollback retention could not remove $($Item.Name): $($_.Exception.Message)" }
            }
            Write-UpdaterLog "Updater rollback retention checked. File=$Name Found=$($Items.Count) Kept=$([Math]::Min(1, $Items.Count)) Removed=$Removed"
        } catch { Write-UpdaterLog "Updater rollback retention check failed for ${Name}: $($_.Exception.Message)" }
    }
}
function Get-BackupRetentionGroups {
    return @(
        @('game', '^LakeSong-backup-\d{4}-\d{2}-\d{2}-\d{6}(-[0-9a-f]{6,12})?\.exe$', $false),
        @('godot-source', '^LakeSong-Godot-backup-\d{4}-\d{2}-\d{2}-\d{6}(-[0-9a-f]{6,12})?$', $true)
    )
}
function Test-BackupRetentionEligible {
    # Prune only after success that proves installed state:
    # verified game update (Godot source current, repaired, or not
    # installed by player choice), or already-current game with
    # current/repaired Godot source. Cancellation/failure/defer/
    # manual are handled by caller/retention checks and never prune.
    if ($script:CancelRequested) { return $false }
    if ($script:GameUpdateOutcome -eq 'updated' -and $script:GodotSourceOutcome -in @('current', 'installed', 'not-installed')) { return $true }
    if ($script:GameUpdateOutcome -eq 'already-current' -and $script:GodotSourceOutcome -in @('current', 'installed')) { return $true }
    return $false
}
function Invoke-BackupRetentionPrune {
    # Exact dated names beside LakeSong.exe; current LakeSong-Godot,
    # settings, saves, personal files, testing folders, and
    # candidate executables never match. Found/kept/removed are
    # logged for each group even when pruning is skipped.
    $Eligible = Test-BackupRetentionEligible
    $Reason = "GameOutcome=$script:GameUpdateOutcome GodotSourceOutcome=$script:GodotSourceOutcome BackupCreated=$script:BackupCreated"
    if ($Eligible -or $script:GodotSourceOutcome -eq 'not-installed') {
        Invoke-UpdaterRollbackPrune
    } else {
        Write-UpdaterLog "Updater rollback retention prune skipped. $Reason"
    }
    $Retention = [string]$script:BackupRetention
    $CanDelete = $Eligible -and $Retention -in @('1', '3')
    if (-not $Eligible) {
        Write-UpdaterLog "Backup retention prune skipped: successful verified update or already-current check with current Godot source required. $Reason Retention=$Retention"
    } elseif ($Retention -notin @('1', '3')) {
        Write-UpdaterLog "Backup retention prune skipped. Retention=$Retention $Reason"
    } else {
        Write-UpdaterLog "Backup retention prune eligible. Retention=$Retention $Reason"
    }
    $Keep = 0
    if ($CanDelete) { $Keep = [int]$Retention }
    foreach ($Group in @(Get-BackupRetentionGroups)) {
        try {
            $Items = @(Get-ChildItem -LiteralPath $Folder -Force | Where-Object {
                Test-SafeBackupItem $_ $Group[1] $Group[2]
            } | Sort-Object @{Expression = 'Name'; Descending = $true}, @{Expression = 'LastWriteTime'; Descending = $true})
            $Removed = 0
            if ($CanDelete) {
                foreach ($Item in @($Items | Select-Object -Skip $Keep)) {
                    try {
                        Remove-SafeBackupItem $Item $Group[1] $Group[2]
                        $Removed++
                        Write-UpdaterLog "Backup retention removed old backup: $($Item.Name)"
                    } catch {
                        Write-UpdaterLog "Backup retention could not remove $($Item.Name): $($_.Exception.Message) Successful update was not rolled back."
                        Write-BoundedLogLine $ErrLog "Backup retention could not remove $($Item.Name): $($_.Exception.Message)"
                    }
                }
            }
            $Kept = $Items.Count - $Removed
            Write-UpdaterLog "Backup retention checked. Group=$($Group[0]) Retention=$Retention Eligible=$Eligible Found=$($Items.Count) Kept=$Kept Removed=$Removed"
        } catch {
            Write-UpdaterLog "Backup retention check failed: $($_.Exception.Message) Successful update was not rolled back."
            Write-BoundedLogLine $ErrLog "Backup retention check failed: $($_.Exception.Message)"
        }
    }
}
function Remove-StaleUpdaterTemp {
    # This run uses unique temp/staging names. Clean only exact
    # LakeSong temp patterns older than 24 hours, beside the exe,
    # never reparse points and never this run's files. Legacy fixed
    # temp names are deliberately not deleted here: a legacy updater
    # could still be using one, and unique names make it harmless.
    $Patterns = @(
        '^LakeSong-download-[0-9a-f]{12}\.tmp\.exe(\.attempt\d+-[0-9a-f]{8})?$',
        '^lakesong-version-download-[0-9a-f]{12}\.tmp\.json(\.attempt\d+-[0-9a-f]{8})?$',
        '^LakeSong-Updater-download-[0-9a-f]{12}\.tmp\.zip(\.attempt\d+-[0-9a-f]{8})?$',
        '^LakeSong-source-download-[0-9a-f]{12}\.tmp\.zip(\.attempt\d+-[0-9a-f]{8})?$',
        '^SHA256SUMS-download-[0-9a-f]{12}\.tmp\.txt(\.attempt\d+-[0-9a-f]{8})?$',
        '^LakeSong-(Updater|Godot)-staging-[0-9a-f]{12}\.tmp$',
        '^(lakesong-updater-settings\.json|lakesong-previous-version\.txt|lakesong-version\.json)\.tmp-[0-9a-f]{12}-[0-9a-f]{8}$'
    )
    $Cutoff = (Get-Date).AddHours(-24)
    try {
        foreach ($Item in @(Get-ChildItem -LiteralPath $Folder -Force)) {
            try {
                if ($Item.LastWriteTime -ge $Cutoff) { continue }
                if ($Item.FullName -in @($TempExe, $TempManifest, $TempUpdaterZip, $TempSourceZip, $TempShaSums, $UpdaterStagingDir, $SourceStagingDir)) { continue }
                $Matched = $false
                foreach ($Pattern in $Patterns) { if ($Item.Name -match $Pattern) { $Matched = $true; break } }
                if (-not $Matched) { continue }
                if ($Item.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
                $ParentPath = Get-ItemParentPath $Item
                if (-not $ParentPath) { continue }
                $Parent = [IO.Path]::GetFullPath($ParentPath).TrimEnd('\')
                if ($Parent -ne [IO.Path]::GetFullPath($Folder).TrimEnd('\')) { continue }
                if ($Item.PSIsContainer) { Remove-Item -LiteralPath $Item.FullName -Recurse -Force }
                else { Remove-Item -LiteralPath $Item.FullName -Force }
            } catch { Write-UpdaterLog "Stale temp cleanup failed for $($Item.Name): $($_.Exception.Message)" }
        }
    } catch { Write-UpdaterLog "Stale temp cleanup check failed: $($_.Exception.Message)" }
}

function Resolve-GodotFilesPrompt {
    # Ordering rule: modal prompt FIRST, before checking/downloading/
    # updating game or source and before launching. No network work
    # runs while this prompt is open.
    if (Test-GodotSourceInstalled) { $script:GodotPromptAnswered = $true; return }
    $Settings = Get-UpdaterSettings
    if ($Settings.do_not_mention_godot_files) { $script:GodotPromptAnswered = $true; return }
    if (-not $script:GuiMode) { $script:GodotPromptAnswered = $true; return }
    $Prompt = New-Object LakeSongUpdaterForm
    $Prompt.Text = 'LakeSong Godot files'
    $Prompt.AccessibleName = 'LakeSong Godot files prompt'
    $Prompt.AccessibleDescription = 'Choose Download or Not now. No update runs until this prompt is answered.'
    $Prompt.AutoScaleDimensions = New-Object System.Drawing.SizeF(96, 96)
    $Prompt.AutoScaleMode = 'Dpi'
    $Prompt.ClientSize = New-Object System.Drawing.Size(520, 300)
    $Prompt.MinimumSize = New-Object System.Drawing.Size(440, 280)
    $Prompt.MaximumSize = New-Object System.Drawing.Size(760, 520)
    $Prompt.StartPosition = 'Manual'
    $Prompt.WindowState = 'Normal'
    $Prompt.Visible = $false
    $Prompt.BackColor = [System.Drawing.Color]::FromArgb(192,192,192)
    $Prompt.Font = New-Object System.Drawing.Font('Tahoma', 11)
    $Prompt.MinimizeBox = $true
    $Prompt.MaximizeBox = $true
    $Prompt.ShowInTaskbar = $true
    $PromptLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $PromptLayout.Dock = 'Fill'
    $PromptLayout.Margin = New-Object System.Windows.Forms.Padding(0)
    $PromptLayout.Padding = New-Object System.Windows.Forms.Padding(18, 18, 18, 16)
    $PromptLayout.ColumnCount = 1
    $PromptLayout.RowCount = 3
    [void]$PromptLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Percent', 100)))
    foreach ($RowPercent in @(55, 18, 27)) {
        [void]$PromptLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Percent', $RowPercent)))
    }
    $PromptLayout.BackColor = $Prompt.BackColor
    $PromptLayout.TabStop = $false
    $PromptLayout.AccessibleName = 'Godot files prompt layout'
    $Prompt.Controls.Add($PromptLayout)
    $Label = New-Object System.Windows.Forms.Label
    $Label.Text = "Download all Godot files for editing into LakeSong-Godot?`r`n`r`nUse Godot 4.7.2 standard. GDScript. No .NET/Mono required.`r`nThe update will not run until this prompt is answered."
    $Label.AccessibleName = 'Godot files question'
    $Label.AccessibleDescription = $Label.Text
    $Label.Dock = 'Fill'
    $Label.AutoSize = $false
    $Label.Margin = New-Object System.Windows.Forms.Padding(0, 0, 0, 8)
    $Label.Padding = New-Object System.Windows.Forms.Padding(10)
    $Label.BorderStyle = 'Fixed3D'
    $Label.TextAlign = 'TopLeft'
    $Label.UseCompatibleTextRendering = $false
    $PromptLayout.Controls.Add($Label, 0, 0)
    $Check = New-Object System.Windows.Forms.CheckBox
    $Check.Text = 'Do not mention this again.'
    $Check.AccessibleName = 'Do not mention this again.'
    $Check.AccessibleDescription = 'When checked, future updater runs will not ask about Godot files.'
    $Check.Dock = 'Fill'
    $Check.Margin = New-Object System.Windows.Forms.Padding(0, 6, 0, 6)
    $Check.TextAlign = 'MiddleLeft'
    $Check.TabIndex = 0
    $PromptLayout.Controls.Add($Check, 0, 1)
    $PromptButtonLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $PromptButtonLayout.Dock = 'Fill'
    $PromptButtonLayout.Margin = New-Object System.Windows.Forms.Padding(0)
    $PromptButtonLayout.ColumnCount = 4
    $PromptButtonLayout.RowCount = 3
    [void]$PromptButtonLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Percent', 100)))
    [void]$PromptButtonLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Absolute', 120)))
    [void]$PromptButtonLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Absolute', 15)))
    [void]$PromptButtonLayout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle('Absolute', 120)))
    [void]$PromptButtonLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Percent', 50)))
    [void]$PromptButtonLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Absolute', 36)))
    [void]$PromptButtonLayout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle('Percent', 50)))
    $PromptButtonLayout.BackColor = $Prompt.BackColor
    $PromptButtonLayout.TabStop = $false
    $PromptLayout.Controls.Add($PromptButtonLayout, 0, 2)
    $Download = New-Object System.Windows.Forms.Button
    $Download.Text = '&Download.'
    $Download.AccessibleName = 'Download Godot files (Alt+D)'
    $Download.AccessibleDescription = 'Downloads Godot files into LakeSong-Godot, then updates and launches LakeSong.'
    $Download.Dock = 'Fill'
    $Download.Margin = New-Object System.Windows.Forms.Padding(0)
    $Download.TabIndex = 1
    $Download.Add_Click({ $script:GodotDownloadChosen = $true; $script:GodotPromptAnswered = $true; Save-UpdaterSettings $Check.Checked; $Prompt.Close() })
    $PromptButtonLayout.Controls.Add($Download, 1, 1)
    $NotNow = New-Object System.Windows.Forms.Button
    $NotNow.Text = '&Not now.'
    $NotNow.AccessibleName = 'Not now (Alt+N)'
    $NotNow.AccessibleDescription = 'Updates LakeSong only. Escape or closing this prompt also counts as Not now.'
    $NotNow.Dock = 'Fill'
    $NotNow.Margin = New-Object System.Windows.Forms.Padding(0)
    $NotNow.TabIndex = 2
    $NotNow.Add_Click({ $script:GodotDownloadChosen = $false; $script:GodotPromptAnswered = $true; Save-UpdaterSettings $Check.Checked; $Prompt.Close() })
    $PromptButtonLayout.Controls.Add($NotNow, 3, 1)
    $Prompt.AcceptButton = $Download
    $Prompt.CancelButton = $NotNow
    $Prompt.Add_FormClosing({
        # Escape/X counts as explicit Not now; respect checkbox.
        if (-not $script:GodotPromptAnswered) {
            $script:GodotDownloadChosen = $false
            $script:GodotPromptAnswered = $true
            Save-UpdaterSettings $Check.Checked
        }
    })
    $script:PromptMinimized = $false
    $Prompt.Add_Resize({
        $Prompt.Invalidate($true)
        if ($Prompt.WindowState -eq 'Minimized') { $script:PromptMinimized = $true; return }
        if ($script:PromptMinimized) {
            $script:PromptMinimized = $false
            Show-FormNormalForeground $Prompt
            [void]$Download.Focus()
            Announce-Accessible 'Download Godot files for editing into LakeSong-Godot? Godot 4.7.2 standard. No update runs until answered.' $false
        }
    })
    $Prompt.Add_Shown({ Show-FormNormalForeground $Prompt; [void]$Download.Focus(); Announce-Accessible 'Download Godot files for editing into LakeSong-Godot? Godot 4.7.2 standard. No update runs until answered.' $true })
    [void]$Prompt.ShowDialog()
}
function Get-Sha256OrNull($Path) {
    try {
        if (-not (Test-Path $Path)) { return $null }
        $Item = Get-Item $Path
        if ($Item.Length -le 0) { return $null }
        return (Get-FileHash -Path $Path -Algorithm SHA256).Hash.ToLower()
    } catch { return $null }
}
function Test-UpdaterIntegrity($Manifest) {
    Set-Status 'Checking files' 'Checking LakeSong.exe and updater files.' $true
    $Bad = @()
    if ($Manifest.updater_files) {
        foreach ($Name in @('LakeSong-Updater.bat','LakeSong-Updater.ps1','LakeSong-Updater.vbs')) {
            $Expected = $Manifest.updater_files.$Name.sha256
            $Actual = Get-Sha256OrNull (Join-Path $Folder $Name)
            if ($Expected -and $Actual -ne ([string]$Expected).ToLower()) { $Bad += $Name }
        }
    }
    if ($Bad.Count -gt 0) {
        Set-Status 'Repairing files' ("Repairing updater files: " + ($Bad -join ', ')) $true
        Stage-UpdaterSelfUpdate
        foreach ($Name in $Bad) {
            $Staged = Join-Path $Folder ($Name + '.new')
            $Expected = $Manifest.updater_files.$Name.sha256
            if ((Get-Sha256OrNull $Staged) -ne ([string]$Expected).ToLower()) { throw "Updater repair failed verification for $Name. Corrupt files were not launched." }
        }
    }
    return $Bad
}
function Get-SourceIntegrityProblems($BaseFolder, $HashListPath) {
    $Problems = @()
    if (-not (Test-Path $HashListPath)) { return @('docs/source-file-hashes.json missing') }
    $Hashes = Get-Content -Path $HashListPath -Raw | ConvertFrom-Json
    foreach ($Prop in $Hashes.PSObject.Properties) {
        $Rel = $Prop.Name.Replace('/', '\')
        $Path = Join-Path $BaseFolder $Rel
        $Actual = Get-Sha256OrNull $Path
        $ExpectedHash = ''
        $ExpectedSize = $null
        if ($Prop.Value -is [string]) { $ExpectedHash = ([string]$Prop.Value).ToLower() }
        else {
            if ($Prop.Value.sha256) { $ExpectedHash = ([string]$Prop.Value.sha256).ToLower() }
            if ($null -ne $Prop.Value.size) { $ExpectedSize = [int64]$Prop.Value.size }
        }
        $Item = Get-Item $Path -ErrorAction SilentlyContinue
        if (-not $Actual -or -not $ExpectedHash -or $Actual -ne $ExpectedHash -or ($null -ne $ExpectedSize -and (-not $Item -or $Item.Length -ne $ExpectedSize))) { $Problems += $Prop.Name }
    }
    return $Problems
}
function Install-GodotSource($Manifest) {
    $script:GodotSourceOutcome = 'not-started'
    if (-not (Test-GodotSourceInstalled) -and -not $script:GodotDownloadChosen) { $script:GodotSourceOutcome = 'not-installed'; Write-UpdaterLog 'Godot source not installed; download not chosen.'; return }
    if (Test-GodotSourceInstalled) {
        # Already-current source: verify locally against the manifest
        # hash-list digest and every listed file. No download, no
        # backup, no reinstall when exact. Missing/corrupt/outdated
        # or edited source falls through to verified repair below.
        Set-Status 'Checking files' 'Checking installed Godot files.' $true
        $InstalledHashList = Join-Path $GodotFolder 'docs\source-file-hashes.json'
        $ExpectedListHash = ''
        if ($Manifest.source_hash_list_sha256) { $ExpectedListHash = ([string]$Manifest.source_hash_list_sha256).ToLower() }
        $ActualListHash = Get-Sha256OrNull $InstalledHashList
        if ($ExpectedListHash -and $ActualListHash -eq $ExpectedListHash) {
            $CurrentProblems = @(Get-SourceIntegrityProblems $GodotFolder $InstalledHashList)
            $ListedCount = 0
            try { $ListedCount = @((Get-Content -Path $InstalledHashList -Raw | ConvertFrom-Json).PSObject.Properties).Count } catch { }
            if ($CurrentProblems.Count -eq 0 -and (-not $Manifest.source_files -or $ListedCount -eq [int]$Manifest.source_files)) {
                Set-Status 'Checking files' 'Godot files are already up to date. No download needed.' $true
                Set-ProgressPercent 100 'Godot files are already up to date.'
                Write-UpdaterLog "Godot source already current; download skipped. Version=$($Manifest.version) Files=$ListedCount"
                $script:GodotSourceOutcome = 'current'
                return
            }
            Write-UpdaterLog "Godot source repair needed. Problems=$($CurrentProblems.Count) Listed=$ListedCount Expected=$($Manifest.source_files)"
        } else {
            Write-UpdaterLog "Godot source outdated or hash list mismatch; verified update needed. ExpectedList=$ExpectedListHash ActualList=$ActualListHash"
        }
    }
    try {
        Set-Status 'Downloading Updates' 'Downloading Godot files for LakeSong-Godot.'
        Set-ProgressPercent 0 'Godot files 0%'
        Download-File $SourceUrl $TempSourceZip 0 $true 'Godot files' 'Downloading Updates'
        Download-File $ShaSumsUrl $TempShaSums 0 $false 'Checksum file' 'Downloading Updates'
        $Expected = $null
        foreach ($Line in (Get-Content $TempShaSums)) { if ($Line -match '^([0-9a-fA-F]{64})\s+.*LakeSong-source\.zip$') { $Expected = $Matches[1].ToLower() } }
        if ($Manifest.source_sha256) { $Expected = ([string]$Manifest.source_sha256).ToLower() }
        if ($Expected) {
            $Actual = (Get-FileHash -Path $TempSourceZip -Algorithm SHA256).Hash.ToLower()
            if ($Actual -ne $Expected) { throw 'Godot source download did not match published SHA-256.' }
        }
        $script:SourceStagingDir = New-UniqueStagingDirectory 'LakeSong-Godot-staging'
        Expand-Archive -LiteralPath $TempSourceZip -DestinationPath $SourceStagingDir -Force
        if (-not (Test-Path (Join-Path $SourceStagingDir 'project.godot')) -or -not (Test-Path (Join-Path $SourceStagingDir 'scenes')) -or -not (Test-Path (Join-Path $SourceStagingDir 'scripts'))) { throw 'Godot source package was incomplete.' }
        Set-Status 'Checking files' 'Checking Godot source files.' $true
        $StagedProblems = @(Get-SourceIntegrityProblems $SourceStagingDir (Join-Path $SourceStagingDir 'docs\source-file-hashes.json'))
        if ($StagedProblems.Count -gt 0) { throw ("Downloaded Godot source failed integrity check: " + ($StagedProblems -join ', ')) }
        $InstalledProblems = @()
        if (Test-Path $GodotFolder) {
            $InstalledProblems = @(Get-SourceIntegrityProblems $GodotFolder (Join-Path $SourceStagingDir 'docs\source-file-hashes.json'))
            if ($InstalledProblems.Count -gt 0) {
                Set-Status 'Repairing files' ("Repairing $($InstalledProblems.Count) Godot files: " + ($InstalledProblems -join ', ') + '. Existing folder, including edits, will be backed up first.') $true
                Write-BoundedLogLine $ErrLog ("Godot integrity repair: " + ($InstalledProblems -join ', '))
            }
        }
        $Backup = $null
        if (Test-Path $GodotFolder) {
            $Backup = Get-UniqueBackupPath 'LakeSong-Godot-backup-' '' 
            Move-Item -LiteralPath $GodotFolder -Destination $Backup
            Set-Status 'Updating to the most recent version' "Previous Godot files backed up as $Backup"
            try { Move-Item -LiteralPath $SourceStagingDir -Destination $GodotFolder }
            catch { Move-Item -LiteralPath $Backup -Destination $GodotFolder; throw }
        } else {
            Move-Item -LiteralPath $SourceStagingDir -Destination $GodotFolder
        }
        if ($Backup -and (Test-Path -LiteralPath $Backup)) { $script:BackupCreated = $true }
        $script:GodotSourceOutcome = 'installed'
        Set-Status 'Updating to the most recent version' 'Godot files installed in LakeSong-Godot. Use Godot 4.7.2 standard.'
    } catch {
        if ($script:CancelRequested -or $_.Exception.Message -eq 'Update cancelled by user.') { $script:GodotSourceOutcome = 'cancelled'; throw }
        # Failure leaves existing source untouched; game update proceeds,
        # but backup retention does not prune after this failure.
        $script:GodotSourceOutcome = 'failed'
        $Message = "Godot files were not installed or updated: $($_.Exception.Message) Existing LakeSong-Godot files were left untouched. Log: $ErrLog"
        Write-BoundedLogLine $ErrLog $Message
        Set-Status 'Updating to the most recent version' $Message $true
        if (Test-Path $SourceStagingDir) { Remove-Item $SourceStagingDir -Recurse -Force -ErrorAction SilentlyContinue }
    } finally {
        if (Test-Path $TempSourceZip) { Remove-Item $TempSourceZip -Force -ErrorAction SilentlyContinue }
        if (Test-Path $TempShaSums) { Remove-Item $TempShaSums -Force -ErrorAction SilentlyContinue }
    }
}

function Get-AvailableLaunchLogPath($PreferredPath, $BaseName) {
    # Start-Process redirection truncates/creates the log. If a
    # previous game still holds the preferred log, use this run's
    # unique log instead of failing after a successful update.
    try {
        Rotate-LogIfNeeded $PreferredPath
        $Probe = New-Object System.IO.FileStream($PreferredPath, [System.IO.FileMode]::Append, [System.IO.FileAccess]::Write, [System.IO.FileShare]::ReadWrite)
        $Probe.Dispose()
        return $PreferredPath
    } catch {
        return (Join-Path $Folder "$BaseName-$script:RunId.log")
    }
}
function Invoke-Update {
    $script:Busy = $true
    try {
        Resolve-BackupRetentionPrompt
        Resolve-GodotFilesPrompt
        Remove-StaleUpdaterTemp
        Set-Status 'Checking files' 'Checking files before update.' $true
        Set-Status 'Checking for Updates' "Checking github.com/$Repo for the latest version."
        Set-ProgressMarquee
        Download-File $ManifestUrl $TempManifest 0 $false 'Update information' 'Checking for Updates'
        $Manifest = Read-UpdateManifest $TempManifest
        Set-Version "$($Manifest.version)"
        $PriorInstalledVersion = Get-InstalledVersionBeforeUpdate
        Write-UpdaterLog "Latest=$($Manifest.version) PriorInstalled=$PriorInstalledVersion"
        if (-not $CheckOnly) { [void](Test-UpdaterIntegrity $Manifest) }
        if (-not $script:GuiMode) {
            Write-Host "Latest version: $($Manifest.version) ($($Manifest.date))."
        }

        $CurrentHash = $null
        if (Test-Path $ExePath) {
            $CurrentHash = (Get-FileHash -Path $ExePath -Algorithm SHA256).Hash.ToLower()
        }

        if ($CurrentHash -eq $Manifest.sha256.ToLower()) {
            $script:GameUpdateOutcome = 'already-current'
            $PriorInstalledVersion = ([string]$Manifest.version).Trim().TrimStart('v')
            Write-UpdaterLog "Already-current check. Installed=$PriorInstalledVersion PreviousPreserved=$(Get-RecordedPreviousVersion $PriorInstalledVersion)"
            Set-Status 'Checking for Updates' 'LakeSong is already up to date.' $true
            Set-ProgressPercent 100 'LakeSong is already up to date.'
            if (-not $CheckOnly) {
                Save-PreviousVersionRecord $PriorInstalledVersion $Manifest.version
                Write-StageLog 'manifest-write' 'before' $VersionPath $null
                Write-TextAtomically $VersionPath (($Manifest | ConvertTo-Json -Depth 6) + "`r`n") 'UTF8'
                Write-StageLog 'manifest-write' 'after' $VersionPath $null
                Save-InstalledVersionHandoff $PriorInstalledVersion $Manifest.version
            }
        }
        elseif ($CheckOnly) {
            Write-Host 'An update is available. Run without -CheckOnly to install it.'
        }
        else {
            $script:LastAnnouncedMilestone = -1
            $script:LastShownPercent = -1
            Set-Status 'Downloading Updates' 'Starting download.'
            Set-ProgressPercent 0 'LakeSong.exe: 0.0% - 0 bytes (0.0 MB) - 0s - attempt 1 of 3'
            if (Test-Path $TempExe) { Remove-Item $TempExe -Force }
            Download-File $ExeUrl $TempExe ([int64]$Manifest.size) $true 'LakeSong.exe' 'Downloading Updates'

            $script:Cancellable = $false
            if ($script:GuiMode) {
                $script:CancelButton.Enabled = $false
                $script:CancelButton.AccessibleDescription = 'Cancel is unavailable while verifying, backing up, and replacing LakeSong.exe, because stopping then could corrupt the update.'
            }
            Set-Status 'Updating to the most recent version' 'Verifying download. Updating cannot be cancelled safely during verification, backup, and replacement.'
            Set-ProgressMarquee
            $DownloadHash = (Get-FileHash -Path $TempExe -Algorithm SHA256).Hash.ToLower()
            if ($DownloadHash -ne $Manifest.sha256.ToLower()) {
                Remove-Item $TempExe -Force
                throw 'The download did not match the published SHA-256. Nothing was changed.'
            }

            Wait-ForGameExit 'backup'
            if (Test-Path $ExePath) {
                $BackupPath = Get-UniqueBackupPath 'LakeSong-backup-' '.exe'
                Write-StageLog 'backup' 'before' $BackupPath $null
                Copy-Item -LiteralPath $ExePath -Destination $BackupPath
                $script:BackupCreated = $true
                Write-StageLog 'backup' 'after' $BackupPath $null
                Set-Status 'Updating to the most recent version' "Previous version backed up as $BackupPath"
            }
            Save-PreviousVersionRecord $PriorInstalledVersion $Manifest.version
            $RollbackPath = Replace-GameExeTransaction $Manifest.sha256
            try {
                Write-StageLog 'manifest-write' 'before' $VersionPath $null
                Write-TextAtomically $VersionPath (($Manifest | ConvertTo-Json -Depth 6) + "`r`n") 'UTF8'
                Write-StageLog 'manifest-write' 'after' $VersionPath $null
            } catch {
                Write-StageLog 'manifest-write' 'failed-rolling-back-exe' $VersionPath $_
                [void](Restore-RollbackExe $RollbackPath)
                throw
            }
            Complete-ExeTransaction $RollbackPath
            $script:GameUpdateOutcome = 'updated'
            Save-InstalledVersionHandoff $PriorInstalledVersion $Manifest.version
            Set-ProgressPercent 100 "LakeSong updated to $($Manifest.version)."
        }

        if (-not $CheckOnly) {
            Write-StageLog 'godot-source' 'before' $GodotFolder $null
            Install-GodotSource $Manifest
            Write-StageLog 'godot-source' 'after' $GodotFolder $null
            Write-StageLog 'backup-prune' 'before' $Folder $null
            Invoke-BackupRetentionPrune
            Write-StageLog 'backup-prune' 'after' $Folder $null
        }
        if (-not $CheckOnly -and -not $NoLaunch) {
            if (-not (Test-Path $ExePath)) {
                throw 'LakeSong.exe was not found after updating.'
            }
            $LaunchOutLog = Get-AvailableLaunchLogPath $OutLog 'lakesong-launch'
            $LaunchErrLog = Get-AvailableLaunchLogPath $ErrLog 'lakesong-launch-error'
            Write-StageLog 'launch' 'before' $ExePath $null
            Set-Status 'Launching LakeSong' "Game output log: $LaunchOutLog"
            Set-ProgressPercent 100 "Game output log: $LaunchOutLog"
            Start-Process $ExePath -RedirectStandardOutput $LaunchOutLog -RedirectStandardError $LaunchErrLog
            Write-StageLog 'launch' 'after' $ExePath $null
            if ($script:GuiMode) {
                $script:Busy = $false
                Start-Sleep -Milliseconds 700
                $script:Form.Close()
            }
        }
        elseif ($script:GuiMode) {
            # -NoLaunch: leave the window open with a Close button.
            $script:Busy = $false
            Show-TerminalState $script:StatusLabel.Text $script:DetailLabel.Text
        }
    }
    catch {
        $script:Busy = $false
        if (Test-Path $TempExe) { Remove-Item $TempExe -Force -ErrorAction SilentlyContinue }
        if (Test-Path $TempManifest) { Remove-Item $TempManifest -Force -ErrorAction SilentlyContinue }
        throw
    }
}

if ($script:GuiMode) {
    $script:Form.Add_Shown({
        Show-FormNormalForeground $script:Form
        # Initial focus on Cancel: predictable keyboard start.
        [void]$script:CancelButton.Focus()
        try {
            Announce-Accessible 'LakeSong Updater. Checking for Updates.' $false
            $script:LastAnnouncedStatus = 'Checking for Updates'
            Invoke-Update
        }
        catch {
            $script:ExitCode = 1
            if ($_.Exception.Message -eq 'Update cancelled by user.') {
                Show-TerminalState 'Update cancelled' 'Update cancelled. The current LakeSong.exe was left untouched.'
            } else {
                Write-UpdaterLog "ERROR Stage=$($script:CurrentStage) $(Get-ExceptionDetail $_)"
                Write-BoundedLogLine $ErrLog $_.Exception.Message
                Show-FormNormalForeground $script:Form
                Show-TerminalState 'Update failed' "Update failed during $($script:CurrentStage): $($_.Exception.Message) $(Get-FailureExeStateText) Error log: $UpdaterLog"
            }
        }
    })
    Center-FormInWorkingArea $script:Form
    Write-UpdaterLog "Showing updater form. Bounds=$($script:Form.Bounds) WindowState=$($script:Form.WindowState) ShowInTaskbar=$($script:Form.ShowInTaskbar)"
    try { [void]$script:Form.ShowDialog() }
    catch { Show-UpdaterStartupError $_.Exception.Message; $script:ExitCode = 1 }
} else {
    try {
        Invoke-Update
    }
    catch {
        Write-UpdaterLog "ERROR Stage=$($script:CurrentStage) $(Get-ExceptionDetail $_)"
        Write-BoundedLogLine $ErrLog $_.Exception.Message
        Write-Host "Update failed: $($_.Exception.Message)"
        Write-Host (Get-FailureExeStateText)
        Write-Host "Error log: $UpdaterLog"
        $script:ExitCode = 1
    }
}

try { if ($script:WakeTimer) { $script:WakeTimer.Stop(); $script:WakeTimer.Dispose() } } catch { }
Release-UpdaterSingleInstance
Start-SelfUpdateHelper
exit $script:ExitCode
