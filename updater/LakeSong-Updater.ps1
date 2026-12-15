<#
LakeSong Updater
Place LakeSong-Updater.vbs, LakeSong-Updater.bat, and
LakeSong-Updater.ps1 in the same folder as LakeSong.exe.
Preferred launcher: double-click LakeSong-Updater.vbs. A small
"LakeSong Updater" window appears (Checking for Updates /
Downloading Updates / Updating to the most recent version /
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
without launching), -Console (text output instead of the window).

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
    [switch]$Console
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
$TempExe = Join-Path $Folder 'LakeSong-download.tmp.exe'
$TempManifest = Join-Path $Folder 'lakesong-version-download.tmp.json'
$BatPath = Join-Path $Folder 'LakeSong-Updater.bat'
$Ps1Path = Join-Path $Folder 'LakeSong-Updater.ps1'
$VbsPath = Join-Path $Folder 'LakeSong-Updater.vbs'
$BatNewPath = Join-Path $Folder 'LakeSong-Updater.bat.new'
$Ps1NewPath = Join-Path $Folder 'LakeSong-Updater.ps1.new'
$VbsNewPath = Join-Path $Folder 'LakeSong-Updater.vbs.new'
$TempUpdaterZip = Join-Path $Folder 'LakeSong-Updater-download.tmp.zip'
$UpdaterStagingDir = Join-Path $Folder 'LakeSong-Updater-staging.tmp'
$OutLog = Join-Path $Folder 'lakesong-launch.log'
$ErrLog = Join-Path $Folder 'lakesong-launch-error.log'
$SourceUrl = "https://github.com/$Repo/releases/latest/download/LakeSong-source.zip"
$ShaSumsUrl = "https://github.com/$Repo/releases/latest/download/SHA256SUMS.txt"
$GodotFolder = Join-Path $Folder 'LakeSong-Godot'
$UpdaterSettingsPath = Join-Path $Folder 'lakesong-updater-settings.json'
$TempSourceZip = Join-Path $Folder 'LakeSong-source-download.tmp.zip'
$TempShaSums = Join-Path $Folder 'SHA256SUMS-download.tmp.txt'
$SourceStagingDir = Join-Path $Folder 'LakeSong-Godot-staging.tmp'
$script:GodotDownloadChosen = $false
$script:GodotPromptAnswered = $false

$script:GuiMode = (-not $Console) -and (-not $CheckOnly)
$script:Busy = $false
$script:Cancellable = $true
$script:CancelRequested = $false
$script:ExitCode = 0
$script:Marquee = $false
$script:LastAnnouncedStatus = ''
$script:LastAnnouncedMilestone = -1
$script:LastShownPercent = -1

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
if ($script:GuiMode) {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    # Borderless Win98 frame removes the native minimize/system-menu
    # styles even when MinimizeBox is true, which can leave the
    # taskbar button unable to restore the window. This native Form
    # subclass restores WS_MINIMIZEBOX | WS_SYSMENU and handles
    # SC_MINIMIZE/SC_RESTORE explicitly; download work continues in
    # Pump-Ui while minimized.
    if (-not ('LakeSongUpdaterForm' -as [type])) {
        Add-Type -ReferencedAssemblies System.Windows.Forms -TypeDefinition @'
using System;
using System.Windows.Forms;
public class LakeSongUpdaterForm : Form {
    private const int WS_MINIMIZEBOX = 0x00020000;
    private const int WS_SYSMENU = 0x00080000;
    private const int WM_SYSCOMMAND = 0x0112;
    private const int SC_MINIMIZE = 0xF020;
    private const int SC_RESTORE = 0xF120;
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
                WindowState = FormWindowState.Normal;
                Show();
                Activate();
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
    $script:Form.StartPosition = 'CenterScreen'
    $script:Form.BackColor = $Gray
    $script:Form.ForeColor = $Black
    $script:Form.Font = New-Object System.Drawing.Font('Tahoma', 11)
    $script:Form.ResizeRedraw = $true
    $script:Form.DoubleBuffered = $true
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
    $script:ContentLayout.Padding = New-Object System.Windows.Forms.Padding(24, 8, 24, 14)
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
    $script:TitlePanel = New-Object System.Windows.Forms.Panel
    $script:TitlePanel.Dock = 'Fill'
    $script:TitlePanel.Margin = New-Object System.Windows.Forms.Padding(0)
    $script:TitlePanel.ResizeRedraw = $true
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
    $script:ErrorAccent = New-Object System.Windows.Forms.Panel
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
    $script:StatusLabel.Margin = New-Object System.Windows.Forms.Padding(0)
    $script:StatusLabel.TextAlign = 'MiddleLeft'
    $script:StatusLabel.Font = New-Object System.Drawing.Font('Tahoma', 16, [System.Drawing.FontStyle]::Bold)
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
    $script:VersionLabel.Margin = New-Object System.Windows.Forms.Padding(16, 0, 0, 0)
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
    $script:ProgressTrack = New-Object System.Windows.Forms.Panel
    $script:ProgressTrack.BorderStyle = 'Fixed3D'
    $script:ProgressTrack.BackColor = $White
    $script:ProgressTrack.Dock = 'Fill'
    $script:ProgressTrack.Margin = New-Object System.Windows.Forms.Padding(12, 0, 0, 0)
    $script:ProgressTrack.ResizeRedraw = $true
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
    $script:DetailLabel.Margin = New-Object System.Windows.Forms.Padding(16, 6, 0, 6)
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
    $script:CancelButton.Margin = New-Object System.Windows.Forms.Padding(16, 0, 0, 0)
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
    $script:CloseButton.Margin = New-Object System.Windows.Forms.Padding(16, 0, 0, 0)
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
    $script:ResizeGrip = New-Object System.Windows.Forms.Panel
    $script:ResizeGrip.Location = New-Object System.Drawing.Point(500, 280)
    $script:ResizeGrip.Size = New-Object System.Drawing.Size(16, 16)
    $script:ResizeGrip.Anchor = 'Bottom, Right'
    $script:ResizeGrip.ResizeRedraw = $true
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
        if ($script:Form.WindowState -eq 'Minimized') {
            $script:Win98Minimized = $true
            return
        }
        if ($script:Win98Minimized) {
            $script:Win98Minimized = $false
            $script:Form.Show()
            $script:Form.Activate()
            $script:Form.BringToFront()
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

function Set-Status($Text, $Detail, $ForceAnnounce) {
    if ($script:GuiMode) {
        $script:StatusLabel.Text = $Text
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
        $script:ProgressBar.AccessibleDescription = "$($script:StatusLabel.Text). Progress is not measured for this step."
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
    $script:StatusLabel.Text = $Status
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
    $OutStream = New-Object System.IO.FileStream($OutFile, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write, [System.IO.FileShare]::Read, 81920, [System.IO.FileOptions]::SequentialScan)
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

function Download-File($Url, $OutFile, $ExpectedSize, $ShowProgress, $Label, $StatusText) {
    if (-not $Label) { $Label = Split-Path -Leaf $OutFile }
    if (-not $StatusText) { $StatusText = 'Downloading Updates' }
    $LastError = $null
    for ($Attempt = 1; $Attempt -le $script:DownloadMaxAttempts; $Attempt++) {
        if ($script:CancelRequested) { throw 'Update cancelled by user.' }
        if (Test-Path $OutFile) { Remove-Item $OutFile -Force -ErrorAction SilentlyContinue }
        if ($ShowProgress) {
            $script:LastAnnouncedMilestone = -1
            $script:LastShownPercent = -1
            Set-DownloadProgress $Label 0 $ExpectedSize 0 $Attempt $true
        }
        try {
            if ($Attempt -lt $script:DownloadMaxAttempts) {
                Download-FileHttpClientOnce $Url $OutFile $ExpectedSize $ShowProgress $Label $Attempt
            } else {
                Download-FileHttpWebRequestOnce $Url $OutFile $ExpectedSize $ShowProgress $Label $Attempt
            }
            return
        } catch {
            if ($script:CancelRequested -or $_.Exception.Message -eq 'Update cancelled by user.') {
                if (Test-Path $OutFile) { Remove-Item $OutFile -Force -ErrorAction SilentlyContinue }
                throw 'Update cancelled by user.'
            }
            $LastError = $_.Exception.Message
            if (Test-Path $OutFile) { Remove-Item $OutFile -Force -ErrorAction SilentlyContinue }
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

function Remove-StagedUpdater {
    foreach ($Path in @($BatNewPath, $Ps1NewPath, $VbsNewPath, $TempUpdaterZip)) {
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
        Remove-StagedUpdater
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
            Copy-Item $Pair[0] $Pair[2] -Force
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
    # Swap staged .new updater files in after this process exits, so
    # the running script never replaces itself. Failure here leaves
    # the current updater untouched.
    $Pairs = @(@($BatNewPath, $BatPath), @($Ps1NewPath, $Ps1Path), @($VbsNewPath, $VbsPath))
    $Pending = @($Pairs | Where-Object { Test-Path $_[0] })
    if ($Pending.Count -eq 0) { return }
    $Lines = @(
        "while (Get-Process -Id $PID -ErrorAction SilentlyContinue) { Start-Sleep -Milliseconds 200 }"
    )
    foreach ($Pair in $Pending) {
        $From = $Pair[0].Replace("'", "''")
        $To = $Pair[1].Replace("'", "''")
        $Lines += "try { Move-Item -LiteralPath '$From' -Destination '$To' -Force } catch { }"
    }
    $Encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($Lines -join "`r`n"))
    Start-Process powershell -WindowStyle Hidden -ArgumentList @(
        '-NoProfile', '-ExecutionPolicy', 'Bypass', '-EncodedCommand', $Encoded
    )
}

function Test-GodotSourceInstalled {
    return (Test-Path (Join-Path $GodotFolder 'project.godot')) -and (Test-Path (Join-Path $GodotFolder 'scenes')) -and (Test-Path (Join-Path $GodotFolder 'scripts'))
}
function Get-UpdaterSettings {
    try {
        if (Test-Path $UpdaterSettingsPath) {
            $Data = Get-Content -Path $UpdaterSettingsPath -Raw | ConvertFrom-Json
            return @{ do_not_mention_godot_files = [bool]$Data.do_not_mention_godot_files }
        }
    } catch { }
    return @{ do_not_mention_godot_files = $false }
}
function Save-UpdaterSettings($DoNotMention) {
    try { @{ do_not_mention_godot_files = [bool]$DoNotMention } | ConvertTo-Json | Set-Content -Path $UpdaterSettingsPath -Encoding UTF8 } catch { }
}
function Resolve-GodotFilesPrompt {
    # Ordering rule: modal prompt FIRST, before checking/downloading/
    # updating game or source and before launching. No network work
    # runs while this prompt is open.
    if (Test-GodotSourceInstalled) { $script:GodotPromptAnswered = $true; return }
    $Settings = Get-UpdaterSettings
    if ($Settings.do_not_mention_godot_files) { $script:GodotPromptAnswered = $true; return }
    if (-not $script:GuiMode) { $script:GodotPromptAnswered = $true; return }
    $Prompt = New-Object System.Windows.Forms.Form
    $Prompt.Text = 'LakeSong Godot files'
    $Prompt.AccessibleName = 'LakeSong Godot files prompt'
    $Prompt.AccessibleDescription = 'Choose Download or Not now. No update runs until this prompt is answered.'
    $Prompt.ClientSize = New-Object System.Drawing.Size(520, 300)
    $Prompt.MinimumSize = New-Object System.Drawing.Size(440, 280)
    $Prompt.MaximumSize = New-Object System.Drawing.Size(760, 520)
    $Prompt.StartPosition = 'CenterScreen'
    $Prompt.BackColor = [System.Drawing.Color]::FromArgb(192,192,192)
    $Prompt.Font = New-Object System.Drawing.Font('Tahoma', 11)
    $Prompt.ResizeRedraw = $true
    $Prompt.DoubleBuffered = $true
    $Prompt.MinimizeBox = $true
    $Prompt.MaximizeBox = $true
    $Prompt.ShowInTaskbar = $true
    $PromptLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $PromptLayout.Dock = 'Fill'
    $PromptLayout.Margin = New-Object System.Windows.Forms.Padding(0)
    $PromptLayout.Padding = New-Object System.Windows.Forms.Padding(24, 18, 24, 16)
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
    $Label.Margin = New-Object System.Windows.Forms.Padding(0, 0, 0, 8)
    $Label.Padding = New-Object System.Windows.Forms.Padding(10)
    $Label.BorderStyle = 'Fixed3D'
    $Label.TextAlign = 'TopLeft'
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
            $Prompt.Show()
            $Prompt.Activate()
            $Prompt.BringToFront()
            [void]$Download.Focus()
            Announce-Accessible 'Download Godot files for editing into LakeSong-Godot? Godot 4.7.2 standard. No update runs until answered.' $false
        }
    })
    $Prompt.Add_Shown({ [void]$Download.Focus(); Announce-Accessible 'Download Godot files for editing into LakeSong-Godot? Godot 4.7.2 standard. No update runs until answered.' $true })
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
        if (-not $Actual -or $Actual -ne ([string]$Prop.Value.sha256).ToLower() -or (Get-Item $Path -ErrorAction SilentlyContinue).Length -ne [int64]$Prop.Value.size) { $Problems += $Prop.Name }
    }
    return $Problems
}
function Install-GodotSource($Manifest) {
    if (-not (Test-GodotSourceInstalled) -and -not $script:GodotDownloadChosen) { return }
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
        if (Test-Path $SourceStagingDir) { Remove-Item $SourceStagingDir -Recurse -Force }
        New-Item -ItemType Directory -Path $SourceStagingDir | Out-Null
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
                try { Add-Content -Path $ErrLog -Value ("Godot integrity repair: " + ($InstalledProblems -join ', ')) } catch { }
            }
        }
        $Stamp = Get-Date -Format 'yyyy-MM-dd-HHmmss'
        if (Test-Path $GodotFolder) {
            $Backup = Join-Path $Folder "LakeSong-Godot-backup-$Stamp"
            Move-Item -LiteralPath $GodotFolder -Destination $Backup
            Set-Status 'Updating to the most recent version' "Previous Godot files backed up as $Backup"
            try { Move-Item -LiteralPath $SourceStagingDir -Destination $GodotFolder }
            catch { Move-Item -LiteralPath $Backup -Destination $GodotFolder; throw }
        } else {
            Move-Item -LiteralPath $SourceStagingDir -Destination $GodotFolder
        }
        Set-Status 'Updating to the most recent version' 'Godot files installed in LakeSong-Godot. Use Godot 4.7.2 standard.'
    } catch {
        # Failure leaves existing source untouched; game update proceeds.
        $Message = "Godot files were not installed or updated: $($_.Exception.Message) Existing LakeSong-Godot files were left untouched. Log: $ErrLog"
        try { Add-Content -Path $ErrLog -Value $Message } catch { }
        Set-Status 'Updating to the most recent version' $Message $true
        if (Test-Path $SourceStagingDir) { Remove-Item $SourceStagingDir -Recurse -Force -ErrorAction SilentlyContinue }
    } finally {
        if (Test-Path $TempSourceZip) { Remove-Item $TempSourceZip -Force -ErrorAction SilentlyContinue }
        if (Test-Path $TempShaSums) { Remove-Item $TempShaSums -Force -ErrorAction SilentlyContinue }
    }
}

function Invoke-Update {
    $script:Busy = $true
    try {
        Set-Status 'Checking files' 'Checking files before update.' $true
        Set-Status 'Checking for Updates' "Checking github.com/$Repo for the latest version."
        Set-ProgressMarquee
        Download-File $ManifestUrl $TempManifest 0 $false 'Update information' 'Checking for Updates'
        $Manifest = Get-Content -Path $TempManifest -Raw | ConvertFrom-Json
        Remove-Item $TempManifest -Force -ErrorAction SilentlyContinue
        if (-not $Manifest.version -or -not $Manifest.sha256) {
            throw 'The update information was incomplete. Nothing was changed.'
        }
        Set-Version "$($Manifest.version)"
        if (-not $CheckOnly) { [void](Test-UpdaterIntegrity $Manifest) }
        if (-not $script:GuiMode) {
            Write-Host "Latest version: $($Manifest.version) ($($Manifest.date))."
        }

        $CurrentHash = $null
        if (Test-Path $ExePath) {
            $CurrentHash = (Get-FileHash -Path $ExePath -Algorithm SHA256).Hash.ToLower()
        }

        if ($CurrentHash -eq $Manifest.sha256.ToLower()) {
            Set-Status 'Checking for Updates' 'LakeSong is already up to date.' $true
            Set-ProgressPercent 100 'LakeSong is already up to date.'
            if (-not $CheckOnly) {
                $Manifest | ConvertTo-Json | Set-Content -Path $VersionPath -Encoding UTF8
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

            if (Test-Path $ExePath) {
                $Stamp = Get-Date -Format 'yyyy-MM-dd-HHmmss'
                $BackupPath = Join-Path $Folder "LakeSong-backup-$Stamp.exe"
                Copy-Item $ExePath $BackupPath
                Set-Status 'Updating to the most recent version' "Previous version backed up as $BackupPath"
            }
            # Record prior installed version on device before
            # replacement, for the plain-text changes document.
            try {
                if (Test-Path $VersionPath) {
                    $PriorManifest = Get-Content -Path $VersionPath -Raw | ConvertFrom-Json
                    if ($PriorManifest.version -and $PriorManifest.version -ne $Manifest.version) {
                        Set-Content -Path (Join-Path $Folder 'lakesong-previous-version.txt') -Value ([string]$PriorManifest.version).TrimStart('v') -Encoding ASCII
                    }
                }
            } catch { }
            Move-Item $TempExe $ExePath -Force
            $Manifest | ConvertTo-Json | Set-Content -Path $VersionPath -Encoding UTF8
            Set-ProgressPercent 100 "LakeSong updated to $($Manifest.version)."
        }

        if (-not $CheckOnly) { Install-GodotSource $Manifest }
        if (-not $CheckOnly -and -not $NoLaunch) {
            if (-not (Test-Path $ExePath)) {
                throw 'LakeSong.exe was not found after updating.'
            }
            Set-Status 'Launching LakeSong' "Game output log: $OutLog"
            Set-ProgressPercent 100 "Game output log: $OutLog"
            Start-Process $ExePath -RedirectStandardOutput $OutLog -RedirectStandardError $ErrLog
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
        # Initial focus on Cancel: predictable keyboard start.
        [void]$script:CancelButton.Focus()
        try {
            Resolve-GodotFilesPrompt
            Announce-Accessible 'LakeSong Updater. Checking for Updates.' $false
            $script:LastAnnouncedStatus = 'Checking for Updates'
            Invoke-Update
        }
        catch {
            $script:ExitCode = 1
            if ($_.Exception.Message -eq 'Update cancelled by user.') {
                Show-TerminalState 'Update cancelled' 'Update cancelled. The current LakeSong.exe was left untouched.'
            } else {
                Show-TerminalState 'Update failed' "Update failed: $($_.Exception.Message) The current LakeSong.exe was left untouched. Error log: $ErrLog"
            }
        }
    })
    [void]$script:Form.ShowDialog()
} else {
    try {
        Invoke-Update
    }
    catch {
        Write-Host "Update failed: $($_.Exception.Message)"
        Write-Host 'The current LakeSong.exe was left untouched.'
        $script:ExitCode = 1
    }
}

Start-SelfUpdateHelper
exit $script:ExitCode
