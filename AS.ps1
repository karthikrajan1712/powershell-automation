<#
.SYNOPSIS
    Retrieves basic system health metrics (CPU, Memory, and Disk space).

.DESCRIPTION
    This sample script checks the local computer's operating system details,
    uptime, available memory, and free disk space on the C: drive, outputting
    the results as a clean custom object.

.PARAMETER DriveLetter
    The drive letter to check for free disk space. Defaults to 'C'.

.EXAMPLE
    .\Get-SystemHealth.ps1
    Checks system health using the default C: drive.

.EXAMPLE
    .\Get-SystemHealth.ps1 -DriveLetter D
    Checks system health and evaluates free space on the D: drive.
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidatePattern('^[A-Za-z]$')]
    [string]$DriveLetter = 'C'
)


try {
    # Gather OS and Memory details
    $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
    $uptime = (Get-Date) - $os.LastBootUpTime
    $freeMemGB = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
    $totalMemGB = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
    # Gather CPU details
    $cpuLoad = [math]::Round((Get-Counter '\Processor(_Total)\% Processor Time' -SampleInterval 1 -MaxSamples 2 -ErrorAction Stop).CounterSamples[-1].CookedValue, 1)

    # Gather Disk details
    $disk = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DeviceID='$($DriveLetter.ToUpper()):'" -ErrorAction Stop
    if (-not $disk) {
        throw "Drive $($DriveLetter.ToUpper()): was not found."
    }
    $freeDiskGB = [math]::Round($disk.FreeSpace / 1GB, 2)
    $totalDiskGB = [math]::Round($disk.Size / 1GB, 2)

    # Output structured result
    [PSCustomObject]@{
        ComputerName   = $env:COMPUTERNAME
        CpuLoadPercent = "$cpuLoad %"
        OSVersion      = $os.Caption
        UptimeDays     = [math]::Round($uptime.TotalDays, 1)
        MemoryFreeGB   = "$freeMemGB / $totalMemGB GB"
        DiskDrive      = "$($DriveLetter.ToUpper()):"
        DiskFreeGB     = "$freeDiskGB / $totalDiskGB GB"
        CheckedAt      = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    }
}
catch {
    Write-Error "Failed to retrieve system health metrics: $_"
}
