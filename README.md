# Cross-platform Suricata IDS/IPS portfolio project

A defensive network-monitoring project designed around **Suricata**, not a custom packet parser or signature engine. Linux is the production target for inline IPS and enforcement. Windows and macOS are passive IDS / offline-PCAP targets in this initial phase; this repository does not claim feature parity across operating systems.

> **Status: early portfolio scaffold.** Documentation, a safe Linux preflight installer, a harmless canary rule, a static UI concept, and a verification plan are present. No live firewall enforcement, automatic blocking, privileged control API, EveBox deployment, or production-ready service hardening is implemented yet. Do not put this scaffold inline on a production network.

## What it is intended to do

- **Linux:** Suricata 8.x passive monitoring first; a later, explicitly opt-in Linux IPS phase may use nftables/NFQUEUE when a reviewed topology and allowlist are supplied.
- **Windows:** Suricata passive monitoring or offline PCAP analysis where supported by the selected official build and capture driver.
- **macOS:** Passive monitoring/offline analysis where supported by the selected build and libpcap. No inline IPS claim.
- **Rules:** Emerging Threats Open via `suricata-update`, plus an isolated local rules file. Rule updates must be tested before activation.
- **Triage:** EveBox is the intended maintained alert viewer; it is not installed or configured by the current scaffold.
- **Control UI:** `ui/index.html` is a static, clearly marked mock-up; it is not connected to sensors or capable of changing firewall state.

See [architecture](docs/architecture.md), [platform support](docs/platform-support.md), [installation and runbook](docs/runbook.md), [test plan](docs/test-plan.md), and [limitations](docs/limitations.md).

## Quick start (Linux preflight only)

The script does **not** install packages, change Suricata configuration, start a service, modify firewall rules, or enable packet capture. It checks for Suricata 8.x and creates a project-local state directory. Review it before running:

```sh
./scripts/install-linux.sh --check
./scripts/install-linux.sh --apply --state-dir ./var
```

This is not a full sensor installation. Configure and validate Suricata against your own topology using the official documentation before enabling capture. See the [runbook](docs/runbook.md).

## Canary rule

`rules/local.rules` contains a harmless ICMP canary intended for a controlled lab. It is not automatically installed or enabled. The exact test procedure and expected evidence are in the test plan. Do not generate test traffic on networks you do not own or administer.

## Safety and scope

- Start in passive IDS mode. Never enable inline mode without a tested bypass/fail-open design, explicit interface mapping, and an out-of-band recovery path.
- Do not use the example canary, UI mock, or preflight script as evidence that detection, IPS, rollback, or fail-open behavior has been tested.
- Never block gateways, DNS, management networks, administrator addresses, or update infrastructure. The enforcement layer must enforce exclusions independently of signatures.
- Config keys and command options vary by release and platform. Pin the version you deploy and validate its exact config using that installed binary's test mode.

## Verification status

No target host, network interfaces, management allowlist, throughput, or test PCAPs were provided. Repository files have not been executed on a sensor. All runtime, failure-injection, and cross-platform behavior is therefore **not tested**. See [test plan](docs/test-plan.md) for acceptance criteria and an honest test report template.

## License

MIT. See [LICENSE](LICENSE).
