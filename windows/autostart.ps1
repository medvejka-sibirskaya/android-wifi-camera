# Autostart of the receiver for the current user (HKCU Run, no administrator rights).
# Install:  powershell -NoProfile -ExecutionPolicy Bypass -File autostart.ps1
# Remove:   powershell -NoProfile -ExecutionPolicy Bypass -File autostart.ps1 -Remove
param([switch]$Remove)
$ErrorActionPreference = 'Stop'
$name = 'Wi-Fi Camera Receiver'
$runKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$desktop = Join-Path $PSScriptRoot 'desktop.py'
$pythonw = Join-Path $PSScriptRoot 'work\runtime\Scripts\pythonw.exe'
# Prefer the bundled runtime for a windowless start; fall back to the py launcher.
if (Test-Path $pythonw) {
    $value = '"{0}" -B "{1}"' -f $pythonw, $desktop
} else {
    $value = 'pyw.exe -3 -B "{0}"' -f $desktop
}
if ($Remove) {
    Remove-ItemProperty -Path $runKey -Name $name -ErrorAction SilentlyContinue
    Write-Output 'Autostart removed.'
} else {
    if (-not (Test-Path $desktop) -or -not (Test-Path (Join-Path $PSScriptRoot 'receiver.py'))) {
        throw 'Run this script from the windows folder of the unpacked receiver.'
    }
    # desktop.py detects an already running receiver and only opens the panel,
    # so logging in twice never starts two receivers on port 8765.
    if (Get-ItemProperty -Path $runKey -Name $name -ErrorAction SilentlyContinue) {
        Set-ItemProperty -Path $runKey -Name $name -Value $value
    } else {
        New-ItemProperty -Path $runKey -Name $name -Value $value -PropertyType String | Out-Null
    }
    Write-Output "Autostart on login enabled for this user: $value"
}
