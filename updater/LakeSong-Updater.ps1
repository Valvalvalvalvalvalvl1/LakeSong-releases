<#
LakeSong Updater
Place LakeSong-Updater.bat and LakeSong-Updater.ps1 in the same folder as LakeSong.exe.
Run LakeSong-Updater.bat. It checks the public GitHub Releases repository,
downloads a newer LakeSong.exe only when the published SHA-256 differs,
verifies the download, backs up the previous LakeSong.exe with a dated name,
replaces LakeSong.exe only after verification, then launches LakeSong.
On any failure the current LakeSong.exe is left untouched.
Options: -CheckOnly (report only), -NoLaunch (update without launching).
#>
param(
    [switch]$CheckOnly,
    [switch]$NoLaunch
)

$ErrorActionPreference = 'Stop'
$Repo = 'Valvalvalvalvalvalvl1/LakeSong-releases'
$ManifestUrl = "https://github.com/$Repo/releases/latest/download/lakesong-version.json"
$ExeUrl = "https://github.com/$Repo/releases/latest/download/LakeSong.exe"
$Folder = Split-Path -Parent $MyInvocation.MyCommand.Path
$ExePath = Join-Path $Folder 'LakeSong.exe'
$VersionPath = Join-Path $Folder 'lakesong-version.json'
$TempExe = Join-Path $Folder 'LakeSong-download.tmp.exe'

function Say($Text) { Write-Host $Text }

try {
    Say 'LakeSong Updater.'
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
