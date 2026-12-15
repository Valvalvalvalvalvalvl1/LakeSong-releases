Option Explicit
' LakeSong Updater launcher. Double-click this file: only the small
' LakeSong Updater window appears, with no cmd or PowerShell console.
' Keep LakeSong-Updater.vbs, LakeSong-Updater.bat, and
' LakeSong-Updater.ps1 in the same folder as LakeSong.exe.
Dim shell, fso, folder, command, i, logFile, buildNumber, conhostPath, osItems, osItem
On Error Resume Next
Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
folder = fso.GetParentFolderName(WScript.ScriptFullName)
buildNumber = 0
Set osItems = GetObject("winmgmts:\\.\root\cimv2").ExecQuery("SELECT BuildNumber FROM Win32_OperatingSystem")
For Each osItem In osItems
    buildNumber = CLng(osItem.BuildNumber)
Next
Err.Clear
conhostPath = shell.ExpandEnvironmentStrings("%SystemRoot%") & "\System32\conhost.exe"
command = "powershell -STA -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & folder & "\LakeSong-Updater.ps1"""
' Windows build 22000+ supports conhost --headless. It prevents
' powershell.exe creating a visible console before -WindowStyle
' Hidden applies. Older Windows keeps the previous launch path;
' the script also hides a solely-owned console immediately.
If buildNumber >= 22000 And fso.FileExists(conhostPath) Then
    command = """" & conhostPath & """ --headless " & command
End If
For i = 0 To WScript.Arguments.Count - 1
    command = command & " " & WScript.Arguments(i)
Next
' Window style 1 (normal) is deliberate: style 0 (hidden) can be
' inherited by the first WinForms window, leaving no visible GUI
' and no process. Headless/hidden console handling above hides
' only the console; the form forces itself normal and foreground.
shell.Run command, 1, False
If Err.Number <> 0 Then
    Set logFile = fso.OpenTextFile(folder & "\lakesong-updater.log", 8, True)
    logFile.WriteLine Now & " VBS launch failed: " & Err.Number & " " & Err.Description
    logFile.Close
    MsgBox "LakeSong Updater could not start. Details are in lakesong-updater.log beside LakeSong.exe.", vbExclamation, "LakeSong Updater"
End If
