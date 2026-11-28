# Windows fleet integration

Use the organisation's approved Intune, Group Policy, or endpoint management system to install the approved Suricata package/build and any required capture driver. This repository does not install binaries, drivers, services, or firewall rules. Validate the selected official build and capture mode from version-matched Suricata documentation.

Recommended rollout:

1. Start with offline PCAP qualification on a Windows test host using `scripts/install-windows.ps1` and `scripts/replay-pcap.ps1`.
2. Record PowerShell, OS, Suricata build, configuration, and driver versions.
3. Deploy to a small passive pilot using signed/reviewed configuration artifacts from the approved endpoint platform.
4. Verify EVE files/forwarding, resource use, rule age, canary, and logs in the central monitoring system.
5. Expand by rings and retain known-good installer/config/rules for rollback.

No Windows IPS or Windows Firewall blocking is implemented. Do not enable a driver or service mode based on assumptions; use official release documentation and organisation security policy.
