#!/usr/bin/env bash
# Safe offline replay verifier for Linux.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage:
  scripts/replay-pcap.sh --config FILE --pcap FILE --output DIR [--strict]

Validates config/rules, then replays an authorized offline PCAP.
It never opens a live interface or changes nftables/firewall state.
USAGE
}

config="" pcap="" output="" strict=0
while (($#)); do
  case "$1" in
    --config) [[ $# -ge 2 ]] || { usage >&2; exit 2; }; config=$2; shift 2 ;;
    --pcap) [[ $# -ge 2 ]] || { usage >&2; exit 2; }; pcap=$2; shift 2 ;;
    --output) [[ $# -ge 2 ]] || { usage >&2; exit 2; }; output=$2; shift 2 ;;
    --strict) strict=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

[[ -n "$config" && -n "$pcap" && -n "$output" ]] || { usage >&2; exit 2; }
[[ -r "$config" ]] || { echo "Config not readable: $config" >&2; exit 1; }
[[ -r "$pcap" ]] || { echo "PCAP not readable: $pcap" >&2; exit 1; }
command -v suricata >/dev/null || { echo "suricata is not on PATH" >&2; exit 1; }

# Offline mode must never touch live capture or firewall policy.
mkdir -p -- "$output"
suricata -T -c "$config" || { echo "Suricata config/rule test failed" >&2; exit 1; }
suricata -c "$config" -r "$pcap" -l "$output" --runmode=single || {
  echo "PCAP replay failed" >&2
  exit 1
}

if [[ $strict -eq 1 ]]; then
  eve="$output/eve.json"
  [[ -r "$eve" ]] || { echo "Strict check requires $eve" >&2; exit 1; }
  if ! grep -Fq '9900001' "$eve"; then
    echo "Strict canary check failed: SID 9900001 not found" >&2
    exit 1
  fi
fi
printf 'Replay complete: %s\n' "$output"
