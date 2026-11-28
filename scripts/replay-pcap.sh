#!/usr/bin/env bash
# Safe offline replay verifier for Linux. Requires Python 3 for strict JSON checks.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage:
  scripts/replay-pcap.sh --config FILE --pcap FILE --output DIR [--strict]

Validates config/rules then replays an authorized offline PCAP into a NEW or
empty output directory. It never opens a live interface or changes firewall state.
--strict requires a real EVE JSON alert event with local canary SID 9900001.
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
if [[ $strict -eq 1 ]]; then command -v python3 >/dev/null || { echo "Strict mode requires python3" >&2; exit 1; }; fi
if [[ -d "$output" ]] && [[ -n "$(find "$output" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
  echo "Output directory must be empty to prevent stale-log false positives: $output" >&2
  exit 1
fi
mkdir -p -- "$output"
suricata -T -c "$config" || { echo "Suricata config/rule test failed" >&2; exit 1; }
suricata -c "$config" -r "$pcap" -l "$output" || { echo "PCAP replay failed" >&2; exit 1; }

if [[ $strict -eq 1 ]]; then
  eve="$output/eve.json"
  [[ -r "$eve" ]] || { echo "Strict check requires $eve; configure EVE filename/path accordingly" >&2; exit 1; }
  python3 - "$eve" <<'PY'
import json
import sys
path = sys.argv[1]
try:
    with open(path, encoding="utf-8") as stream:
        found = any(
            event.get("event_type") == "alert"
            and isinstance(event.get("alert"), dict)
            and event["alert"].get("signature_id") == 9900001
            for line in stream if line.strip()
            for event in [json.loads(line)]
        )
except (OSError, json.JSONDecodeError) as error:
    print(f"Cannot validate EVE JSON: {error}", file=sys.stderr)
    raise SystemExit(2)
if not found:
    print("Canary event not found: expected alert signature_id 9900001", file=sys.stderr)
    raise SystemExit(1)
print("Canary event verified: alert signature_id 9900001")
PY
fi
printf 'Replay complete: %s\n' "$output"
