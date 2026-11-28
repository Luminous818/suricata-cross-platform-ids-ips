# Architecture and component inventory

Suricata provides packet inspection and alerting. Existing maintained tools should provide rule acquisition and alert triage. The project keeps custom code limited to safe wrappers and does not implement a packet parser, signature engine, or alert viewer.

| Component | Type | State |
|---|---|---|
| Suricata 8.x | Existing tool | Required separately; actual build is platform-specific |
| `suricata-update` / ET Open | Existing tool/rules | Not configured or scheduled by this repo |
| `rules/local.rules` | Local rule config | Harmless lab canary only; not automatically loaded |
| Linux preflight + PCAP wrapper | Custom shell glue | Version/config check and offline replay; no firewall/service mutations |
| Windows preflight + PCAP wrapper | Custom PowerShell glue | PowerShell 7; version/config check and offline replay; no firewall/service mutations |
| EveBox | Existing tool | Intended alert triage; not installed/configured |
| `ui/index.html` | Static prototype | Sample-only; no API/auth/action |
| IPS enforcement/API | Not implemented | Must be separately designed from actual topology and reviewed before privileges are added |

## Data path

For current supported workflows, an operator provides a Suricata config and an authorized PCAP. Wrapper checks config with the installed binary's test mode and invokes offline replay with explicit arguments. Suricata writes configured outputs to the chosen output directory. This is not a live network sensor pipeline.

Future Linux passive deployment may receive mirrored traffic via TAP/SPAN on a dedicated monitored interface, with separate management connectivity. Windows passive capture depends on the selected official build and driver; offline PCAP avoids that hardware/driver dependency for demos. macOS is documentation-only in this implementation.

## IPS is a distinct future topology decision

Linux NFQUEUE and AF_PACKET are not interchangeable. The former integrates with a host firewall queue/packet path; the latter is a layer-2 inline capture arrangement. Actual routing/bridging, kernel, firewall manager, NICs, performance, and bypass design determine choice. No generic firewall rule should be copied to production. Windows and macOS IPS are not supported by this project.

## Required safety properties for future enforcement

Fail-open by default; verified queue/bypass behavior; immutable firewall-layer exclusions for gateway, DNS, management, admin, and update services; TTL and cap on temporary blocks; dry-run default; approved rule classes only; staged rollout and one-command revert; separate management interface; privilege separation; authenticated/TLS/CSRF-protected/audited management; validated IP inputs via library; no shell interpolation; full failure-injection evidence. None is implemented yet.
