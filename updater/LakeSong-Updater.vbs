Option Explicit
' LakeSong Updater launcher. Double-click this file: only the small
' LakeSong Updater window appears, with no cmd or PowerShell console.
' Keep LakeSong-Updater.vbs, LakeSong-Updater.bat, and
' LakeSong-Updater.ps1 in the same folder as LakeSong.exe.
Dim shell, fso, folder, command, i
Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
folder = fso.GetParentFolderName(WScript.ScriptFullName)
command = "powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & folder & "\LakeSong-Updater.ps1"""
For i = 0 To WScript.Arguments.Count - 1
    command = command & " " & WScript.Arguments(i)
Next
shell.Run command, 0, False
