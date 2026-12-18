<#
.SYNOPSIS
    Collects a quick health report for the local Windows PC.

.DESCRIPTION
    Read-only. Gathers the details a helpdesk usually asks for first:
    computer name, Windows version, uptime, CPU, memory, disk space,
    network addresses and recent critical errors. Prints the report and,
    if -OutFile is given, saves it as a text file to attach to a ticket.

.EXAMPLE
    .\Get-SystemReport.ps1
    .\Get-SystemReport.ps1 -OutFile "$env:USERPROFILE\Desktop\report.txt"
#>
[CmdletBinding()]
param(
    [string]$OutFile
)

$os   = Get-CimInstance Win32_OperatingSystem
$cs   = Get-CimInstance Win32_ComputerSystem
$cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1
$bios = Get-CimInstance Win32_BIOS

$uptime = (Get-Date) - $os.LastBootUpTime
$totalGB = [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
$freeGB  = [math]::Round($os.FreePhysicalMemory / 1MB, 1)

$disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
    [pscustomobject]@{
        Drive   = $_.DeviceID
        SizeGB  = [math]::Round($_.Size / 1GB, 1)
        FreeGB  = [math]::Round($_.FreeSpace / 1GB, 1)
        FreePct = if ($_.Size) { [math]::Round(100 * $_.FreeSpace / $_.Size) } else { 0 }
    }
}

$ips = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
    Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' } |
    Select-Object InterfaceAlias, IPAddress

$errors = Get-WinEvent -FilterHashtable @{ LogName = 'System'; Level = 1, 2; StartTime = (Get-Date).AddDays(-1) } `
    -MaxEvents 5 -ErrorAction SilentlyContinue |
    Select-Object TimeCreated, ProviderName, Id

$report = @"
===== System report: $($env:COMPUTERNAME)  ($(Get-Date -Format 'yyyy-MM-dd HH:mm')) =====
User          : $($env:USERDOMAIN)\$($env:USERNAME)
Model         : $($cs.Manufacturer) $($cs.Model)
Serial number : $($bios.SerialNumber)
Windows       : $($os.Caption) $($os.Version)
Uptime        : $($uptime.Days) days $($uptime.Hours) hours
CPU           : $($cpu.Name)
Memory        : $freeGB GB free of $totalGB GB

Disks:
$($disks | Format-Table -AutoSize | Out-String)
IPv4 addresses:
$($ips | Format-Table -AutoSize | Out-String)
Critical and error events in the System log (last 24 hours, newest 5):
$($errors | Format-Table -AutoSize | Out-String)
"@

$lowDisk = $disks | Where-Object { $_.FreePct -lt 10 }
if ($lowDisk) { $report += "WARNING: less than 10% free on $($lowDisk.Drive -join ', ')`n" }
if ($uptime.Days -ge 14) { $report += "TIP: this PC has not restarted in $($uptime.Days) days. A restart often fixes slowness.`n" }

Write-Output $report
if ($OutFile) {
    $report | Out-File -FilePath $OutFile -Encoding utf8
    Write-Output "Saved to $OutFile"
}
