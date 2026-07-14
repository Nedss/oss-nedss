#!/usr/bin/env bash

oss_update_plugin() {
  local repo=$1 ref=$2 destination=$3 work checkout revision
  oss_require_command git || return 4
  [ -f "$destination/.oss-skills-managed" ] || {
    oss_error "update destination is not an existing managed installation: $destination"
    return 5
  }
  work=$(oss_make_staging_dir "$destination") || return 5
  checkout="$work/source"
  if ! git clone --no-checkout -- "$repo" "$checkout" >/dev/null 2>&1; then
    oss_error "could not clone Git source: $repo"
    oss_remove_path "$work"
    return 4
  fi
  if git -C "$checkout" fetch --quiet origin "$ref" 2>/dev/null; then
    revision=$(git -C "$checkout" rev-parse --verify FETCH_HEAD)
  elif revision=$(git -C "$checkout" rev-parse --verify "$ref^{commit}" 2>/dev/null); then
    :
  else
    oss_error "Git ref not found: $ref"
    oss_remove_path "$work"
    return 4
  fi
  if ! git -C "$checkout" checkout --quiet --detach "$revision"; then
    oss_error "could not check out Git ref: $ref"
    oss_remove_path "$work"
    return 4
  fi
  if ! oss_install_plugin "$checkout" "$destination" false "$ref"; then
    oss_remove_path "$work"
    return 5
  fi
  oss_remove_path "$work"
  printf 'Updated oss-skills at %s to %s (%s)\n' "$destination" "$ref" "$revision"
}
