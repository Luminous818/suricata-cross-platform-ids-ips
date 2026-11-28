# Architecture and component inventory

## Operating principle

The project treats the host OS and capture mechanism as first-class design inputs. Suricata provides packet inspection and alerting. Existing tools provide rule acquisition and alert triage. Custom code is limited to carefully scoped glue and must not replace packet parsing, signature matching, or alert viewing.

## Platform and mode matrix

| Platform | Initial intended mode | Inline enforcement | Status |
|---|---|---|---|
| Linux | Passive IDS, live capture or PCAP | Potential later phase only; Linux firewall integration and topology-specific review required | Preflight scaffold only |
| Windows | Passive IDS / offline PCAP where the selected build and capture driver support it | Not included; do not treat as production IPS | Documentation only |
| macOS | Passive IDS / offline PCAP where supported by the selected build and libpcap | Not included | Documentation only |

Cross-platform means shared operating procedures and rule concepts, not identical features or a single universal installer. A sensor cannot capture traffic that is not delivered to its interface; host-local capture is not equivalent to a network TAP/SPAN feed.

## Intended components

| Component | Type | Purpose / current state |
|---|---|---|
| Suricata 8.x | Existing tool | Detection engine and protocol decoders. Must be installed and configured from official, version-matched documentation. |
| `suricata-update` + ET Open | Existing tool / ruleset | Rule acquisition and update mechanism. Not configured by this scaffold. |
| `rules/local.rules` | Config/rule | Harmless lab canary only; not automatically loaded. |
| EveBox | Existing tool | Intended alert triage UI. Not deployed yet; avoid writing a custom alert viewer. |
| Linux preflight script | Custom code | Checks OS and Suricata major version; optionally creates a project-local state directory. No firewall or service changes. |
| `ui/index.html` | Static UI prototype | Demonstrates proposed operator information hierarchy with sample values. No API, authentication, or actions. |
| Future control API | Not implemented | Any privileged firewall component must be a separate least-privilege service, use typed validated input (IP library), avoid shell interpolation, enforce allowlists itself, and audit changes. |

## Intended Linux deployment shape (future phase)

1. A dedicated sensor host receives traffic through a SPAN/TAP, separate from the management interface.
2. Suricata initially runs passive; EVE JSON is stored with bounded retention and disk monitoring.
3. EveBox reads alerts for operator triage.
4. A later IPS phase is selected only after topology review. NFQUEUE with an explicit queue bypass policy is the provisional Linux choice when filtering routed/host firewall traffic; AF_PACKET is a different L2 inline topology and must not be interchanged casually.
5. Temporary blocks, if ever implemented, live in a firewall set with per-entry TTL, hard global cap, dry-run default, and immutable protected-address exclusions.
6. A separate management-only UI/API controls only reviewed operations. It does not expose a shell or accept arbitrary firewall/rule commands.

The Linux IPS choice is provisional, not a recommendation to apply a generic queue rule. NFQUEUE and AF_PACKET have different packet paths and failure characteristics. Select only after interface topology, kernel, firewall ownership, throughput, and recovery access are known. macOS and Windows support in this repository is passive-only by design.

## Safety invariants required before an IPS release

- Fail open by default; document and test any fail-closed option as a deliberate availability tradeoff.
- Management interface is distinct from monitored interfaces; no UI listeners on monitored links.
- Gateway, DNS, management, admin, and update destinations are protected by enforcement-layer allowlists.
- Updates are staged: alert-only first, then operator-approved drop categories only; one-command revert.
- Every candidate config/ruleset passes the exact installed Suricata test command; activation and rollback behavior are tested before use.
- Engine restart/reload, queue overflow, overload, full disk, and loss of management connectivity are tested in an isolated lab.
- No production claim until tests have a dated report and evidence.
