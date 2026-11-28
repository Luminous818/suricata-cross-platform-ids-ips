# Cross-platform Suricata IDS/IPS portfolio project

A defensive monitoring lab built around **Suricata 8.x**. Linux is the primary live-sensor platform and the only prospective IPS target. Windows and macOS are passive/offline targets only.

## Repository capabilities

- Linux Bash preflight and offline PCAP replay
- Windows PowerShell 7 preflight and offline PCAP replay
- Strict optional canary check for local SID `9900001`
- Static UI concept; it is not a viewer or control plane
- Architecture, platform policy, runbook, limitations, and test plan

## Current status

No production installer, live capture service, EveBox deployment, authenticated backend, rule updater, rollback system, nftables enforcement, or Windows Firewall automation is included. Runtime behavior is not tested.

## Linux

```sh
./scripts/install-linux.sh --check --config /path/to/suricata.yaml
./scripts/replay-pcap.sh --config /path/to/suricata.yaml \
  --pcap /authorized/lab.pcap --output ./var/replay --strict
```

`--strict` fails unless SID `9900001` is present in `eve.json`. This proves only the replay/canary path.

## Windows PowerShell 7+

```powershell
.\scripts\install-windows.ps1 -Check -ConfigPath C:\Suricata\suricata.yaml
.\scripts\replay-pcap.ps1 -ConfigPath C:\Suricata\suricata.yaml `
  -PcapPath C:\Lab\authorized.pcap -OutputDirectory .\var\replay -Strict
```

Windows scripts require the official Suricata executable on `PATH`. They do not install Npcap/Suricata or change Windows Firewall.

## Test repository scripts

```sh
./tests/test-scripts.sh
```

Shell syntax is locally verifiable. Live replay, Windows execution, and all failure-injection tests remain **not tested**.

## Platform and safety boundaries

- Linux: future passive IDS and separately approved inline IPS only
- Windows: passive or offline analysis only
- macOS: passive/offline documentation only
- No file, script, or UI should be used to block traffic without topology review and isolated acceptance tests
- Never block gateway, DNS, management, administrator, or update destinations

Full documentation is in `docs/`. See [limitations](docs/limitations.md) and [test plan](docs/test-plan.md).

## License

MIT. See [LICENSE](LICENSE).
