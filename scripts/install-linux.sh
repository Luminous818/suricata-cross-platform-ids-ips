#!/usr/bin/env bash
# Linux preflight only. Never installs packages or changes networking.
set -euo pipefail
usage(){ cat <<'EOF'
Usage: install-linux.sh --check [--config FILE]
       install-linux.sh --apply [--config FILE] [--state-dir PATH]

Checks Linux and Suricata 8.x. If --config is given, runs Suricata's config test.
--apply only creates a project-local state directory and marker; it does not
install packages, start services, enable capture, or edit firewall/config files.
EOF
}
mode=""; state_dir="./var"; config=""
while (($#)); do
 case "$1" in
  --check|--apply) [[ -z "$mode" ]] || { echo "Choose one mode." >&2; exit 2; }; mode=${1#--}; shift ;;
  --config) (($# >= 2)) || { echo "--config needs a file." >&2; exit 2; }; config=$2; shift 2 ;;
  --state-dir) (($# >= 2)) || { echo "--state-dir needs a path." >&2; exit 2; }; state_dir=$2; shift 2 ;;
  -h|--help) usage; exit 0 ;;
  *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
 esac
done
[[ -n "$mode" ]] || { usage >&2; exit 2; }
[[ "$(uname -s)" == Linux ]] || { echo "Linux is required." >&2; exit 1; }
[[ -r /etc/os-release ]] || { echo "Cannot identify Linux distribution." >&2; exit 1; }
# shellcheck disable=SC1091
. /etc/os-release
printf 'Detected: %s %s\n' "${PRETTY_NAME:-Linux}" "${VERSION_ID:-}"
command -v suricata >/dev/null 2>&1 || { echo "Suricata is missing; install from official instructions." >&2; exit 1; }
version_output=$(suricata -V 2>&1) || { echo "Could not query Suricata version." >&2; exit 1; }
printf '%s\n' "$version_output"
grep -Eq '(^|[^0-9])8\.[0-9]+(\.[0-9]+)?([^0-9]|$)' <<<"$version_output" || { echo "Expected Suricata 8.x." >&2; exit 1; }
if [[ -n "$config" ]]; then
 [[ -r "$config" ]] || { echo "Config is not readable: $config" >&2; exit 1; }
 suricata -T -c "$config"
fi
if [[ "$mode" == apply ]]; then
 mkdir -p -- "$state_dir"
 printf '%s\n' 'Local project state only; no system services or firewall changes.' >"$state_dir/README.txt"
 printf 'Created state directory: %s\n' "$state_dir"
else
 echo "Preflight passed. No changes made. Live capture and IPS safety are not validated."
fi
