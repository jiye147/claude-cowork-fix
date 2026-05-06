Dim shell, localAppData, psPath
Set shell = CreateObject("Wscript.Shell")
localAppData = shell.ExpandEnvironmentStrings("%LOCALAPPDATA%")
psPath = localAppData & "\Claude-3p\scripts\vm-monitor.ps1"
shell.Run "powershell -NoProfile -WindowStyle Hidden -File """ & psPath & """", 0, False
