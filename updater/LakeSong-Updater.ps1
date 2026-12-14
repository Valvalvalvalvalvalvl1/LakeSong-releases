<#
LakeSong Updater
Place LakeSong-Updater.bat and LakeSong-Updater.ps1 in the same folder as LakeSong.exe.
Run LakeSong-Updater.bat. It checks the public GitHub Releases repository,
downloads a newer LakeSong.exe only when the published SHA-256 differs,
verifies the download, backs up the previous LakeSong.exe with a dated name,
replaces LakeSong.exe only after verification, then launches LakeSong.
On any failure the current LakeSong.exe is left untouched.

Updater self-update: on each run (except -CheckOnly) the latest
LakeSong-Updater.zip is downloaded and its .bat/.ps1 are staged as
LakeSong-Updater.bat.new / LakeSong-Updater.ps1.new beside the exe.
The .bat swaps the staged files in after this script exits, because a
running script cannot safely replace itself. If self-update staging
fails, the current updater files are left untouched and the game
update still proceeds. One-time manual step: updater versions before
v2026.12.14.3 cannot self-update, so extract LakeSong-Updater.bat and
LakeSong-Updater.ps1 from the v2026.12.14.3 LakeSong-Windows.zip (or
LakeSong-Updater.zip) over the old updater files once; from then on
the updater keeps itself current automatically.

Options: -CheckOnly (report only), -NoLaunch (update without launching).
#>
param(
    [switch]$CheckOnly,
    [switch]$NoLaunch
)

$ErrorActionPreference = 'Stop'
# No blue PowerShell progress bars ("Writing web request ..."): the
# updater prints its own clear text lines instead.
$ProgressPreference = 'SilentlyContinue'
$Repo = 'Valvalvalvalvalvalvl1/LakeSong-releases'
$ManifestUrl = "https://github.com/$Repo/releases/latest/download/lakesong-version.json"
$ExeUrl = "https://github.com/$Repo/releases/latest/download/LakeSong.exe"
$UpdaterZipUrl = "https://github.com/$Repo/releases/latest/download/LakeSong-Updater.zip"
$Folder = Split-Path -Parent $MyInvocation.MyCommand.Path
$ExePath = Join-Path $Folder 'LakeSong.exe'
$VersionPath = Join-Path $Folder 'lakesong-version.json'
$TempExe = Join-Path $Folder 'LakeSong-download.tmp.exe'
$BatPath = Join-Path $Folder 'LakeSong-Updater.bat'
$Ps1Path = Join-Path $Folder 'LakeSong-Updater.ps1'
$BatNewPath = Join-Path $Folder 'LakeSong-Updater.bat.new'
$Ps1NewPath = Join-Path $Folder 'LakeSong-Updater.ps1.new'
$TempUpdaterZip = Join-Path $Folder 'LakeSong-Updater-download.tmp.zip'
$UpdaterStagingDir = Join-Path $Folder 'LakeSong-Updater-staging.tmp'

function Say($Text) { Write-Host $Text }

function Remove-StagedUpdater {
    foreach ($Path in @($BatNewPath, $Ps1NewPath, $TempUpdaterZip)) {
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
        Say 'Checking for updater self-update ...'
        # Only files staged and verified during this run may be swapped
        # in by the .bat, so clear any stale staging first.
        Remove-StagedUpdater
        Invoke-WebRequest -Uri $UpdaterZipUrl -OutFile $TempUpdaterZip -UseBasicParsing
        Expand-Archive -Path $TempUpdaterZip -DestinationPath $UpdaterStagingDir -Force

        $StagedBat = Get-ChildItem -Path $UpdaterStagingDir -Recurse -Filter 'LakeSong-Updater.bat' | Select-Object -First 1
        $StagedPs1 = Get-ChildItem -Path $UpdaterStagingDir -Recurse -Filter 'LakeSong-Updater.ps1' | Select-Object -First 1
        if (-not $StagedBat -or $StagedBat.Length -eq 0) {
            throw 'downloaded updater package has no LakeSong-Updater.bat'
        }
        if (-not $StagedPs1 -or $StagedPs1.Length -eq 0) {
            throw 'downloaded updater package has no LakeSong-Updater.ps1'
        }
        # Sanity-check contents before staging anything for the swap.
        if ((Get-Content -Path $StagedBat.FullName -Raw) -notmatch 'LakeSong-Updater\.ps1') {
            throw 'downloaded LakeSong-Updater.bat did not look like the LakeSong updater'
        }
        if ((Get-Content -Path $StagedPs1.FullName -Raw) -notmatch 'LakeSong Updater') {
            throw 'downloaded LakeSong-Updater.ps1 did not look like the LakeSong updater'
        }

        $BatSame = (Test-Path $BatPath) -and
            ((Get-FileHash -Path $StagedBat.FullName -Algorithm SHA256).Hash -eq
             (Get-FileHash -Path $BatPath -Algorithm SHA256).Hash)
        $Ps1Same = (Test-Path $Ps1Path) -and
            ((Get-FileHash -Path $StagedPs1.FullName -Algorithm SHA256).Hash -eq
             (Get-FileHash -Path $Ps1Path -Algorithm SHA256).Hash)
        if ($BatSame -and $Ps1Same) {
            Say 'Updater is already current.'
            return
        }

        Copy-Item $StagedPs1.FullName $Ps1NewPath -Force
        Copy-Item $StagedBat.FullName $BatNewPath -Force
        if ((Get-Item $Ps1NewPath).Length -eq 0 -or (Get-Item $BatNewPath).Length -eq 0) {
            throw 'staged updater files were empty'
        }
        Say 'Updater self-update staged. It applies when this updater exits; the next run uses the new updater.'
    }
    catch {
        Remove-StagedUpdater
        Say "Updater self-update failed: $($_.Exception.Message)"
        Say 'Current updater files were left untouched. Game update continues.'
    }
    finally {
        if (Test-Path $TempUpdaterZip) { Remove-Item $TempUpdaterZip -Force -ErrorAction SilentlyContinue }
        if (Test-Path $UpdaterStagingDir) {
            Remove-Item $UpdaterStagingDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

try {
    Say 'LakeSong Updater.'
    if (-not $CheckOnly) {
        Stage-UpdaterSelfUpdate
    }
    Say "Checking for updates from github.com/$Repo ..."
    $Manifest = Invoke-RestMethod -Uri $ManifestUrl -UseBasicParsing
    if (-not $Manifest.version -or -not $Manifest.sha256) {
        throw 'The update information was incomplete. Nothing was changed.'
    }
    Say "Latest version: $($Manifest.version) ($($Manifest.date))."

    $CurrentHash = $null
    if (Test-Path $ExePath) {
        $CurrentHash = (Get-FileHash -Path $ExePath -Algorithm SHA256).Hash.ToLower()
    }

    if ($CurrentHash -eq $Manifest.sha256.ToLower()) {
        Say 'LakeSong is already up to date.'
        if (-not $CheckOnly) {
            $Manifest | ConvertTo-Json | Set-Content -Path $VersionPath -Encoding UTF8
        }
    }
    elseif ($CheckOnly) {
        Say 'An update is available. Run without -CheckOnly to install it.'
    }
    else {
        Say 'Downloading the update. This is about 104 MB.'
        if (Test-Path $TempExe) { Remove-Item $TempExe -Force }
        Invoke-WebRequest -Uri $ExeUrl -OutFile $TempExe -UseBasicParsing

        $DownloadHash = (Get-FileHash -Path $TempExe -Algorithm SHA256).Hash.ToLower()
        if ($DownloadHash -ne $Manifest.sha256.ToLower()) {
            Remove-Item $TempExe -Force
            throw 'The download did not match the published SHA-256. Nothing was changed.'
        }
        Say 'Download verified.'

        if (Test-Path $ExePath) {
            $Stamp = Get-Date -Format 'yyyy-MM-dd-HHmmss'
            $BackupPath = Join-Path $Folder "LakeSong-backup-$Stamp.exe"
            Copy-Item $ExePath $BackupPath
            Say "Previous version backed up as $BackupPath"
        }
        Move-Item $TempExe $ExePath -Force
        $Manifest | ConvertTo-Json | Set-Content -Path $VersionPath -Encoding UTF8
        Say "LakeSong updated to $($Manifest.version)."
    }

    if (-not $CheckOnly -and -not $NoLaunch) {
        if (Test-Path $ExePath) {
            Say 'Launching LakeSong.'
            # Godot writes engine output to the parent console, which
            # interleaved with the updater text. Redirect game output
            # to log files beside the exe instead: nothing is hidden,
            # errors land in lakesong-launch-error.log, and the
            # updater console stays clean and closes on success.
            $OutLog = Join-Path $Folder 'lakesong-launch.log'
            $ErrLog = Join-Path $Folder 'lakesong-launch-error.log'
            Start-Process $ExePath -RedirectStandardOutput $OutLog -RedirectStandardError $ErrLog
            Say "Game output log: $OutLog"
        } else {
            throw 'LakeSong.exe was not found after updating.'
        }
    }
}
catch {
    if (Test-Path $TempExe) { Remove-Item $TempExe -Force -ErrorAction SilentlyContinue }
    Say "Update failed: $($_.Exception.Message)"
    Say 'The current LakeSong.exe was left untouched.'
    exit 1
}
