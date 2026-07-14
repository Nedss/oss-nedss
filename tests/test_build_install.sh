#!/usr/bin/env bash
set -u
# shellcheck disable=SC1091
. "$(cd "$(dirname "$0")" && pwd -P)/test_helper.sh"
test_setup
trap test_teardown EXIT

assert_success "$TEST_ROOT/bin/oss-skills" build --output "$TEST_TMP/build-a"
assert_success "$TEST_ROOT/bin/oss-skills" build --output "$TEST_TMP/build-b"
assert_success diff -ru "$TEST_TMP/build-a" "$TEST_TMP/build-b"
assert_success "$TEST_ROOT/bin/oss-skills" validate --plugin "$TEST_TMP/build-a"

mkdir -p "$TEST_TMP/source with spaces"
make_source "$TEST_TMP/source with spaces"
printf 'space-safe\n' >"$TEST_TMP/source with spaces/skills/demo/file with spaces.txt"
assert_success "$TEST_ROOT/bin/oss-skills" build --source "$TEST_TMP/source with spaces" \
  --output "$TEST_TMP/output with spaces/plugin"
assert_success "$TEST_ROOT/bin/oss-skills" validate --plugin "$TEST_TMP/output with spaces/plugin"

printf 'tampered\n' >>"$TEST_TMP/build-a/skills/python/SKILL.md"
assert_failure "$TEST_ROOT/bin/oss-skills" validate --plugin "$TEST_TMP/build-a"

assert_success "$TEST_ROOT/bin/oss-skills" install --destination "$TEST_TMP/installed"
printf 'user content\n' >"$TEST_TMP/unmanaged"
assert_failure "$TEST_ROOT/bin/oss-skills" install --destination "$TEST_TMP/unmanaged"

make_source "$TEST_TMP/invalid"
rm "$TEST_TMP/invalid/skills/demo/references/ok.md"
before=$(oss_sha256 "$TEST_TMP/installed/SHA256SUMS" 2>/dev/null || true)
assert_failure "$TEST_ROOT/bin/oss-skills" install \
  --source "$TEST_TMP/invalid" --destination "$TEST_TMP/installed"
after=$(oss_sha256 "$TEST_TMP/installed/SHA256SUMS" 2>/dev/null || true)
TEST_COUNT=$((TEST_COUNT + 1))
if [ "$before" = "$after" ] && [ -n "$before" ]; then
  printf 'ok %d - failed install preserved managed destination\n' "$TEST_COUNT"
else
  printf 'not ok %d - failed install changed managed destination\n' "$TEST_COUNT"
  TEST_FAILURES=$((TEST_FAILURES + 1))
fi

finish_tests
