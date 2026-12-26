Option Explicit

Dim shell, files, env, index, cmd
Set shell = CreateObject("WScript.Shell")
Set files = CreateObject("Scripting.FileSystemObject")
shell.CurrentDirectory = files.GetParentFolderName(WScript.ScriptFullName)

If Not files.FileExists(".venv\Scripts\python.exe") Then
    MsgBox "Project Python was not found in .venv\Scripts\python.exe.", vbExclamation, "OAS"
    WScript.Quit 1
End If

' Pass arguments without interpolating them into the hidden CMD command.
Set env = shell.Environment("Process")
env("OAS_GUI_HIDDEN_ARG_COUNT") = CStr(WScript.Arguments.Count)
For index = 0 To WScript.Arguments.Count - 1
    env("OAS_GUI_HIDDEN_ARG_" & index) = WScript.Arguments(index)
Next

cmd = shell.ExpandEnvironmentStrings("%SystemRoot%\System32\cmd.exe")
shell.Run """" & cmd & """ /d /v:off /c .\start-gui.bat", 0, False
