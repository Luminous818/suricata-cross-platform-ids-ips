[CmdletBinding()]
param(
  [Parameter(Mandatory)][string]$ConfigPath,
  [Parameter(Mandatory)][string]$PcapPath,
  [Parameter(Mandatory)][string]$OutputDirectory
)
$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSVersion.Major -lt 7) { throw 'PowerShell 7 or later is required.' }
$exe = Get-Command suricata -ErrorAction SilentlyContinue
if (-not $exe) { throw 'Suricata executable not found on PATH.' }
foreach ($path in @($ConfigPath, $PcapPath)) {
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "File not found: $path" }
}
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
# Native argument arrays avoid constructing a command string from user-supplied paths.
& $exe.Source '-T' '-c' $ConfigPath
if ($LASTEXITCODE -ne 0) { throw 'Suricata config test failed; replay not started.' }
& $exe.Source '-c' $ConfigPath '-r' $PcapPath '-l' $OutputDirectory
if ($LASTEXITCODE -ne 0) { throw 'PCAP replay failed.' }
Write-Output "Replay finished. Inspect output under: $OutputDirectory"
