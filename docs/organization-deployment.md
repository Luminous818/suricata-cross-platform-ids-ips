# Organisation deployment blueprint

## Goal and boundary

This blueprint turns the repository into a practical **phased deployment design**, not a claim that one generic installer is safe for every organisation. The deployment is passive-first and centrally managed. Linux is the primary dedicated sensor platform; Windows is a managed passive endpoint sensor/offline-analysis platform. Inline IPS is a separate Linux-only project decision and is not included in the current code.

## Reference topology

```text
Network TAP/SPAN ──> Linux sensor (monitor NIC; no management listener)
                            │ EVE JSON over protected management network
                            ▼
                  log collector / SIEM / EveBox
                            ▲
Windows endpoints ──────────┘ (passive sensor logs where approved)
                            │
                  central configuration management
                (Ansible / existing endpoint platform)
```

Keep management traffic separate from capture traffic. A SPAN port can oversubscribe; validate mirror policy, direction, VLAN tagging, link rate, and packet-drop counters. Host-based Windows capture observes only traffic visible to that host and driver; it is not a substitute for a network TAP/SPAN sensor.

## Deployment phases and gates

### 0 — design and ownership

Assign a network owner, sensor owner, SOC alert owner, change approver, and privacy/data-retention approver. Record sites/VLANs, traffic paths, interfaces, gateways, DNS, management/admin/update endpoints, throughput/packet rates, storage, OS/build, Suricata release, capture backend/driver, and out-of-band access. Do not select inline mode before this inventory is complete.

Deliverable: signed deployment record and protected-address allowlist. No addresses are guessed in this repo.

### 1 — lab qualification

Use a dedicated non-production Linux VM or lab host and a Windows test VM. Install Suricata through organisation-approved package sources, record exact versions, and validate configurations with the installed binary's test mode. Use authorized benign and detection PCAPs; validate EVE schema, timestamps, canary, disk behavior, CPU/memory, and rules age. Verify forwarding to the approved log platform with access controls and TLS provided by the organisation's collector/transport.

Gate: signed test results, no unexplained packet loss, retention/privacy approved, recovery instructions exercised.

### 2 — passive pilot

Deploy to one representative site or segment, not all sites. Use Ansible or the existing endpoint manager to distribute reviewed config/rule artifacts. Keep rule changes in version control and require review. Monitor engine health, drop counters, disk, rules age, EVE delivery, false-positive rate, and canary. Keep all signatures alert-only.

Gate: SOC accepts alert volume and triage process; network team verifies no traffic forwarding or firewall behavior changed; rollback is tested.

### 3 — gradual fleet expansion

Expand by site/segment in waves with a halt condition. Maintain a sensor registry (owner, site, interfaces, versions, ruleset timestamp, collector destination, status). Pin tested versions in deployment manifests; roll forward only after staged validation. Keep OS-specific deployment procedures separate. Windows remains passive; do not use endpoint firewall automation from this project.

Gate per wave: healthy sensors, acceptable drops and resource use, log delivery, and successful rollback rehearsal.

### 4 — optional Linux IPS design review (not implemented)

Treat inline inspection as a separate availability/security change. Choose NFQUEUE or AF_PACKET only from documented traffic topology and tested platform support. Demonstrate fail-open, explicit protected allowlist in enforcement rules, out-of-band recovery, overload behavior, approved rule-class rollout, dry-run automatic blocking, TTL/global cap, and one-command revert in an isolated environment. Start alert-only. No IPS deployment may be inferred from this repository's passive scripts.

## Fleet management and integration

- **Linux config management:** Ansible (or an existing equivalent) should template per-site variables, stage to a candidate location, run `suricata -T` against the exact target binary, and only promote after passing validation. Keep secret values out of Git; use the organisation's secret manager.
- **Windows config management:** use Intune, Group Policy, or existing endpoint management to deploy reviewed configuration and scripts. Run PowerShell 7 preflight/replay during qualification. Package/service/capture-driver deployment must follow the exact official release docs and internal software policy; this repository does not install them.
- **Rules:** centralize a tested ET Open/local rules policy. Pin source and update timestamp, validate candidate rules, keep a known-good version, and define an operator rollback. The current repository does not implement a scheduler or live reload workflow.
- **Logs:** EVE JSON is the integration contract. Define a schema/version policy, transport encryption, queue/backpressure, SIEM parsing, access control, retention, disk caps, time sync, and outage alerting. Avoid duplicate alert viewers; EveBox is intended for small-team triage, while an organisation can use its existing SIEM.
- **Availability:** use N+1 or alternate mirror/collection paths only if justified by the risk and tested. Sensors are monitoring components, not inline dependencies in the passive phases.
- **Identity and access:** restrict management to admin networks; least privilege; MFA through existing identity-aware proxy for web products; audit administrative changes; no control UI on monitored interfaces.

## Rollout, change control, and rollback

Every release/change records ticket, approver, source revision, target groups, config/rule hashes, `suricata -T` output, start/end time, health verification, and rollback artifact. Canary deploy first, then pilot, then staged waves. Halt on config-test failure, sensor crash, unexpected drop increase, missing canary/logs, disk pressure, or abnormal alert spike. Rollback restores the prior known-good configuration/rules through the configuration manager and validates it; do not assume reload behavior—test the installed release/run mode.

## Operational SLOs to define locally

This project intentionally supplies no invented thresholds. The organisation must define acceptable packet-drop rate, EVE delivery delay, sensor availability, CPU/memory/disk thresholds, maximum rules age, canary detection interval, alert triage time, and retention. Alerting must include threshold and owner/runbook for each measure.

## Acceptance checklist

- [ ] Topology and protected address ranges documented and approved
- [ ] Version/build/driver recorded for each Linux and Windows profile
- [ ] Passive lab acceptance passed for both OS families
- [ ] Config and rules validated before deployment
- [ ] EVE delivery, time sync, retention, and privacy controls approved
- [ ] Central monitoring for process health, drops, disk, rules age, canary, and collector health
- [ ] Pilot rollback exercised; no production firewall changes
- [ ] SOC operating procedure and ownership approved
- [ ] Inline mode remains disabled unless the separate Linux IPS gate is complete

## Current implementation boundary

The repository currently provides preflight/replay wrappers and docs, not fleet automation or a control plane. An organisation can integrate the wrappers into Ansible/Intune pipelines, but must create and review its own deployment manifests, config, log transport, policy, and tests. See [gap-fix status](gap-fix-status.md).
