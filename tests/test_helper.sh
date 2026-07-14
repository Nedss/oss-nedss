#!/usr/bin/env bash

TEST_ROOT=$(cd "$(dirname "$0")/.." && pwd -P)
# shellcheck disable=SC1091
# shellcheck source=../lib/common.sh
. "$TEST_ROOT/lib/common.sh"
TEST_TMP=''
TEST_FAILURES=0
TEST_COUNT=0

test_setup() { TEST_TMP=$(mktemp -d "${TMPDIR:-/tmp}/oss-skills-test.XXXXXX"); }
test_teardown() { [ -z "$TEST_TMP" ] || rm -rf "$TEST_TMP"; }

assert_success() {
  TEST_COUNT=$((TEST_COUNT + 1))
  if ! "$@" >"$TEST_TMP/stdout" 2>"$TEST_TMP/stderr"; then
    printf 'not ok %d - expected success: %s\n' "$TEST_COUNT" "$*"
    sed 's/^/  /' "$TEST_TMP/stderr"
    TEST_FAILURES=$((TEST_FAILURES + 1))
  else
    printf 'ok %d - %s\n' "$TEST_COUNT" "$*"
  fi
}

assert_failure() {
  TEST_COUNT=$((TEST_COUNT + 1))
  if "$@" >"$TEST_TMP/stdout" 2>"$TEST_TMP/stderr"; then
    printf 'not ok %d - expected failure: %s\n' "$TEST_COUNT" "$*"
    TEST_FAILURES=$((TEST_FAILURES + 1))
  else
    printf 'ok %d - rejected: %s\n' "$TEST_COUNT" "$*"
  fi
}

make_source() {
  local destination=$1 skill_name=${2:-demo}
  mkdir -p "$destination/platforms/codex" "$destination/skills/$skill_name/references"
  cp "$TEST_ROOT/VERSION" "$destination/VERSION"
  cp "$TEST_ROOT/platforms/codex/plugin.json" "$destination/platforms/codex/plugin.json"
  printf '%s\n' "$skill_name" >"$destination/skills.list"
  {
    printf '%s\n' '---' "name: $skill_name" 'description: Test skill' '---' '' '# Test'
    printf '%s\n' '[Reference](references/ok.md)'
  } >"$destination/skills/$skill_name/SKILL.md"
  printf '# Reference\n' >"$destination/skills/$skill_name/references/ok.md"
}

finish_tests() {
  if [ "$TEST_FAILURES" -ne 0 ]; then
    printf '%d of %d tests failed\n' "$TEST_FAILURES" "$TEST_COUNT" >&2
    return 1
  fi
  printf 'All %d tests passed\n' "$TEST_COUNT"
}
