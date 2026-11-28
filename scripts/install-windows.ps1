[CmdletBinding()]
param(
  [switch]$Check,
  [switch]$Apply,
  [string]$ConfigPath,
  [string]$StateDirectory = '.\var'
)
$ErrorActionPreference = 'Stop'
if ($Check -eq $Apply) { throw 'Specify exactly one of -Check or -Apply.' }
if (-not $IsWindows -and $PSVersionTable.PSVersion.Major -ge 6) { throw 'Windows is required.' }
if ($PSVersionTable.PSVersion.Major -lt 7) { throw 'PowerShell 7 or later is required.' }
$exe = Get-Command suricata -ErrorAction SilentlyContinue
if (-not $exe) { throw 'Suricata is not on PATH. Install from official instructions for this Windows release.' }
$versionText = (& $exe.Source -V 2>&1 | Out-String)
if ($LASTEXITCODE -ne 0) { throw 'Could not query Suricata version.' }
Write-Output $versionText
if ($versionText -notmatch '(?<!\d)8\.\d+(?:\.\d+)?(?!\d)') { throw 'Expected Suricata 8.x.' }
if ($ConfigPath) {
  if (-not (Test-Path -LiteralPath $ConfigPath -PathType Leaf)) { throw "Config not found: $ConfigPath" }
  & $exe.Source -T -c $ConfigPath
  if ($LASTEXITCODE -ne 0) { throw 'Suricata config test failed.' }
}
if ($Apply) {
  New-Item -ItemType Directory -Force -Path $StateDirectory | Out-Null
  Set-Content -LiteralPath (Join-Path $StateDirectory 'README.txt') -Value 'Local project state only; no system services or firewall changes.' -Encoding utf8
  Write-Output "Created state directory: $StateDirectory"
} else {
  Write-Output 'Preflight passed. No changes made. Live capture and IPS safety are not validated.'
}
