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
if (Test-Path -LiteralPath $OutputDirectory -PathType Container) {
  $existing = Get-ChildItem -LiteralPath $OutputDirectory -Force | Select-Object -First 1
  if ($existing) { throw 'Output directory must be empty to prevent stale-log false positives.' }
}
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
& $exe.Source '-T' '-c' $ConfigPath
if ($LASTEXITCODE -ne 0) { throw 'Suricata config/rule test failed.' }
& $exe.Source '-c' $ConfigPath '-r' $PcapPath '-l' $OutputDirectory
if ($LASTEXITCODE -ne 0) { throw 'PCAP replay failed.' }
if ($Strict) {
  $eve = Join-Path $OutputDirectory 'eve.json'
  if (-not (Test-Path -LiteralPath $eve -PathType Leaf)) { throw "Strict check requires $eve; configure EVE filename/path accordingly." }
  $found = $false
  foreach ($line in Get-Content -LiteralPath $eve) {
    if ([string]::IsNullOrWhiteSpace($line)) { continue }
    try { $event = $line | ConvertFrom-Json -ErrorAction Stop }
    catch { throw "Invalid JSON line in EVE output: $_" }
    if ($event.event_type -eq 'alert' -and $event.alert.signature_id -eq 9900001) { $found = $true; break }
  }
  if (-not $found) { throw 'Canary event not found: expected alert signature_id 9900001.' }
  Write-Output 'Canary event verified: alert signature_id 9900001'
}
Write-Output "Replay complete: $OutputDirectory"
