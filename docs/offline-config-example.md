# Suricata offline replay example

This is a **non-production template** for PCAP replay only. It demonstrates the intended EVE JSON event output and inclusion of the local test rule concept. It is not a complete sensor config: capture backend, privilege handling, service settings, storage limits, and platform-specific paths are intentionally omitted.

Use a config and rules directory from the exact Suricata release. Confirm config keys against that release's official docs and run `suricata -T -c <config>` before use. `scripts/replay-pcap.*` expects EVE output at `<output>/eve.json` for strict canary mode; configure the EVE filename accordingly.

```yaml
vars:
  address-groups:
    HOME_NET: "[192.168.0.0/16,10.0.0.0/8,172.16.0.0/12]"

default-rule-path: /opt/suricata/rules
rule-files:
  - suricata.rules
  - local.rules

outputs:
  - eve-log:
      enabled: yes
      filetype: regular
      filename: eve.json
      types:
        - alert
        - dns
        - tls
        - http
        - flow

# No Linux/Windows live capture config is provided here.
```
