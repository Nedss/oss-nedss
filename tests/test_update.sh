#!/usr/bin/env bash
set -u
# shellcheck disable=SC1091
. "$(cd "$(dirname "$0")" && pwd -P)/test_helper.sh"
test_setup
trap test_teardown EXIT

repo="$TEST_TMP/repository"
mkdir -p "$repo"
cp -R "$TEST_ROOT/." "$repo/"
rm -rf "$repo/dist" "$repo/.git"
git -C "$repo" init -q
git -C "$repo" config user.email tests@example.invalid
git -C "$repo" config user.name tests
git -C "$repo" add .
git -C "$repo" commit -qm initial
first_revision=$(git -C "$repo" rev-parse HEAD)

assert_success "$TEST_ROOT/bin/oss-skills" install --source "$repo" \
  --destination "$TEST_TMP/installed"
assert_success "$TEST_ROOT/bin/oss-skills" update --repo "$repo" --ref "$first_revision" \
  --destination "$TEST_TMP/installed"
assert_success grep -q "$first_revision" "$TEST_TMP/installed/SOURCE.json"

printf '%s\n' '[Missing](references/does-not-exist.md)' \
  >>"$repo/skills/python/SKILL.md"
git -C "$repo" add skills/python/SKILL.md
git -C "$repo" commit -qm invalid
bad_revision=$(git -C "$repo" rev-parse HEAD)
before=$(oss_sha256 "$TEST_TMP/installed/SHA256SUMS" 2>/dev/null || true)
assert_failure "$TEST_ROOT/bin/oss-skills" update --repo "$repo" --ref "$bad_revision" \
  --destination "$TEST_TMP/installed"
after=$(oss_sha256 "$TEST_TMP/installed/SHA256SUMS" 2>/dev/null || true)
TEST_COUNT=$((TEST_COUNT + 1))
if [ "$before" = "$after" ] && [ -n "$before" ]; then
  printf 'ok %d - failed update preserved managed destination\n' "$TEST_COUNT"
else
  printf 'not ok %d - failed update changed managed destination\n' "$TEST_COUNT"
  TEST_FAILURES=$((TEST_FAILURES + 1))
fi

finish_tests
