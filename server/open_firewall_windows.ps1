param(
	[int]$Port = 8787,
	[string]$RuleName = "Escape Vector Online Relay"
)

$ErrorActionPreference = "Stop"
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
	throw "Run this script from an elevated PowerShell prompt."
}

$existing = Get-NetFirewallRule -DisplayName $RuleName -ErrorAction SilentlyContinue
if ($existing -ne $null) {
	Write-Host "Firewall rule already exists: $RuleName"
	return
}

New-NetFirewallRule `
	-DisplayName $RuleName `
	-Direction Inbound `
	-Action Allow `
	-Protocol TCP `
	-LocalPort $Port

Write-Host "Opened TCP port $Port for $RuleName"
