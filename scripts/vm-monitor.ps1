# Auto-detect Claude MSIX package path (publisher ID varies, find it dynamically)
$Local = "$env:LOCALAPPDATA\Claude-3p\vm_bundles\claudevm.bundle"
$PkgBase = "$env:LOCALAPPDATA\Packages"
$Pkg = $null

# Find the Claude package directory
if (Test-Path $PkgBase) {
    $claudeDir = Get-ChildItem $PkgBase -Directory -Filter "Claude_*" | Select-Object -First 1
    if ($claudeDir) {
        $Pkg = Join-Path $claudeDir.FullName "LocalCache\Roaming\Claude-3p\vm_bundles\claudevm.bundle"
    }
}

# Fallback: try known publisher IDs
if (-not $Pkg -or -not (Test-Path (Split-Path $Pkg -Parent))) {
    $fallbacks = @(
        "$env:LOCALAPPDATA\Packages\Claude_pzs8sxrjxfjjc\LocalCache\Roaming\Claude-3p\vm_bundles\claudevm.bundle"
    )
    foreach ($fb in $fallbacks) {
        if (Test-Path (Split-Path $fb -Parent)) {
            $Pkg = $fb
            break
        }
    }
}

if (-not $Pkg) {
    Write-Host "ERROR: Could not find Claude package path"
    exit 1
}

# Ensure target directory exists
$PkgDir = Split-Path $Pkg -Parent
if (-not (Test-Path $PkgDir)) {
    New-Item -ItemType Directory -Path $PkgDir -Force | Out-Null
}

while ($true) {
    if (Test-Path $Local) {
        # Remove stale flag files that block retry
        $flag = Join-Path $Local '.auto_reinstall_attempted'
        if (Test-Path $flag) { Remove-Item $flag -Force }

        # Hardlink all files to Package path
        Get-ChildItem $Local -File | Where-Object { $_.Name -notlike '.auto_*' -and $_.Name -notlike '.wvm-tmp-*' } | ForEach-Object {
            $dst = Join-Path $Pkg $_.Name
            if (-not (Test-Path $dst)) {
                try {
                    New-Item -ItemType HardLink -Path $dst -Target $_.FullName -Force -ErrorAction Stop | Out-Null
                } catch { }
            }
        }
    }
    Start-Sleep -Milliseconds 500
}
