# Platform support and version policy

## Support matrix

| OS | Project priority | Supported project workflow | Not provided |
|---|---|---|---|
| Linux | Primary | Version/config preflight; offline PCAP replay; future passive sensor deployment | Production package installation/configuration, IPS, firewall blocklist, service hardening |
| Windows | Primary | PowerShell 7 preflight; offline PCAP replay; passive live capture only when exact official build/driver supports it | Driver/service installer, IPS, Windows Firewall automation |
| macOS | Optional | Documentation-only passive/offline use subject to exact release support | Installer and inline IPS |

“Both Linux and Windows versions” means native shell/PowerShell wrappers and distinct operator instructions, not a single cross-platform binary or equal capability. The Windows path is passive/offline only here. Linux is the sole potential future IPS target.

## Version policy

Use a current supported Suricata 8.x release at deployment time. Check official download/release pages and version-matched documentation rather than relying on a version number in this repo. Record OS, exact Suricata version/build, capture driver/backend, `suricata-update` version, and rules timestamp. Review official security advisories and patch in a lab before production. Verify any vulnerability-count/fixed-version claim against primary release notes.

## Official sources

- Docs: <https://docs.suricata.io/>
- Downloads: <https://suricata.io/download/>
- Official releases: <https://github.com/OISF/suricata/releases>
- Rule updater: <https://github.com/OISF/suricata-update>
- ET Open: <https://rules.emergingthreats.net/open/>
- EveBox: <https://evebox.org/>

The installed version's official docs and `suricata -T` result govern. No platform config is claimed tested by this repository.
