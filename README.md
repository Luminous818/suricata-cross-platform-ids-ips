# Cross-platform Suricata IDS/IPS portfolio project

A defensive Suricata monitoring project with **Linux and Windows deployment paths** plus an organisation rollout blueprint. Linux is the primary live sensor and only prospective IPS target. Windows uses passive/offline analysis; no Windows IPS is claimed.

## Organisation integration

See [Organisation Deployment](docs/organization-deployment.md) for topology, phased rollout, fleet-management patterns (Ansible and Intune/GPO), SIEM/EveBox integration, change gates, monitoring, ownership, and rollback. Templates intentionally use placeholders: production addresses, interfaces, package sources, rules, collector destinations, and thresholds must be set by the deploying organisation.

## Current repository tools

- Linux Bash preflight and offline replay wrapper
- Windows PowerShell 7 preflight and offline replay wrapper
- Strict optional canary check against parsed EVE JSON for SID `9900001`
- Example inventory and offline config template
- Static UI concept only; no backend, authentication, or controls

## Linux lab

```sh
./scripts/install-linux.sh --check --config /path/to/suricata.yaml
./scripts/replay-pcap.sh --config /path/to/suricata.yaml \
  --pcap /authorized/lab.pcap --output ./var/replay --strict
```

## Windows lab (PowerShell 7+)

```powershell
.\scripts\install-windows.ps1 -Check -ConfigPath C:\Suricata\suricata.yaml
.\scripts\replay-pcap.ps1 -ConfigPath C:\Suricata\suricata.yaml `
  -PcapPath C:\Lab\authorized.pcap -OutputDirectory .\var\replay -Strict
```

For strict mode, configure EVE output at `<output>/eve.json`. Use authorized PCAPs only.

## Status and limitations

These scripts are qualification helpers, not full installers or fleet automation. Production package/service setup, live capture configuration, ET Open scheduling/validation/rollback, EveBox deployment, bounded log storage, health monitoring, authenticated control plane, automatic blocks, and Linux IPS remain unimplemented. Windows driver/service support is release-specific. No runtime tests have been run here; see [test plan](docs/test-plan.md).

## License

MIT. See [LICENSE](LICENSE).
