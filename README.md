# Cross-platform Suricata IDS/IPS portfolio project

A defensive network-monitoring project built around **Suricata**, not a custom packet parser, signature engine, or protocol decoder. Linux and Windows receive separate, platform-appropriate workflows. Linux is the only planned inline IPS platform; Windows is passive IDS/offline PCAP only in this project. macOS remains a documented passive-analysis option.

> **Status: portfolio lab scaffold, not production-ready.** This repo now includes Linux and Windows preflight checks and safe offline-PCAP replay wrappers. The wrappers do not configure live capture or firewall enforcement. There is no backend/control API, authenticated UI, automatic blocking, production installer, or demonstrated fail-open behavior. Do not deploy inline.

## What works in the repo

- **Linux:** `scripts/install-linux.sh` checks Linux + Suricata 8.x, can optionally test a supplied config with `suricata -T`, and has a clearly limited local-state-directory mode.
- **Windows:** `scripts/install-windows.ps1` performs equivalent OS/version checks and optional config validation. It does not install packages or configure a capture driver/service.
- **Offline PCAP:** `scripts/replay-pcap.sh` and `scripts/replay-pcap.ps1` validate config then run Suricata against an explicitly supplied PCAP. These do not modify firewall/network settings.
- **Rules:** `rules/local.rules` has a harmless ICMP echo-request canary for a controlled lab. It is not automatically installed.
- **UI:** `ui/index.html` is a static sample-only operator layout, not connected to a sensor or secure control UI.

## Quick start

### Linux

```sh
./scripts/install-linux.sh --check --config /path/to/suricata.yaml
./scripts/replay-pcap.sh --config /path/to/suricata.yaml \
  --pcap /path/to/authorized-lab.pcap --output ./var/replay
```

### Windows PowerShell 7+

```powershell
.\scripts\install-windows.ps1 -Check -ConfigPath C:\path\to\suricata.yaml
.\scripts\replay-pcap.ps1 -ConfigPath C:\path\to\suricata.yaml `
  -PcapPath C:\path\to\authorized-lab.pcap -OutputDirectory .\var\replay
```

The commands require an installed Suricata 8.x binary. They do not download Suricata, install drivers, enable live capture, change firewall policy, or promise that a config written for one OS works on another. Run PCAPs only when authorized.

## Platform split

- **Linux:** intended primary sensor. Begin passive. IPS is a future, separate phase requiring a confirmed topology, protected allowlist, and tested fail-open behavior.
- **Windows:** passive capture only when the selected official build and supported capture driver permit it; offline PCAP is the portable demonstration path. No IPS enforcement is implemented or claimed.
- **macOS:** passive/offline only, subject to exact release support.

See [platform support](docs/platform-support.md), [architecture](docs/architecture.md), [runbook](docs/runbook.md), [test plan](docs/test-plan.md), and [limitations](docs/limitations.md).

## Still not implemented

Full OS-specific package installation, production Suricata configs and service units, ET Open update scheduling/validation/rollback, EveBox deployment, bounded EVE log management, watchdog and resource limits, alert/canary monitoring, authenticated management backend, audit logs, automatic blocklist/TTL/cap/dry-run, Linux IPS/NFQUEUE or AF_PACKET, Windows IPS, staged drop rules, rollback command, and failure-injection tests. These are listed explicitly rather than represented as completed.

## Verification status

Repository source was added via GitHub. Scripts have **not been executed** on Linux or Windows here. No target host, exact OS release, capture driver, config, PCAP, interfaces, allowlist, throughput, or test evidence was supplied. See [test plan](docs/test-plan.md); runtime claims remain **not tested** until run and recorded on the target platforms.

## License

MIT. See [LICENSE](LICENSE).
