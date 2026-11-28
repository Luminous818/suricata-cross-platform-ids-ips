#!/usr/bin/env bash
# Offline PCAP replay only. No live interface capture or firewall interaction.
set -euo pipefail
config=""; pcap=""; output=""
usage(){ echo 'Usage: replay-pcap.sh --config FILE --pcap FILE --output DIRECTORY'; }
while (($#)); do
 case "$1" in
  --config) (($# >= 2)) || { usage >&2; exit 2; }; config=$2; shift 2 ;;
  --pcap) (($# >= 2)) || { usage >&2; exit 2; }; pcap=$2; shift 2 ;;
  --output) (($# >= 2)) || { usage >&2; exit 2; }; output=$2; shift 2 ;;
  -h|--help) usage; exit 0 ;;
  *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
 esac
done
[[ -n "$config" && -n "$pcap" && -n "$output" ]] || { usage >&2; exit 2; }
[[ -r "$config" ]] || { echo "Config is not readable." >&2; exit 1; }
[[ -r "$pcap" ]] || { echo "PCAP is not readable." >&2; exit 1; }
command -v suricata >/dev/null 2>&1 || { echo "suricata executable not found." >&2; exit 1; }
mkdir -p -- "$output"
suricata -T -c "$config"
# Use argument separation; paths are never interpolated into a shell command string.
suricata -c "$config" -r "$pcap" -l "$output"
echo "Replay finished. Inspect EVE/log output under: $output"
