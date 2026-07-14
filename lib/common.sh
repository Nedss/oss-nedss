#!/usr/bin/env bash

oss_error() { printf 'error: %s\n' "$*" >&2; }

oss_die() {
  local code=$1
  shift
  oss_error "$*"
  return "$code"
}

oss_abspath_dir() { (cd "$1" 2>/dev/null && pwd -P); }

oss_require_command() {
  command -v "$1" >/dev/null 2>&1 || oss_die 5 "required command not found: $1"
}

oss_safe_name() {
  case $1 in '' | *[!a-z0-9-]* | -* | *- | *--*) return 1 ;; esac
  return 0
}

oss_sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    oss_die 5 "neither sha256sum nor shasum is available"
  fi
}

oss_json_escape() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g; s/	/\\t/g'
}

oss_source_revision() {
  git -C "$1" rev-parse --verify HEAD 2>/dev/null || printf 'unknown\n'
}

oss_make_staging_dir() {
  local destination=$1 parent
  parent=$(dirname "$destination")
  mkdir -p "$parent" || return 1
  mktemp -d "$parent/.oss-skills.XXXXXX"
}

oss_remove_path() {
  local path=$1
  case $path in '' | / | . | ..)
    oss_die 5 "refusing to remove unsafe path: $path"
    return
    ;;
  esac
  rm -rf "$path"
}

oss_promote() {
  local staged=$1 destination=$2 allow_unmanaged=${3:-false} backup=''
  if [ -e "$destination" ]; then
    if [ ! -f "$destination/.oss-skills-managed" ] && [ "$allow_unmanaged" != true ]; then
      oss_die 5 "destination is not managed by oss-skills: $destination"
      return
    fi
    backup="${destination}.backup.$$"
    mv "$destination" "$backup" || return 5
  fi
  if mv "$staged" "$destination"; then
    [ -z "$backup" ] || oss_remove_path "$backup"
    return 0
  fi
  [ -z "$backup" ] || mv "$backup" "$destination"
  oss_die 5 "could not promote staged plugin to $destination"
}
