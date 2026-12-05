$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$target = Join-Path $root "VStumpers.html"

if (-not (Test-Path $target)) { throw "missing $target" }

$global:vsSync = Join-Path $root "sync.cmd"
$global:vsLast = [datetime]::MinValue

$action = {
    $now = [datetime]::UtcNow
    if (($now - $global:vsLast).TotalSeconds -lt 2) { return }
    $global:vsLast = $now
    Start-Sleep -Milliseconds 900
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c", "`"$global:vsSync`"" -WindowStyle Hidden
}

$fsw = New-Object System.IO.FileSystemWatcher
$fsw.Path = $root
$fsw.Filter = "VStumpers.html"
$fsw.NotifyFilter = [System.IO.NotifyFilters]::LastWrite -bor [System.IO.NotifyFilters]::Size
$fsw.EnableRaisingEvents = $true

Register-ObjectEvent $fsw Changed -Action $action | Out-Null
Register-ObjectEvent $fsw Created -Action $action | Out-Null
Register-ObjectEvent $fsw Renamed -Action $action | Out-Null

Write-Host "watching $target"
Write-Host "ctrl+c to stop"

try {
    while ($true) { Start-Sleep -Seconds 5 }
} finally {
    $fsw.EnableRaisingEvents = $false
    $fsw.Dispose()
    Get-EventSubscriber | Unregister-Event
}
