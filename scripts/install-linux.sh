#!/usr/bin/env bash
# Safe Linux preflight scaffold. Deliberately does not install packages or alter networking.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  install-linux.sh --check
  install-linux.sh --apply [--state-dir PATH]

--check: inspect OS and Suricata major version without changing the host.
--apply: perform the same checks and create only the selected state directory
         and a README marker. No package/service/config/firewall changes.
EOF
}

mode=""
state_dir="./var"
while (($#)); do
  case "$1" in
    --check) [[ -z "$mode" ]] || { echo "Choose one mode." >&2; exit 2; }; mode=check; shift ;;
    --apply) [[ -z "$mode" ]] || { echo "Choose one mode." >&2; exit 2; }; mode=apply; shift ;;
    --state-dir) (($# >= 2)) || { echo "--state-dir needs a path." >&2; exit 2; }; state_dir=$2; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done
[[ -n "$mode" ]] || { usage >&2; exit 2; }

[[ "$(uname -s)" == Linux ]] || { echo "This preflight only supports Linux; Windows/macOS are documentation-only targets." >&2; exit 1; }
[[ -r /etc/os-release ]] || { echo "Cannot identify Linux distribution (/etc/os-release missing)." >&2; exit 1; }
# shellcheck disable=SC1091
. /etc/os-release
printf 'Detected: %s %s\n' "${PRETTY_NAME:-unknown Linux}" "${VERSION_ID:-}"

command -v suricata >/dev/null 2>&1 || { echo "Suricata is not installed. Install using the official instructions for this OS." >&2; exit 1; }
version_output=$(suricata -V 2>&1) || { echo "Could not query Suricata version." >&2; exit 1; }
printf '%s\n' "$version_output"
if ! grep -Eq '(^|[^0-9])8\.[0-9]+(\.[0-9]+)?([^0-9]|$)' <<<"$version_output"; then
  echo "Expected a Suricata 8.x version. Verify installed version and official support policy." >&2
  exit 1
fi

if [[ "$mode" == check ]]; then
  echo "Preflight passed. No changes made. This does not validate capture, configuration, rules, or IPS safety."
  exit 0
fi

mkdir -p -- "$state_dir"
cat >"$state_dir/README.txt" <<'EOF'
Local project state directory created by scripts/install-linux.sh.
No Suricata configuration, service, package, interface, firewall, or log settings were changed.
EOF
printf 'Created state directory: %s\n' "$state_dir"
echo "Preflight complete. No sensor was installed or activated."
