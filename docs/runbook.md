# Runbook and integration notes

## Scope

The repository supplies Linux and Windows preflight/offline replay wrappers and an organisation deployment blueprint. These are not full package installers and do not install drivers, configure services, enable live capture, set up EveBox, modify firewall policy, or make a host production-ready.

Before live deployment, record OS/version, Suricata build/version, capture backend/driver, monitored and management interfaces, TAP/SPAN path, protected gateway/DNS/admin/update addresses, throughput/packet rate, storage, and out-of-band recovery. Do not enable inline inspection with unknown topology or no recovery path. See [organisation deployment](organization-deployment.md).

## Linux

```sh
./scripts/install-linux.sh --check --config /path/to/suricata.yaml
./scripts/replay-pcap.sh --config /path/to/suricata.yaml --pcap ./lab.pcap --output ./var/replay --strict
```

The config test runs before replay. Strict mode requires a fresh output directory and checks parsed EVE JSON for an alert event whose numeric `signature_id` is `9900001`. The config must write EVE to `<output>/eve.json`. This verifies only the canary path.

## Windows (PowerShell 7+)

```powershell
.\scripts\install-windows.ps1 -Check -ConfigPath C:\Suricata\suricata.yaml
.\scripts\replay-pcap.ps1 -ConfigPath C:\Suricata\suricata.yaml `
  -PcapPath C:\Lab\sample.pcap -OutputDirectory .\var\replay -Strict
```

These scripts do not install Suricata/Npcap, install a Windows service, or change Windows Firewall. The Windows workflow is offline/passive; no Windows IPS is implemented.

## Rules, logs, triage

Rule acquisition/update scheduling, candidate promotion/rollback, live reload, EVE log rotation/quota, packet-drop alerts, and EveBox deployment are not automated here. Use version-matched official docs and organisation change control. EveBox is intended for small-team triage; existing SIEM/log platforms may be more appropriate in an organisation. Define authenticated management-only access and data retention before deployment.

## IPS and blocking

Not implemented. Linux IPS requires separate topology/security review, protected allowlist enforced in the firewall layer, fail-open verified, dry-run default, per-entry TTL, global cap, staged rule categories, and one-command revert. Fail-closed is an explicit availability tradeoff. Windows IPS is out of scope.

## Incident handling

Correlate alerts with endpoint, firewall, DNS, and identity telemetry; an alert alone is not proof of compromise. Preserve evidence under retention/privacy policy, contain through approved organisational processes, and record disposition and false-positive tuning.
