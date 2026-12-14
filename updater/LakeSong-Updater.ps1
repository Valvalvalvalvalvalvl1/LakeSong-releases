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
    $script:DragOffset = $null
    $script:ResizeStart = $null

    $script:Form = New-Object System.Windows.Forms.Form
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
    # White/black raised bevel around the window body (decorative).
    $script:Form.Add_Paint({
        param($sender, $e)
        $r = $script:Form.ClientRectangle
        $e.Graphics.DrawRectangle([System.Drawing.Pens]::White, 0, 0, $r.Width - 1, $r.Height - 1)
        $e.Graphics.DrawRectangle([System.Drawing.Pens]::Black, 1, 1, $r.Width - 3, $r.Height - 3)
    })

    # Title strip: teal-to-sky gradient (decorative paint), white
    # title text, gray native glyph buttons.
    $script:TitlePanel = New-Object System.Windows.Forms.Panel
    $script:TitlePanel.Location = New-Object System.Drawing.Point(4, 4)
    $script:TitlePanel.Size = New-Object System.Drawing.Size(512, 30)
    $script:TitlePanel.Anchor = 'Top, Left, Right'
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
    $script:Form.Controls.Add($script:TitlePanel)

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
    $script:MinimizeButton.Add_Click({ $script:Form.WindowState = 'Minimized' })
    $script:MaximizeButton = New-TitleButton ([char]0x25A1) 'Maximize updater window' 'Enlarges the LakeSong Updater window to its maximum capped size. It never fills the whole screen.' 454 6
    $script:MaximizeButton.Add_Click({
        if ($script:Win98Maximized) {
            $script:Form.ClientSize = $script:Win98NormalSize
            $script:Win98Maximized = $false
            $script:MaximizeButton.AccessibleName = 'Maximize updater window'
        } else {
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

    # Orange error accent bar, hidden unless an error is shown.
    $script:ErrorAccent = New-Object System.Windows.Forms.Panel
    $script:ErrorAccent.BackColor = $Orange
    $script:ErrorAccent.Location = New-Object System.Drawing.Point(16, 42)
    $script:ErrorAccent.Size = New-Object System.Drawing.Size(8, 44)
    $script:ErrorAccent.TabStop = $false
    $script:ErrorAccent.Visible = $false
    $script:ErrorAccent.AccessibleName = 'Error indicator'
    $script:ErrorAccent.AccessibleDescription = 'Orange bar shown only when an error occurred. The error is also given as text.'
    $script:Form.Controls.Add($script:ErrorAccent)

    $script:StatusLabel = New-Object System.Windows.Forms.Label
    $script:StatusLabel.Text = 'Checking for Updates'
    $script:StatusLabel.AccessibleName = 'Update status: Checking for Updates'
    $script:StatusLabel.AccessibleDescription = 'Current update status.'
    $script:StatusLabel.TabIndex = 0
    $script:StatusLabel.TabStop = $false
    $script:StatusLabel.Anchor = 'Top, Left, Right'
    $script:StatusLabel.Font = New-Object System.Drawing.Font('Tahoma', 16, [System.Drawing.FontStyle]::Bold)
    $script:StatusLabel.ForeColor = $Black
    $script:StatusLabel.BackColor = $Gray
    $script:StatusLabel.Location = New-Object System.Drawing.Point(32, 46)
    $script:StatusLabel.Size = New-Object System.Drawing.Size(456, 34)
    $script:StatusLabel.UseMnemonic = $false
    $script:Form.Controls.Add($script:StatusLabel)

    $script:VersionLabel = New-Object System.Windows.Forms.Label
    $script:VersionLabel.Text = ''
    $script:VersionLabel.AccessibleName = 'Latest version: not known yet'
    $script:VersionLabel.AccessibleDescription = 'Latest LakeSong version found by the updater.'
    $script:VersionLabel.TabIndex = 1
    $script:VersionLabel.TabStop = $false
    $script:VersionLabel.Anchor = 'Top, Left, Right'
    $script:VersionLabel.ForeColor = $Black
    $script:VersionLabel.BackColor = $Gray
    $script:VersionLabel.Location = New-Object System.Drawing.Point(32, 84)
    $script:VersionLabel.Size = New-Object System.Drawing.Size(456, 22)
    $script:VersionLabel.UseMnemonic = $false
    $script:Form.Controls.Add($script:VersionLabel)

    # Sunken white track panel behind the native ProgressBar.
    $script:ProgressTrack = New-Object System.Windows.Forms.Panel
    $script:ProgressTrack.BorderStyle = 'Fixed3D'
    $script:ProgressTrack.BackColor = $White
    $script:ProgressTrack.Location = New-Object System.Drawing.Point(28, 112)
    $script:ProgressTrack.Size = New-Object System.Drawing.Size(464, 34)
    $script:ProgressTrack.Anchor = 'Top, Left, Right'
    $script:ProgressTrack.TabStop = $false
    $script:ProgressTrack.AccessibleName = 'Progress track'
    $script:ProgressTrack.AccessibleDescription = 'Sunken track containing the update progress bar.'
    $script:Form.Controls.Add($script:ProgressTrack)

    # Native ProgressBar, segmented green blocks: screen readers
    # get name, role, and value; percent/MB text is not color alone.
    $script:ProgressBar = New-Object System.Windows.Forms.ProgressBar
    $script:ProgressBar.AccessibleName = 'Update download progress'
    $script:ProgressBar.AccessibleDescription = 'Checking for updates. Progress is not measured yet.'
    $script:ProgressBar.AccessibleRole = 'ProgressBar'
    $script:ProgressBar.Location = New-Object System.Drawing.Point(4, 4)
    $script:ProgressBar.Size = New-Object System.Drawing.Size(452, 22)
    $script:ProgressBar.Anchor = 'Top, Left, Right'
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
    $script:DetailLabel.Anchor = 'Top, Bottom, Left, Right'
    $script:DetailLabel.ForeColor = $Black
    $script:DetailLabel.BackColor = $Gray
    $script:DetailLabel.Location = New-Object System.Drawing.Point(32, 154)
    $script:DetailLabel.Size = New-Object System.Drawing.Size(456, 72)
    $script:DetailLabel.UseMnemonic = $false
    $script:Form.Controls.Add($script:DetailLabel)

    $script:CancelButton = New-Object System.Windows.Forms.Button
    $script:CancelButton.Text = '&Cancel.'
    $script:CancelButton.AccessibleName = 'Cancel update (Alt+C)'
    $script:CancelButton.AccessibleDescription = 'Cancels checking or downloading. The current LakeSong.exe is left untouched.'
    $script:CancelButton.Location = New-Object System.Drawing.Point(388, 240)
    $script:CancelButton.Size = New-Object System.Drawing.Size(104, 36)
    $script:CancelButton.Anchor = 'Bottom, Right'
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
    $script:Form.Controls.Add($script:CancelButton)
    $script:Form.CancelButton = $script:CancelButton
    $script:Form.AcceptButton = $null

    $script:CloseButton = New-Object System.Windows.Forms.Button
    $script:CloseButton.Text = 'C&lose.'
    $script:CloseButton.AccessibleName = 'Close updater (Alt+L)'
    $script:CloseButton.AccessibleDescription = 'Closes the LakeSong Updater window.'
    $script:CloseButton.Location = New-Object System.Drawing.Point(388, 240)
    $script:CloseButton.Size = New-Object System.Drawing.Size(104, 36)
    $script:CloseButton.Anchor = 'Bottom, Right'
    $script:CloseButton.TabIndex = 4
    $script:CloseButton.TabStop = $true
    $script:CloseButton.FlatStyle = 'Popup'
    $script:CloseButton.UseVisualStyleBackColor = $false
    $script:CloseButton.BackColor = $Gray
    $script:CloseButton.ForeColor = $Black
    $script:CloseButton.Font = New-Object System.Drawing.Font('Tahoma', 11)
    $script:CloseButton.Visible = $false
    $script:CloseButton.Add_Click({ $script:Form.Close() })
    $script:Form.Controls.Add($script:CloseButton)

    # Resize grip (mouse only; keyboard users use the maximize
    # button). Window size stays within the minimum/maximum cap.
    $script:ResizeGrip = New-Object System.Windows.Forms.Panel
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

function Wait-Task($Task) {
    while (-not $Task.IsCompleted) {
        if ($script:CancelRequested) { throw 'Update cancelled by user.' }
        Pump-Ui
        Start-Sleep -Milliseconds 40
    }
    if ($Task.IsFaulted) { throw $Task.Exception.InnerException }
    if ($Task.IsCanceled) { throw 'Update cancelled by user.' }
    return $Task.Result
}

function Download-File($Url, $OutFile, $ExpectedSize, $ShowProgress) {
    # Real progress via HttpClient stream; partial file removed by caller
    # on cancel/failure. Redirects (GitHub release assets) are followed
    # by the default handler.
    Add-Type -AssemblyName System.Net.Http
    $Client = New-Object System.Net.Http.HttpClient
    $Client.DefaultRequestHeaders.UserAgent.ParseAdd('LakeSong-Updater')
    $Client.Timeout = [TimeSpan]::FromMinutes(30)
    try {
        $Response = Wait-Task ($Client.GetAsync($Url, [System.Net.Http.HttpCompletionOption]::ResponseHeadersRead))
        try {
            $Response.EnsureSuccessStatusCode() | Out-Null
            $Total = $ExpectedSize
            if ($Response.Content.Headers.ContentLength) {
                $Total = [int64]$Response.Content.Headers.ContentLength
            }
            $InStream = Wait-Task ($Response.Content.ReadAsStreamAsync())
            $OutStream = [System.IO.File]::Create($OutFile)
            try {
                $Buffer = New-Object byte[] 81920
                [int64]$Downloaded = 0
                while ($true) {
                    if ($script:CancelRequested) { throw 'Update cancelled by user.' }
                    $Read = Wait-Task ($InStream.ReadAsync($Buffer, 0, $Buffer.Length))
                    if ($Read -le 0) { break }
                    $OutStream.Write($Buffer, 0, $Read)
                    $Downloaded += $Read
                    if ($ShowProgress -and $Total -gt 0) {
                        $Percent = [int][Math]::Floor($Downloaded * 100 / $Total)
                        if ($Percent -ne $script:LastShownPercent) {
                            $script:LastShownPercent = $Percent
                            $Detail = '{0}%  -  {1:0.0} MB of {2:0.0} MB' -f $Percent, ($Downloaded / 1MB), ($Total / 1MB)
                            Set-ProgressPercent $Percent $Detail
                        } else {
                            Pump-Ui
                        }
                    } else {
                        Pump-Ui
                    }
                }
            } finally {
                $OutStream.Dispose()
                $InStream.Dispose()
            }
        } finally {
            $Response.Dispose()
        }
    } finally {
        $Client.Dispose()
    }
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
        Download-File $UpdaterZipUrl $TempUpdaterZip 0 $false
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

function Invoke-Update {
    $script:Busy = $true
    try {
        if (-not $CheckOnly) {
            Stage-UpdaterSelfUpdate
        }
        Set-Status 'Checking for Updates' "Checking github.com/$Repo for the latest version."
        Set-ProgressMarquee
        Download-File $ManifestUrl $TempManifest 0 $false
        $Manifest = Get-Content -Path $TempManifest -Raw | ConvertFrom-Json
        Remove-Item $TempManifest -Force -ErrorAction SilentlyContinue
        if (-not $Manifest.version -or -not $Manifest.sha256) {
            throw 'The update information was incomplete. Nothing was changed.'
        }
        Set-Version "$($Manifest.version)"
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
            Set-ProgressPercent 0 '0%  -  0.0 MB'
            if (Test-Path $TempExe) { Remove-Item $TempExe -Force }
            Download-File $ExeUrl $TempExe ([int64]$Manifest.size) $true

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
            Move-Item $TempExe $ExePath -Force
            $Manifest | ConvertTo-Json | Set-Content -Path $VersionPath -Encoding UTF8
            Set-ProgressPercent 100 "LakeSong updated to $($Manifest.version)."
        }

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
        Announce-Accessible 'LakeSong Updater. Checking for Updates.' $false
        $script:LastAnnouncedStatus = 'Checking for Updates'
        try {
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
