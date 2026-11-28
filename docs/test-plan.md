# Test plan and honest status

## Current status: NOT TESTED

Repository source has been committed but scripts have not been executed on target Linux or Windows hosts here. No exact OS versions, Suricata builds, configs, capture drivers, PCAPs, or test evidence were provided. No production, live capture, service, collector, fail-open, IPS, rollback, or authentication claim is verified.

For each test record commit SHA, test date, OS/build, Suricata version, exact command, exit code, expected/actual result, and sanitized evidence.

## Script-only checks

- [ ] `bash -n scripts/install-linux.sh scripts/replay-pcap.sh` succeeds.
- [ ] PowerShell parser validates both `.ps1` files on PowerShell 7.
- [ ] Linux/Windows preflight rejects missing Suricata and non-8.x versions.
- [ ] Config validation failure prevents replay.
- [ ] Replay rejects a non-empty output directory so stale EVE data cannot satisfy strict checks.
- [ ] Strict mode parses EVE JSON and requires an alert event with numeric SID 9900001.
- [ ] Paths containing spaces work; no shell command string is constructed from paths.
- [ ] Neither replay wrapper invokes live capture or changes firewall state.

## Linux passive lab

- [ ] Validate configuration and rules using the exact installed binary.
- [ ] Replay benign and authorized detection PCAPs; compare expected EVE events.
- [ ] Canary SID 9900001 fires only when its rule is loaded and corresponding test traffic exists.
- [ ] Verify EVE permissions/rotation/quota, packet/drop counters, resource usage and time sync.
- [ ] Verify collector outage and full-disk behavior without host/network stall.

## Windows passive lab

- [ ] Test on supported Windows versions with documented official build/capture prerequisites.
- [ ] Replay matching benign and authorized PCAPs; compare event fields.
- [ ] Verify no firewall changes; test only approved passive live capture separately.
- [ ] Record event output path, driver, service mode, and resource behavior.

## Organisation pilot and future IPS gates

- [ ] Confirm topology, protected ranges, ownership, retention, SOC response and rollback.
- [ ] Deploy one pilot sensor, verify EVE forwarding and central health/packet-drop/rule-age/canary monitoring.
- [ ] Test configuration-management rollout and rollback in lab.
- [ ] Linux IPS remains a separate future gate: NFQUEUE vs AF_PACKET justified; allowlist enforced in firewall; fail-open demonstrated; staged alert-only then approved drops; TTL/cap/dry-run and revert tested.
- [ ] Failure injection in isolated lab: engine kill/hang, bad rules/config, full disk, flood, reload under load, collector outage, host reboot, allowlist attempt, and unauthorized control-plane requests.

Planned tests are not passed tests. Do not test failure/flood behavior on production or third-party networks.
