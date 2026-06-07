param(
	[switch]$SkipInstall
)

$ErrorActionPreference = "Stop"
$ServerRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$VenvPath = Join-Path $ServerRoot ".venv"
$VenvPython = Join-Path $VenvPath "Scripts\python.exe"
$RequirementsPath = Join-Path $ServerRoot "requirements-windows.txt"

Set-Location $ServerRoot

if (-not (Test-Path $VenvPython)) {
	$pyLauncher = Get-Command py -ErrorAction SilentlyContinue
	if ($pyLauncher -ne $null) {
		& py -3 -m venv $VenvPath
	} else {
		& python -m venv $VenvPath
	}
}

if (-not $SkipInstall) {
	& $VenvPython -m pip install --upgrade pip
	& $VenvPython -m pip install -r $RequirementsPath
}

& $VenvPython -m unittest test_relay_core
