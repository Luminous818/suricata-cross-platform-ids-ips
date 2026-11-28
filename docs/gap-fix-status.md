# Delivery gaps closed in this pass

- Native Linux Bash and Windows PowerShell preflight/replay entry points are present.
- Offline replay now validates config/rules before replay and offers an explicit canary gate.
- Strict canary gates check only local SID `9900001`; they are not evidence of complete detection.
- Script syntax tests are added. They do not prove runtime behavior.
- Windows live capture, IPS, Windows Firewall mutation, and Windows service hardening remain outside scope.
- Linux live capture, IPS, nftables, systemd, EveBox, authentication, updater, rollback, and UI backend remain future implementation phases.

# Explicitly not done

No PCAP was added, no target host was available, and no live system could be tested. No claim is made that any runtime, network, rollback, fail-open, authentication, or Windows behavior works. Test output must be recorded against an actual host commit and captured PCAP.
