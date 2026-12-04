Option Explicit
On Error Resume Next
Dim request
Set request = CreateObject("WinHttp.WinHttpRequest.5.1")
request.SetTimeouts 500, 500, 1000, 1000
request.Open "POST", "http://127.0.0.1:8787/api/stop", False
request.Send
If Err.Number <> 0 Then
  MsgBox "The Log Viewer server is not running, or it could not be reached.", vbInformation, "GraniteStack Log Viewer"
ElseIf request.Status = 200 Then
  MsgBox "GraniteStack Log Viewer server stopped.", vbInformation, "GraniteStack Log Viewer"
Else
  MsgBox "Could not stop the server (HTTP " & request.Status & ").", vbExclamation, "GraniteStack Log Viewer"
End If
