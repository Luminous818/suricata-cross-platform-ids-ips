# Installation and operator runbook (scaffold)

## Scope and preconditions

The included installer is deliberately a **preflight**, not a production deployment script. It does not install Suricata or EveBox, edit `/etc/suricata`, create a systemd unit, enable capture, change nftables, open ports, or configure authentication. Those operations depend on distro, topology, addresses, package sources, and the exact installed Suricata build.

Before deploying, document:

- OS and exact release, kernel, Suricata build/version, and package source.
- Monitored interfaces and whether traffic arrives via TAP/SPAN; management interface and out-of-band access.
- Gateway, DNS, admin, management, and update-service addresses (protected allowlist).
- Expected throughput, packet rate, NICs/offload settings, storage capacity and retention.
- IDS-only vs IPS; for IPS, traffic path, Linux firewall manager, bypass behavior, and recovery procedure.

Do not proceed to inline mode if any of these are unknown.

## Linux preflight

Review `scripts/install-linux.sh`, then run:

```sh
./scripts/install-linux.sh --check
./scripts/install-linux.sh --apply --state-dir ./var
```

`--check` is non-mutating. `--apply` only creates the requested local state directory and writes a marker; it does not install or activate services. This behavior is intentional until host-specific information is supplied.

## Manual sensor setup (operator-owned)

1. Install a supported Suricata release and `suricata-update` using the official instructions for the chosen OS/release.
2. Create and review a config appropriate to the exact capture backend/topology. Start with passive mode and a management path that does not depend on the sensor's monitored NIC.
3. Add ET Open and the local rules file using the official `suricata-update` workflow. Inspect generated config/rules paths rather than assuming distro defaults.
4. Run Suricata's config/rule test mode using the exact installed binary and config. Do not activate if validation fails.
5. Start passively; confirm the process, EVE output, disk growth/rotation, packet/drop counters, and a controlled canary alert.
6. Deploy EveBox in its documented SQLite mode for a small lab, bound to management access only. Put it behind a TLS reverse proxy with authentication, CSRF protection for state-changing endpoints, and audit logging before remote access.
7. Keep this project's static UI prototype disconnected from real credentials and firewall actions.

## Rule update / rollback policy

The production updater is not implemented here. When added, it must:

- Fetch ET Open and local rules into a candidate directory; never overwrite the known-good set first.
- Record source, version/timestamp, hashes, and update result.
- Validate the candidate with the exact installed Suricata config/test mode.
- Promote using an atomic switch or documented equivalent, then use Suricata's supported live rule reload mechanism only after testing that exact version/run mode.
- Verify the new rule count and canary; on any failed validation/reload/health check, restore the previous set and prove rollback.
- Rate-limit updates, alert on stale rules, and preserve the last known-good ruleset.

Do not infer that a live reload or a service restart is safe for every capture mode. Test the actual selected run mode under representative load.

## IPS and temporary blocking

Not implemented. Do not apply a generic NFQUEUE/firewall example to a live host. A future Linux IPS component must have fail-open by default, verified queue bypass, protected allowlist in enforcement rules, TTL per block, global cap, dry-run default, input parsing with a vetted IP library, no shell-string construction, and a one-command revert. Fail-closed is only appropriate where the owner explicitly prioritizes containment over availability and has tested out-of-band recovery.

## Routine operations

- Check engine health, rules age, loaded rule count, capture/drop counters, disk use, log rotation, and canary evidence.
- Investigate false positives by reviewing the alert context and tuning a narrow local exception; do not disable broad rule groups without recording the reason and expiry/review date.
- Preserve relevant EVE events and PCAPs according to policy; restrict access and protect sensitive metadata.
- Upgrade in a lab first and keep package, config, rules, and known-good rollback artifacts.

## Incident handling

1. Confirm alert context and validate time, sensor, direction, signature, and affected asset.
2. Correlate with endpoint, firewall, DNS, and identity telemetry; Suricata alert alone is not proof of compromise.
3. Preserve logs/PCAP evidence under the organization's retention and privacy policy.
4. Contain through the organization's approved firewall/endpoint process. This scaffold does not auto-block.
5. Record disposition, false-positive tuning, and follow-up actions.
