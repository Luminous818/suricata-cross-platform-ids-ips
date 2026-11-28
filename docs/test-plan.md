# Verification plan and test report

## Current report

**Status: not tested on a sensor.** No Linux, Windows, or macOS target host; network topology; interfaces; throughput; deployment config; representative PCAPs; or test evidence was supplied. No claim of production readiness, detection coverage, fail-open behavior, rollback, UI security, or cross-platform capture is made.

The GitHub repository content was written, but the scripts and UI have not been executed in this environment. Record a commit SHA, OS/build details, test date, command, result, and sanitized evidence for each test before marking one passed.

## Phase gates

### Phase 0 — repository and scope
- [ ] Review threat model and platform matrix.
- [ ] Confirm the project remains passive-only until the environment is specified.
- [ ] Inspect scripts/UI for unsafe shell invocation, secrets, and unexpected host changes.

### Phase 1 — Linux passive lab
- [ ] Verify Suricata 8.x and `suricata-update` versions; archive official release/docs references.
- [ ] Validate configuration and rules using the installed binary's test mode.
- [ ] Replay a benign PCAP and confirm expected low/no alert volume.
- [ ] Replay a safe, authorized test PCAP and confirm expected signature events.
- [ ] Run the local canary in an isolated lab; confirm EVE JSON event and timestamp.
- [ ] Verify EVE rotation, bounded disk usage, permissions, and behavior on full disk.
- [ ] Confirm packet counters and drop counters under representative load.

### Phase 2 — Windows/macOS passive demonstration
- [ ] Record exact OS, Suricata build, capture driver/backend, and supported capture mode.
- [ ] Replay the same benign and authorized test PCAPs; compare expected event fields.
- [ ] Test live capture only on an owned lab interface and verify the correct interface receives traffic.
- [ ] Explicitly verify no inline/firewall changes occur.

### Phase 3 — operations and UI
- [ ] Deploy EveBox using version-specific official docs; verify SQLite storage and access restriction.
- [ ] For any future control API, test authentication, CSRF, session expiry, rate limits, audit records, typed input validation, and no shell interpolation.
- [ ] Verify UI binds only to management access through the approved reverse proxy; no monitored-interface listener.
- [ ] Review logs for secrets and verify retention/permissions.

### Phase 4 — Linux IPS (future, separate approval)
- [ ] Confirm traffic path and choose NFQUEUE or AF_PACKET with written topology justification.
- [ ] Start alert-only, then enable only explicitly approved rule categories.
- [ ] Verify allowlist at firewall enforcement layer: gateway, DNS, management, admin, updates.
- [ ] Test engine kill/hang, queue overflow, reload under load, bad config/rule, full disk, packet flood, and host reboot.
- [ ] Prove fail-open behavior and out-of-band access; document fail-closed option and decision.
- [ ] Verify staged rollout, temporary-block TTL/global cap/dry-run, allowlist immunity, manual unblock, and one-command revert.

## Failure-injection matrix (must be isolated)

| Injection | Expected safe result | Evidence required |
|---|---|---|
| Kill engine | Traffic continues in fail-open deployment; alert emitted | Traffic probe, service journal, timestamped alert |
| Engine hang | Watchdog detects and recovers without unintended traffic loss | Watchdog event, recovery time, traffic probe |
| Bad rule/config | Candidate rejected; active known-good remains | Test-mode output and hashes before/after |
| Full disk | Logging degradation is visible; no host/network stall | Disk state, process health, traffic probe, alert |
| Packet flood/overload | Documented load shedding/drop counters; no unbounded stall | Offered/load rates, counters, latency, CPU/memory |
| Reload under load | No unacceptable traffic interruption; rules become active | Reload logs, before/after rule count, traffic probe |
| Protected-address block request | Rejected by enforcement layer | Attempt and firewall state proving no block |
| UI unauthorized/CSRF request | Rejected and audit event recorded | HTTP response and audit entry |

A required test is not a passed test. Do not run flood/failure tests on production or third-party networks.
