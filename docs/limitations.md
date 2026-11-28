# Limitations and security notes

- Encrypted application payloads are not inspectable without authorized decryption. Depending on protocol and configuration, metadata may include exposed SNI, certificates/handshake details, supported TLS fingerprints such as JA3/JA4, endpoints, timing/volume, and flow behavior. ECH and protocol changes can hide metadata. Fingerprints are not identity or proof of malicious activity.
- Every ruleset can have false positives and misses. ET Open is not a coverage guarantee.
- Network monitoring does not replace patching, endpoint security, identity security, backups, or incident response.
- SPAN/TAP loss, asymmetric routing, offload/driver behavior, unsupported protocols, encryption, or overload can reduce visibility.
- Linux and Windows workflows are separate. Windows in this repo is passive/offline only; no Windows IPS is claimed. macOS is documentation-only.
- The wrappers test configs and replay offline files; they are not installers for Suricata, EveBox, drivers, services, log policy, or UI security.
- The UI is static sample content. It has no authentication, TLS, CSRF defenses, API, audit trail, or actions.
- Automatic blocking, block TTL/cap/dry-run, protected allowlists, live rule updates/rollback, canary scheduler/alert, EveBox integration, resource limits/watchdog, and production log quotas are not implemented.
- PCAP/EVE data may contain sensitive information; set access, retention, and legal controls.
- Patch Suricata using official advisories and release notes. Do not repeat vulnerability counts or fixed-version claims without verifying primary sources.
