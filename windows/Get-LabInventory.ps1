<#
.SYNOPSIS
    Builds a hardware inventory of many lab or office PCs into one CSV file.

.DESCRIPTION
    Read-only. Reads a text file with one computer name per line, asks each
    PC for its model, serial number, CPU, memory, disk and Windows version,
    and writes one row per PC. Offline PCs are listed as "Offline" so you
    know which ones to visit. Useful for audits of a computer lab.

    Needs admin rights on the target PCs and WinRM/remote CIM enabled
    (the default on domain-joined Windows machines).

.EXAMPLE
    .\Get-LabInventory.ps1 -ComputerList .\lab-pcs.txt -OutFile .\inventory.csv
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$ComputerList,
    [string]$OutFile = '.\inventory.csv'
)

$names = Get-Content -Path $ComputerList | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith('#') }
$i = 0
$rows = foreach ($name in $names) {
    $i++
    Write-Progress -Activity 'Collecting inventory' -Status $name -PercentComplete (100 * $i / $names.Count)
    if (-not (Test-Connection -ComputerName $name -Count 1 -Quiet)) {
        [pscustomobject]@{ Computer = $name; Status = 'Offline' }
        continue
    }
    try {
        $s    = New-CimSession -ComputerName $name -ErrorAction Stop
        $cs   = Get-CimInstance -CimSession $s Win32_ComputerSystem
        $os   = Get-CimInstance -CimSession $s Win32_OperatingSystem
        $cpu  = Get-CimInstance -CimSession $s Win32_Processor | Select-Object -First 1
        $bios = Get-CimInstance -CimSession $s Win32_BIOS
        $c    = Get-CimInstance -CimSession $s Win32_LogicalDisk -Filter "DeviceID='C:'"
        Remove-CimSession $s
        [pscustomobject]@{
            Computer  = $name
            Status    = 'OK'
            Model     = "$($cs.Manufacturer) $($cs.Model)"
            Serial    = $bios.SerialNumber
            CPU       = $cpu.Name
            RamGB     = [math]::Round($cs.TotalPhysicalMemory / 1GB)
            CDiskGB   = [math]::Round($c.Size / 1GB)
            CFreeGB   = [math]::Round($c.FreeSpace / 1GB)
            Windows   = "$($os.Caption) $($os.Version)"
            LastBoot  = $os.LastBootUpTime
        }
    } catch {
        [pscustomobject]@{ Computer = $name; Status = "Error: $($_.Exception.Message)" }
    }
}

$rows | Export-Csv -Path $OutFile -NoTypeInformation -Encoding utf8
$offline = @($rows | Where-Object Status -ne 'OK').Count
Write-Output "Saved $($rows.Count) PCs to $OutFile ($offline offline or with errors)."
