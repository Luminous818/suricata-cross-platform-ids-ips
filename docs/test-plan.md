# Test plan and honest status

## Current status: NOT TESTED

Repository files have been committed, but Linux and Windows scripts have not been executed on target hosts in this environment. No exact OS versions, Suricata builds, configs, capture drivers, PCAPs, or test evidence were provided. The replay wrappers, canary, UI, and runtime behavior are not verified. Do not mark checklist items complete without evidence.

For every run record commit SHA, test date, OS/build, Suricata version, exact command, exit code, expected/actual result, and sanitized logs.

## Linux acceptance

- [ ] `bash -n scripts/install-linux.sh scripts/replay-pcap.sh` succeeds.
- [ ] Preflight rejects non-Linux, missing Suricata, and non-8.x version.
- [ ] Config test failure returns non-zero; valid config is tested using installed binary.
- [ ] `--check` leaves filesystem unchanged; `--apply` only creates chosen project-local marker.
- [ ] Offline benign and authorized detection PCAPs produce expected outputs.
- [ ] Canary SID 9900001 appears when rule is loaded and appropriate ICMP test traffic is replayed.
- [ ] Replay does not invoke live capture or modify firewall state.

## Windows acceptance (PowerShell 7+)

- [ ] Parse scripts using PowerShell parser; run PSScriptAnalyzer if available.
- [ ] Preflight rejects missing Suricata and non-8.x version; config test failure blocks further work.
- [ ] `-Check` makes no changes; `-Apply` creates only the chosen local marker.
- [ ] Replay benign and authorized PCAPs; verify expected alert output and no firewall changes.
- [ ] Verify native argument handling with paths containing spaces; no command-string construction.
- [ ] Record exact Suricata build and capture driver for any separate live-capture test.

## Shared content tests

- [ ] Review local canary against installed Suricata's rule test mode.
- [ ] Verify no secrets or real credentials in UI; UI is visibly labeled demo.
- [ ] Inspect resulting EVE files for access and retention policy.

## Future production gates, not implemented

Before claiming production readiness, separately implement and test: ET Open scheduled update with candidate validation and rollback; live reload behavior; bounded EVE storage and rotation; systemd hardening/watchdog/resource limits on Linux; Windows service configuration if supported; EveBox deployment with management-only binding/TLS/auth; backend auth/CSRF/audit/input validation; packet-drop and canary alerts; failure injection (engine crash/hang, bad rule/config, full disk, flood, reload under load); and Linux IPS fail-open, protected allowlist, TTL/cap/dry-run, staged rollout and one-command revert.

Do destructive/load/failure tests only in isolated labs. A planned test is not a passed test.
