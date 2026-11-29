#Requires -Version 5.1
<#
.SYNOPSIS
Associe les IP, le DHCP, le DNS et les passerelles à chaque interface Windows.
#>
[CmdletBinding()]

param()
Get-NetIPConfiguration -All -ErrorAction Stop | ForEach-Object {
    $cfg = $_
    [pscustomobject]@{
        Interface=$cfg.InterfaceAlias; Index=$cfg.InterfaceIndex; Etat=$cfg.NetAdapter.Status
        IPv4=@($cfg.IPv4Address | Where-Object { $_ } | ForEach-Object { "$($_.IPAddress)/$($_.PrefixLength)" }) -join ', '
        IPv6=@($cfg.IPv6Address | Where-Object { $_ } | ForEach-Object { "$($_.IPAddress)/$($_.PrefixLength)" }) -join ', '
        DHCP=$cfg.NetIPv4Interface.Dhcp
        Passerelles=@(@($cfg.IPv4DefaultGateway; $cfg.IPv6DefaultGateway) | Where-Object { $_ } | ForEach-Object NextHop) -join ', '
        DNS=@($cfg.DNSServer | Where-Object { $_ } | ForEach-Object ServerAddresses) -join ', '
    }
}
