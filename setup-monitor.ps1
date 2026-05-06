# Claude Cowork VM Monitor Setup (no admin required)
# Run this after setup-hyperv.bat + restart

$scriptDir = "$env:LOCALAPPDATA\Claude-3p\scripts"
$startupDir = [Environment]::GetFolderPath('Startup')

# Create scripts directory
New-Item -ItemType Directory -Path $scriptDir -Force | Out-Null

# Write the monitor script
@'
$Local = "$env:LOCALAPPDATA\Claude-3p\vm_bundles\claudevm.bundle"
$PkgBase = "$env:LOCALAPPDATA\Packages"
$Pkg = $null
if (Test-Path $PkgBase) {
    $claudeDir = Get-ChildItem $PkgBase -Directory -Filter "Claude_*" | Select-Object -First 1
    if ($claudeDir) {
        $Pkg = Join-Path $claudeDir.FullName "LocalCache\Roaming\Claude-3p\vm_bundles\claudevm.bundle"
    }
}
if (-not $Pkg) { exit 1 }

$PkgDir = Split-Path $Pkg -Parent
if (-not (Test-Path $PkgDir)) { New-Item -ItemType Directory -Path $PkgDir -Force | Out-Null }

while ($true) {
    if (Test-Path $Local) {
        $flag = Join-Path $Local '.auto_reinstall_attempted'
        if (Test-Path $flag) { Remove-Item $flag -Force }
        Get-ChildItem $Local -File | Where-Object { $_.Name -notlike '.auto_*' -and $_.Name -notlike '.wvm-tmp-*' } | ForEach-Object {
            $dst = Join-Path $Pkg $_.Name
            if (-not (Test-Path $dst)) {
                try { New-Item -ItemType HardLink -Path $dst -Target $_.FullName -Force -ErrorAction Stop | Out-Null } catch {}
            }
        }
    }
    Start-Sleep -Milliseconds 500
}
'@ | Out-File -FilePath "$scriptDir\vm-monitor.ps1" -Encoding UTF8 -Force

# Write the startup VBS
@"
Dim shell, localAppData, psPath
Set shell = CreateObject("Wscript.Shell")
localAppData = shell.ExpandEnvironmentStrings("%LOCALAPPDATA%")
psPath = localAppData & "\Claude-3p\scripts\vm-monitor.ps1"
shell.Run "powershell -NoProfile -WindowStyle Hidden -File """ & psPath & """", 0, False
"@ | Out-File -FilePath "$startupDir\claude-vm-monitor.vbs" -Encoding UTF8 -Force

# Start monitor now
Start-Process powershell -ArgumentList "-NoProfile -WindowStyle Hidden -File `"$scriptDir\vm-monitor.ps1`"" -WindowStyle Hidden

Write-Host "Monitor installed and running. Cowork VM hardlinks will be maintained automatically."
