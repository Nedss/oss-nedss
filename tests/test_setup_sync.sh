#!/usr/bin/env bash
set -u
# shellcheck disable=SC1091
. "$(cd "$(dirname "$0")" && pwd -P)/test_helper.sh"
test_setup
trap test_teardown EXIT

fake_bin="$TEST_TMP/fake-bin"
mkdir -p "$fake_bin"
cp "$TEST_ROOT/tests/fixtures/codex" "$fake_bin/codex"
chmod +x "$fake_bin/codex"
export PATH="$fake_bin:$PATH"
export CODEX_FAKE_STATE="$TEST_TMP/codex-state"

source_copy="$TEST_TMP/source"
mkdir -p "$source_copy"
cp -R "$TEST_ROOT/." "$source_copy/"
rm -rf "$source_copy/dist" "$source_copy/marketplace/plugins"
assert_success "$source_copy/bin/oss-skills" setup
assert_success "$source_copy/bin/oss-skills" setup
TEST_COUNT=$((TEST_COUNT + 1))
if [ "$(grep -c '^plugin marketplace add ' "$CODEX_FAKE_STATE/calls")" -eq 1 ] &&
  [ "$(grep -c '^plugin add oss-skills@oss-nedss$' "$CODEX_FAKE_STATE/calls")" -eq 2 ]; then
  printf 'ok %d - setup registers once and installs on every run\n' "$TEST_COUNT"
else
  printf 'not ok %d - setup was not idempotent\n' "$TEST_COUNT"
  TEST_FAILURES=$((TEST_FAILURES + 1))
fi

publisher="$TEST_TMP/publisher"
remote="$TEST_TMP/remote.git"
working="$TEST_TMP/working"
mkdir -p "$publisher"
cp -R "$TEST_ROOT/." "$publisher/"
rm -rf "$publisher/dist" "$publisher/marketplace/plugins" "$publisher/.git"
git -C "$publisher" init -q
git -C "$publisher" config user.email tests@example.invalid
git -C "$publisher" config user.name tests
git -C "$publisher" add .
git -C "$publisher" commit -qm initial
git init -q --bare "$remote"
git -C "$publisher" remote add origin "$remote"
git -C "$publisher" push -qu origin HEAD:main
git --git-dir="$remote" symbolic-ref HEAD refs/heads/main
git clone -q "$remote" "$working"

printf '\nSynced content.\n' >>"$publisher/skills/python/SKILL.md"
git -C "$publisher" add skills/python/SKILL.md
git -C "$publisher" commit -qm update
git -C "$publisher" push -q origin HEAD:main
export CODEX_FAKE_STATE="$TEST_TMP/sync-state"
assert_success "$working/bin/oss-skills" sync
assert_success grep -q 'Synced content' "$working/skills/python/SKILL.md"

printf 'dirty\n' >>"$working/VERSION"
assert_failure "$working/bin/oss-skills" sync
git -C "$working" checkout -q -- VERSION

git -C "$working" checkout -q --detach
assert_failure "$working/bin/oss-skills" sync
git -C "$working" checkout -q main

git -C "$working" branch --unset-upstream
assert_failure "$working/bin/oss-skills" sync
git -C "$working" branch --set-upstream-to=origin/main main >/dev/null

before=$(oss_sha256 "$working/marketplace/plugins/oss-skills/SHA256SUMS")
printf '%s\n' '[Missing](references/not-there.md)' >>"$publisher/skills/python/SKILL.md"
git -C "$publisher" add skills/python/SKILL.md
git -C "$publisher" commit -qm invalid-remote
git -C "$publisher" push -q origin HEAD:main
assert_failure "$working/bin/oss-skills" sync
after=$(oss_sha256 "$working/marketplace/plugins/oss-skills/SHA256SUMS")
TEST_COUNT=$((TEST_COUNT + 1))
if [ "$before" = "$after" ]; then
  printf 'ok %d - invalid sync preserved previous marketplace plugin\n' "$TEST_COUNT"
else
  printf 'not ok %d - invalid sync changed marketplace plugin\n' "$TEST_COUNT"
  TEST_FAILURES=$((TEST_FAILURES + 1))
fi

sed '$d' "$publisher/skills/python/SKILL.md" >"$publisher/skills/python/SKILL.md.new"
mv "$publisher/skills/python/SKILL.md.new" "$publisher/skills/python/SKILL.md"
git -C "$publisher" add skills/python/SKILL.md
git -C "$publisher" commit -qm repair-remote
git -C "$publisher" push -q origin HEAD:main
assert_success "$working/bin/oss-skills" sync

git -C "$working" config user.email tests@example.invalid
git -C "$working" config user.name tests
printf '\nLocal divergence.\n' >>"$working/skills/python/SKILL.md"
git -C "$working" add skills/python/SKILL.md
git -C "$working" commit -qm local-divergence
printf '\nRemote divergence.\n' >>"$publisher/skills/develop-from-spec/SKILL.md"
git -C "$publisher" add skills/develop-from-spec/SKILL.md
git -C "$publisher" commit -qm remote-divergence
git -C "$publisher" push -q origin HEAD:main
assert_failure "$working/bin/oss-skills" sync

finish_tests
