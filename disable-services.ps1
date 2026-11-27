#requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param([switch]$IncludeFeatureServices)

if (-not $WhatIfPreference) {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = [Security.Principal.WindowsPrincipal]::new($identity)
        $isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } finally {
        $identity.Dispose()
    }
    if (-not $isAdmin) {
        Write-Error 'Open PowerShell as Administrator to apply changes, or use -WhatIf to preview.'
        exit 1
    }
}

$serviceNames = @('DiagTrack', 'dmwappushservice')
if ($IncludeFeatureServices) {
    $serviceNames += @(
        'WerSvc', 'SysMain', 'WSearch', 'RemoteRegistry', 'TermService',
        'RoutingAndRemoteAccess', 'SharedAccess', 'XblAuthManager', 'XblGameSave',
        'XboxNetApiSvc', 'XboxGipSvc', 'bthserv', 'lfsvc', 'MapsBroker', 'FrameServer',
        'WbioSrvc', 'SCardSvr', 'SensorService', 'PhoneSvc', 'Fax', 'CscService',
        'RetailDemo', 'Spooler', 'WpnService', 'DPS', 'wisvc', 'SessionEnv'
    )
}

$servicesDisabled = 0
$tasksDisabled = 0
$skipped = 0
$failed = 0

try {
    $services = Get-Service -ErrorAction Stop
} catch {
    Write-Error "Could not enumerate services: $_"
    exit 1
}

foreach ($name in $serviceNames) {
    $service = $services | Where-Object { $_.Name -eq $name }
    if (-not $service) {
        Write-Host "Skipped service $name (unavailable)."
        $skipped++
        continue
    }

    $stoppedByOptimizer = $false
    try {
        if ($service.Status -eq 'Stopped' -and $service.StartType -eq 'Disabled') {
            Write-Host "Skipped service $name (already stopped and disabled)."
            $skipped++
            continue
        }
        if ($PSCmdlet.ShouldProcess($name, 'Stop service and disable startup')) {
            if ($service.Status -ne 'Stopped') {
                Stop-Service -InputObject $service -ErrorAction Stop
                $stoppedByOptimizer = $true
            }
            if ($service.StartType -ne 'Disabled') {
                Set-Service -Name $name -StartupType Disabled -ErrorAction Stop
            }
            Write-Host "Stopped and disabled service $name." -ForegroundColor Green
            $servicesDisabled++
        }
    } catch {
        if ($stoppedByOptimizer) {
            Write-Warning "Stopped service $name, but disabling startup failed. $_"
        } else {
            Write-Warning "Could not stop and disable service $name. $_"
        }
        $failed++
    }
}

try {
    $tasks = Get-ScheduledTask -ErrorAction Stop | Where-Object {
        $_.TaskPath -eq '\Microsoft\Windows\Customer Experience Improvement Program\' -and
        $_.TaskName -in @('Consolidator', 'KernelCeipTask', 'UsbCeip')
    }
    foreach ($task in $tasks) {
        $taskId = $task.TaskPath + $task.TaskName
        if ($task.State -eq 'Disabled') {
            Write-Host "Skipped task $taskId (already disabled)."
            $skipped++
            continue
        }
        try {
            if ($PSCmdlet.ShouldProcess($taskId, 'Disable scheduled task')) {
                Disable-ScheduledTask -InputObject $task -ErrorAction Stop | Out-Null
                Write-Host "Disabled task $taskId." -ForegroundColor Green
                $tasksDisabled++
            }
        } catch {
            Write-Warning "Could not disable task $taskId. $_"
            $failed++
        }
    }
} catch {
    Write-Warning "Could not enumerate scheduled tasks. $_"
    $failed++
}

Write-Host "Services stopped and disabled: $servicesDisabled. Tasks disabled: $tasksDisabled. Skipped: $skipped. Failures: $failed."
if ($failed -gt 0) {
    exit 1
}
