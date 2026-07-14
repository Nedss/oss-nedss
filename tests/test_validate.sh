#!/usr/bin/env bash
set -u
# shellcheck disable=SC1091
. "$(cd "$(dirname "$0")" && pwd -P)/test_helper.sh"
test_setup
trap test_teardown EXIT

assert_success "$TEST_ROOT/bin/oss-skills" validate

make_source "$TEST_TMP/valid"
assert_success "$TEST_ROOT/bin/oss-skills" validate --source "$TEST_TMP/valid"

make_source "$TEST_TMP/missing"
rm "$TEST_TMP/missing/skills/demo/references/ok.md"
assert_failure "$TEST_ROOT/bin/oss-skills" validate --source "$TEST_TMP/missing"

make_source "$TEST_TMP/duplicate"
printf 'demo\n' >>"$TEST_TMP/duplicate/skills.list"
assert_failure "$TEST_ROOT/bin/oss-skills" validate --source "$TEST_TMP/duplicate"

make_source "$TEST_TMP/unsafe"
printf '../escape\n' >"$TEST_TMP/unsafe/skills.list"
assert_failure "$TEST_ROOT/bin/oss-skills" validate --source "$TEST_TMP/unsafe"

make_source "$TEST_TMP/traversal"
printf '%s\n' '[Bad](../outside.md)' >>"$TEST_TMP/traversal/skills/demo/SKILL.md"
assert_failure "$TEST_ROOT/bin/oss-skills" validate --source "$TEST_TMP/traversal"

make_source "$TEST_TMP/symlink"
ln -s "$TEST_TMP/outside" "$TEST_TMP/symlink/skills/demo/linked"
assert_failure "$TEST_ROOT/bin/oss-skills" validate --source "$TEST_TMP/symlink"

make_source "$TEST_TMP/metadata"
sed 's/"oss-skills"/"wrong-name"/' "$TEST_TMP/metadata/platforms/codex/plugin.json" \
  >"$TEST_TMP/metadata/platforms/codex/plugin.json.new"
mv "$TEST_TMP/metadata/platforms/codex/plugin.json.new" \
  "$TEST_TMP/metadata/platforms/codex/plugin.json"
assert_failure "$TEST_ROOT/bin/oss-skills" validate --source "$TEST_TMP/metadata"

finish_tests
