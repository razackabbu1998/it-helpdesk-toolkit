<#
.SYNOPSIS
    Step-by-step network check for "the internet is not working" tickets.

.DESCRIPTION
    Read-only. Works from the inside out so the first failing step shows
    where the problem is:
      1. Is a network adapter up?
      2. Does the PC have a valid IP address (not 169.254.x.x)?
      3. Can it reach the default gateway (router)?
      4. Does DNS resolve a name?
      5. Can it reach a website over HTTPS?

.EXAMPLE
    .\Test-NetworkHealth.ps1
    .\Test-NetworkHealth.ps1 -TestHost www.example.com
#>
[CmdletBinding()]
param(
    [string]$TestHost = 'www.google.com'
)

function Show-Step($Number, $Name, $Ok, $Detail) {
    $mark = if ($Ok) { 'PASS' } else { 'FAIL' }
    $color = if ($Ok) { 'Green' } else { 'Red' }
    Write-Host ("[{0}] Step {1}: {2} - {3}" -f $mark, $Number, $Name, $Detail) -ForegroundColor $color
}

$up = Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object Status -eq 'Up'
Show-Step 1 'Network adapter' ([bool]$up) ($(if ($up) { ($up.Name -join ', ') } else { 'no adapter is connected. Check the cable or Wi-Fi switch.' }))
if (-not $up) { return }

$config = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway -and $_.NetAdapter.Status -eq 'Up' } | Select-Object -First 1
$ip = @($config.IPv4Address.IPAddress)[0]
$validIp = $ip -and ($ip -notlike '169.254.*')
Show-Step 2 'IP address' $validIp ($(if ($validIp) { $ip } else { 'no valid address from DHCP. Try: ipconfig /release then ipconfig /renew' }))
if (-not $validIp) { return }

$gateway = $config.IPv4DefaultGateway.NextHop
$gwOk = Test-Connection -ComputerName $gateway -Count 2 -Quiet
Show-Step 3 'Gateway (router)' $gwOk ($(if ($gwOk) { $gateway } else { "$gateway does not answer. Check the router or switch port." }))

$dns = Resolve-DnsName -Name $TestHost -ErrorAction SilentlyContinue | Where-Object IPAddress | Select-Object -First 1
Show-Step 4 'DNS lookup' ([bool]$dns) ($(if ($dns) { "$TestHost -> $($dns.IPAddress)" } else { 'name lookup failed. Try: ipconfig /flushdns, or check the DNS server setting.' }))

$web = Test-NetConnection -ComputerName $TestHost -Port 443 -WarningAction SilentlyContinue
Show-Step 5 'Website (HTTPS)' $web.TcpTestSucceeded ($(if ($web.TcpTestSucceeded) { "$TestHost port 443 reachable" } else { 'cannot reach the site. Check proxy or firewall settings.' }))
