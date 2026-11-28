# Platform support and version policy

## Support policy

This portfolio project targets **Linux and Windows primarily**, with macOS as a passive-analysis option. It does not promise identical capture mechanisms, inline behavior, packaging, or service management across operating systems.

| OS | Project target | Capture/mode policy |
|---|---|---|
| Linux | Primary production sensor | Passive IDS first. Any IPS deployment requires a specific Linux distribution/kernel/firewall/topology validation and an independently tested fail-open path. |
| Windows | Secondary passive sensor | Use the official Suricata distribution and its documented supported capture driver for the selected release. Do not enable inline blocking from this project. Offline PCAP analysis is preferred for a portable demo. |
| macOS | Optional passive analysis | Use only supported passive capture/offline analysis for the selected release. No inline mode is offered here. |

Suricata's supported capture backends and installation process are platform- and release-dependent. Confirm them against the exact release's official documentation before deployment. This repository intentionally avoids claiming an unsupported Windows IPS backend or treating third-party/community instructions as authoritative.

## Pinning and patching

- Use the latest supported stable **8.x** release available at deployment time, confirmed from the official Suricata download/release pages. Do not copy a version number from this README as a guarantee of currentness.
- Record OS version, Suricata version/build options, capture driver/backend, `suricata-update` version, ruleset timestamp, and EveBox version in the deployment record.
- Subscribe to Suricata/OISF release and security announcements. Test upgrades in a lab, run config/rule validation, preserve the prior package/config/ruleset, then promote with a verified rollback path.
- The security notes that prompted this project mention Suricata 8.0.7; verify the advisory and fixed version in official release notes before making any vulnerability-specific claim.

## Official sources to consult at deployment

- Suricata documentation: <https://docs.suricata.io/>
- Suricata downloads: <https://suricata.io/download/>
- Official source/releases: <https://github.com/OISF/suricata/releases>
- Suricata update tool: <https://github.com/OISF/suricata-update>
- Emerging Threats Open: <https://rules.emergingthreats.net/open/>
- EveBox: <https://evebox.org/>

The live documentation is authoritative. Record specific documentation pages and the deployed release in each test report. No platform-specific config in this repository is represented as validated yet.
