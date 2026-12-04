Option Explicit

Dim shell, fso, folder, url, nodeExe, tempPath, tempFile, cmd, i
Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
folder = fso.GetParentFolderName(WScript.ScriptFullName)
url = "http://127.0.0.1:8787/"
shell.CurrentDirectory = folder

Function ViewerReady()
  On Error Resume Next
  Dim request
  Set request = CreateObject("WinHttp.WinHttpRequest.5.1")
  request.SetTimeouts 500, 500, 800, 1000
  request.Open "GET", url, False
  request.Send
  ViewerReady = (Err.Number = 0 And request.Status = 200)
  Err.Clear
  Set request = Nothing
  On Error GoTo 0
End Function

If Not ViewerReady() Then
  nodeExe = ""
  If fso.FileExists(shell.ExpandEnvironmentStrings("%ProgramFiles%") & "\nodejs\node.exe") Then
    nodeExe = shell.ExpandEnvironmentStrings("%ProgramFiles%") & "\nodejs\node.exe"
  ElseIf fso.FileExists(shell.ExpandEnvironmentStrings("%LocalAppData%") & "\Programs\nodejs\node.exe") Then
    nodeExe = shell.ExpandEnvironmentStrings("%LocalAppData%") & "\Programs\nodejs\node.exe"
  ElseIf fso.FileExists(shell.ExpandEnvironmentStrings("%ProgramFiles(x86)%") & "\nodejs\node.exe") Then
    nodeExe = shell.ExpandEnvironmentStrings("%ProgramFiles(x86)%") & "\nodejs\node.exe"
  Else
    tempPath = fso.BuildPath(fso.GetSpecialFolder(2), "granitestack-node-path.txt")
    If fso.FileExists(tempPath) Then fso.DeleteFile tempPath, True
    cmd = shell.ExpandEnvironmentStrings("%ComSpec%") & " /c where node.exe > """ & tempPath & """ 2>nul"
    shell.Run cmd, 0, True
    If fso.FileExists(tempPath) Then
      Set tempFile = fso.OpenTextFile(tempPath, 1, False)
      If Not tempFile.AtEndOfStream Then nodeExe = Trim(tempFile.ReadLine)
      tempFile.Close
      fso.DeleteFile tempPath, True
    End If
  End If

  If nodeExe = "" Or Not fso.FileExists(nodeExe) Then
    MsgBox "Node.js could not be found. Install Node.js 18 or newer, then run this launcher again.", vbExclamation, "GraniteStack Log Viewer"
    WScript.Quit 1
  End If

  shell.Run """" & nodeExe & """ """ & fso.BuildPath(folder, "server.js") & """", 0, False

  For i = 1 To 30
    WScript.Sleep 500
    If ViewerReady() Then Exit For
  Next

  If Not ViewerReady() Then
    MsgBox "The Log Viewer did not become ready. Check whether port 8787 is already used or Node.js failed to start.", vbExclamation, "GraniteStack Log Viewer"
    WScript.Quit 1
  End If
End If

shell.Run """" & url & """", 1, False
