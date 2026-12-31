'=============================================================
' Campus portal auto-login - silent launcher (logon task)
'
' Called by the Portal-AutoLogin scheduled task:
'   wscript.exe //B //Nologo "D:\codex\PortalAutoLogin\AutoLogin.vbs"
'
' Runs AutoLogin.ps1 hidden and returns its exit code to Task Scheduler.
' This file is pure ASCII on purpose: wscript reads .vbs as ANSI,
' so any non-ASCII text here would be garbled.
'=============================================================
Option Explicit

Dim fso, shell, baseDir, ps1, cmd, exitCode

Set fso   = CreateObject("Scripting.FileSystemObject")
Set shell = CreateObject("WScript.Shell")

baseDir = fso.GetParentFolderName(WScript.ScriptFullName)
ps1     = baseDir & "\AutoLogin.ps1"

If Not fso.FileExists(ps1) Or Not fso.FolderExists(baseDir & "\lib") Then
    WScript.Quit 1
End If

shell.CurrentDirectory = baseDir

cmd = "powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & ps1 & """"

On Error Resume Next
exitCode = shell.Run(cmd, 0, True)
If Err.Number <> 0 Then WScript.Quit 1
WScript.Quit exitCode
