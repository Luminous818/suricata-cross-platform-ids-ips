[CmdletBinding()] param(
  [Parameter(Mandatory)][string]$ConfigPath,
  [Parameter(Mandatory)][string]$PcapPath,
  [Parameter(Mandatory)][string]$OutputDirectory,
  [switch]$Strict
)
$ErrorActionPreference = 'Stop'
$exe = Get-Command suricata -ErrorAction SilentlyContinue
if (-not $exe) { throw 'Suricata is not on PATH.' }
foreach ($path in @($ConfigPath, $PcapPath)) {
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "File not found: $path" }
}
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
& $exe.Source '-T' '-c' $ConfigPath
if ($LASTEXITCODE -ne 0) { throw 'Suricata config/rule test failed.' }
& $exe.Source '-c' $ConfigPath '-r' $PcapPath '-l' $OutputDirectory '--runmode=single'
if ($LASTEXITCODE -ne 0) { throw 'PCAP replay failed.' }
if ($Strict) {
  $eve = Join-Path $OutputDirectory 'eve.json'
  if (-not (Test-Path -LiteralPath $eve -PathType Leaf)) { throw "Strict check requires $eve." }
  if (-not (Select-String -LiteralPath $eve -SimpleMatch '9900001' -Quiet)) {
    throw 'Strict canary check failed: SID 9900001 not found.'
  }
}
Write-Output "Replay complete: $OutputDirectory"
