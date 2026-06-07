param(
	[int]$Port = 8787,
	[string]$HostName = "0.0.0.0",
	[switch]$SkipInstall
)

$ErrorActionPreference = "Stop"
$ServerRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$VenvPath = Join-Path $ServerRoot ".venv"
$VenvPython = Join-Path $VenvPath "Scripts\python.exe"
$RequirementsPath = Join-Path $ServerRoot "requirements-windows.txt"

function Invoke-SystemPython {
	param([string[]]$PythonArgs)

	$pyLauncher = Get-Command py -ErrorAction SilentlyContinue
	if ($pyLauncher -ne $null) {
		& py -3 @PythonArgs
		return
	}

	$python = Get-Command python -ErrorAction SilentlyContinue
	if ($python -ne $null) {
		& python @PythonArgs
		return
	}

	throw "Python 3 was not found. Install Python 3 and enable 'Add python.exe to PATH'."
}

Set-Location $ServerRoot

if (-not (Test-Path $VenvPython)) {
	Write-Host "Creating Python virtual environment in $VenvPath"
	Invoke-SystemPython -PythonArgs @("-m", "venv", $VenvPath)
}

if (-not $SkipInstall) {
	Write-Host "Installing relay dependencies"
	& $VenvPython -m pip install --upgrade pip
	& $VenvPython -m pip install -r $RequirementsPath
}

$env:HOST = $HostName
$env:PORT = [string]$Port

Write-Host "Starting Escape Vector relay on ws://$HostName`:$Port/ws"
& $VenvPython app.py
