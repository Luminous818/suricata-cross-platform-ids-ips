# Installation and operator runbook

## Scope and preconditions

This repository provides safe preflight and offline-PCAP wrappers for Linux and Windows. These are not full package installers and do not install drivers, configure services, enable live capture, set up EveBox, modify firewall policy, or make the host production-ready.

Before live deployment, record OS/version, Suricata build/version, capture backend/driver, monitored and management interfaces, TAP/SPAN path, protected gateway/DNS/admin/update addresses, throughput/packet rate, storage, and out-of-band recovery. Do not enable inline inspection with unknown topology or no recovery path.

## Linux

```sh
./scripts/install-linux.sh --check --config /path/to/suricata.yaml
./scripts/install-linux.sh --apply --config /path/to/suricata.yaml --state-dir ./var
./scripts/replay-pcap.sh --config /path/to/suricata.yaml --pcap ./lab.pcap --output ./var/replay
```

`--check` checks the OS and Suricata 8.x version; if `--config` is supplied it runs `suricata -T -c`. `--apply` only creates a project-local directory and marker. Replay validates the config and reads an offline PCAP. It uses no live interface or firewall. Review the script before running.

## Windows (PowerShell 7+)

Install Suricata and its capture prerequisites using the official instructions for the chosen Windows release/build. This project does not bundle the binary, install Npcap, install a Windows service, or configure live capture.

```powershell
.\scripts\install-windows.ps1 -Check -ConfigPath C:\Suricata\suricata.yaml
.\scripts\install-windows.ps1 -Apply -ConfigPath C:\Suricata\suricata.yaml -StateDirectory .\var
.\scripts\replay-pcap.ps1 -ConfigPath C:\Suricata\suricata.yaml `
  -PcapPath C:\Lab\sample.pcap -OutputDirectory .\var\replay
```

Replay is the recommended portable portfolio demo. Configs and capture drivers are not guaranteed cross-platform. No Windows IPS/firewall enforcement is implemented.

## Rules and canary

`rules/local.rules` is a lab-only ICMP echo-request canary; it is not installed or loaded automatically. Add rules only through the supported, version-matched Suricata rule workflow. ET Open acquisition/update scheduling is not implemented. Before any rule activation, preserve the current files, validate candidate config/rules with the exact installed binary, and verify canary events in EVE output.

Canary test: in an isolated owned lab, ensure the local rule is actually included by the config, send one ICMP echo request through the sensor/replay path, and verify an alert with SID 9900001 in the output. This proves only that narrow path; it does not prove broad visibility or alert quality. No canary scheduler/monitor exists yet.

## Rule updates, logging, and alert triage (not automated here)

Production rule staging/atomic promotion/live reload/rollback, EVE log rotation and quota, alerts on packet drops or stale rules, and EveBox setup remain operator tasks. Consult official docs for the exact release and run mode. Do not assume live reload semantics are identical across platforms/modes. A production deployment must test candidate rules before activation, keep a known-good copy, verify health after reload, and prove rollback.

EveBox is the intended existing alert viewer; this repo does not deploy it. For remote UI use, bind to management access only and provide TLS/authentication/CSRF protection/auditing through a reviewed deployment. The included `ui/index.html` is only a static mock and must not be used for operator actions.

## IPS and blocking

Not implemented. Linux IPS must be a separately reviewed project phase after topology is known. Choose NFQUEUE or AF_PACKET based on actual packet path; do not copy generic firewall snippets. Require fail-open by default, verified bypass, enforcement-layer immutable exclusions for gateway/DNS/management/admin/update endpoints, dry-run and per-block TTL, a global cap, staged alert-only deployment, approved drop categories, and one-command revert. Fail-closed is an explicit availability tradeoff requiring out-of-band recovery. Windows IPS is out of scope.

## Incidents and tuning

Review alert context and correlate with endpoint, firewall, DNS, and identity telemetry. A Suricata alert is not proof of compromise. Preserve relevant EVE/PCAP evidence under privacy and retention policy. Tune false positives narrowly, record a reason and review date, and do not disable broad groups without change approval. Network IDS does not replace patching, endpoint security, backups, or incident response.
