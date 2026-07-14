#!/usr/bin/env bash

oss_install_plugin() {
  local source=$1 destination=$2 replace=${3:-false} selected_ref=${4:-}
  local work built
  work=$(oss_make_staging_dir "$destination") || return 5
  built="$work/plugin"
  if ! oss_build_plugin "$source" "$built" "$selected_ref"; then
    oss_remove_path "$work"
    return 5
  fi
  if ! oss_promote "$built" "$destination" "$replace"; then
    oss_remove_path "$work"
    return 5
  fi
  oss_remove_path "$work"
  printf 'Installed oss-skills plugin at %s\n' "$destination"
}
