#!/usr/bin/env bash

oss_marketplace_root() {
  awk '
    /"name"[[:space:]]*:[[:space:]]*"oss-nedss"/ { found = 1 }
    found && /"root"[[:space:]]*:/ {
      sub(/^.*"root"[[:space:]]*:[[:space:]]*"/, "")
      sub(/".*$/, "")
      print
      exit
    }
  '
}

oss_codex_setup() {
  local source=$1 marketplace plugin output configured_root
  oss_require_command codex || return 5
  marketplace="$source/marketplace"
  plugin="$marketplace/plugins/oss-skills"
  [ -f "$marketplace/.agents/plugins/marketplace.json" ] || {
    oss_error "marketplace root is missing .agents/plugins/marketplace.json"
    return 5
  }
  oss_build_plugin "$source" "$plugin" || return $?

  output=$(codex plugin marketplace list --json) || {
    oss_error "could not list configured Codex marketplaces"
    return 5
  }
  configured_root=$(printf '%s\n' "$output" | oss_marketplace_root)
  if [ -n "$configured_root" ]; then
    configured_root=$(oss_abspath_dir "$configured_root") || {
      oss_error "configured oss-nedss marketplace no longer exists: $configured_root"
      return 5
    }
    if [ "$configured_root" != "$marketplace" ]; then
      oss_error "marketplace oss-nedss already points to another path: $configured_root"
      return 5
    fi
  elif ! codex plugin marketplace add "$marketplace" >/dev/null; then
    oss_error "could not register the oss-nedss marketplace"
    return 5
  fi

  if ! codex plugin add oss-skills@oss-nedss >/dev/null; then
    oss_error "could not install oss-skills from the marketplace"
    return 5
  fi
  printf 'OSS Skills is installed. Start a new Codex thread to load the updated skills.\n'
}

oss_sync() {
  local source=$1 branch upstream before after
  oss_require_command git || return 4
  git -C "$source" rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
    oss_error "sync requires a Git worktree"
    return 4
  }
  [ -z "$(git -C "$source" status --porcelain)" ] || {
    oss_error "sync requires a clean Git worktree"
    return 4
  }
  branch=$(git -C "$source" symbolic-ref --quiet --short HEAD) || {
    oss_error "sync refuses a detached HEAD"
    return 4
  }
  upstream=$(git -C "$source" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null) || {
    oss_error "branch '$branch' has no configured upstream"
    return 4
  }
  before=$(git -C "$source" rev-parse HEAD)
  if ! git -C "$source" pull --ff-only; then
    oss_error "could not fast-forward '$branch' from '$upstream'"
    return 4
  fi
  after=$(git -C "$source" rev-parse HEAD)
  oss_codex_setup "$source" || return $?
  printf 'Synchronized %s: %s -> %s\n' "$branch" "$before" "$after"
}
