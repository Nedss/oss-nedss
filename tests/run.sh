#!/usr/bin/env bash
set -u
ROOT=$(cd "$(dirname "$0")" && pwd -P)
status=0
for test_file in "$ROOT"/test_*.sh; do
  case $test_file in */test_helper.sh) continue ;; esac
  printf '\n%s\n' "==> $(basename "$test_file")"
  bash "$test_file" || status=1
done
exit "$status"
