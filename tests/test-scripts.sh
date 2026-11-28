#!/usr/bin/env bash
set -euo pipefail

fail=0
for script in scripts/*.sh; do
  bash -n "$script" || fail=1
done

if command -v shellcheck >/dev/null 2>&1; then
  shellcheck scripts/*.sh || fail=1
else
  echo 'SKIP: shellcheck not installed'
fi

if command -v markdownlint >/dev/null 2>&1; then
  markdownlint README.md docs/*.md || fail=1
else
  echo 'SKIP: markdownlint not installed'
fi
exit "$fail"
