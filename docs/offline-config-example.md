# Suricata offline replay example

This file is a template, not a claimed-tested deployment config. Copying it without the exact release's validation is unsafe. Preserve the local canary include and EVE-only logging when adapting it.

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

# Linux live capture is intentionally omitted.
# Offline replay uses the -r PCAP and -l output arguments supplied by scripts.
```

After installing Suricata 8.x, verify every key against the exact installed documentation and run:

```sh
suricata -T -c /path/to/suricata.yaml
```

Do not use this template as `/etc/suricata/suricata.yaml` without completing capture, runmode, resource, logging, and platform settings.
