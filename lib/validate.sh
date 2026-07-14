#!/usr/bin/env bash

oss_frontmatter_name() {
  awk 'NR == 1 && $0 == "---" { f=1; next } f && $0 == "---" { exit }
       f && /^name:[[:space:]]*/ { sub(/^name:[[:space:]]*/, ""); gsub(/^"|"$/, ""); print; exit }' "$1"
}

oss_validate_references() {
  local skill_dir=$1 file target clean
  while IFS= read -r file; do
    while IFS= read -r target; do
      target=${target#](}
      target=${target%)}
      target=${target%%#*}
      target=${target%%\?*}
      case $target in '' | \#* | http://* | https://* | mailto:*) continue ;; esac
      case $target in /* | ../* | */../* | */..)
        oss_error "unsafe reference in $file: $target"
        return 1
        ;;
      esac
      clean="$skill_dir/$target"
      [ -e "$clean" ] || {
        oss_error "missing reference in $file: $target"
        return 1
      }
    done < <(grep -Eo '\]\([^)]*\)' "$file" 2>/dev/null || true)
  done < <(find "$skill_dir" -type f -name '*.md' -print | LC_ALL=C sort)
}

oss_validate_manifest() {
  local manifest=$1 version=$2 key
  [ -f "$manifest" ] || {
    oss_error "missing Codex manifest: $manifest"
    return 1
  }
  grep -Eq '"name"[[:space:]]*:[[:space:]]*"oss-skills"' "$manifest" || {
    oss_error "Codex manifest has an invalid name"
    return 1
  }
  grep -Fq '"version": "'"$version"'"' "$manifest" || {
    oss_error "Codex manifest version does not match VERSION"
    return 1
  }
  for key in description author interface displayName shortDescription longDescription developerName category; do
    grep -q '"'"$key"'"' "$manifest" || {
      oss_error "Codex manifest is missing key: $key"
      return 1
    }
  done
}

oss_validate_source() {
  local source=$1 list skill name declared seen='|' version
  source=$(oss_abspath_dir "$source") || {
    oss_error "source directory not found: $1"
    return 3
  }
  [ -f "$source/VERSION" ] || {
    oss_error "missing VERSION"
    return 3
  }
  [ -f "$source/skills.list" ] || {
    oss_error "missing skills.list"
    return 3
  }
  version=$(sed -n '1p' "$source/VERSION")
  printf '%s\n' "$version" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+([+-][0-9A-Za-z.-]+)?$' || {
    oss_error "VERSION must use semantic versioning"
    return 3
  }
  oss_validate_manifest "$source/platforms/codex/plugin.json" "$version" || return 3
  list="$source/skills.list"
  while IFS= read -r name || [ -n "$name" ]; do
    case $name in '' | \#*) continue ;; esac
    oss_safe_name "$name" || {
      oss_error "unsafe skill name: $name"
      return 3
    }
    case $seen in *"|$name|"*)
      oss_error "duplicate skill name: $name"
      return 3
      ;;
    esac
    seen="${seen}${name}|"
    skill="$source/skills/$name"
    [ -d "$skill" ] || {
      oss_error "missing skill directory: $name"
      return 3
    }
    [ -f "$skill/SKILL.md" ] || {
      oss_error "missing SKILL.md for skill: $name"
      return 3
    }
    if find "$skill" -type l -print | grep -q .; then
      oss_error "symlinks are not allowed in skill: $name"
      return 3
    fi
    declared=$(oss_frontmatter_name "$skill/SKILL.md")
    [ -z "$declared" ] || [ "$declared" = "$name" ] || {
      oss_error "frontmatter name '$declared' does not match directory '$name'"
      return 3
    }
    oss_validate_references "$skill" || return 3
  done <"$list"
  [ "$seen" != '|' ] || {
    oss_error "skills.list selects no skills"
    return 3
  }
}

oss_verify_checksums() {
  local plugin=$1 expected path actual count=0
  [ -f "$plugin/SHA256SUMS" ] || {
    oss_error "missing SHA256SUMS"
    return 1
  }
  while read -r expected path; do
    [ -n "$expected" ] || continue
    case $path in '' | /* | ../* | */../*)
      oss_error "unsafe checksum path: $path"
      return 1
      ;;
    esac
    [ -f "$plugin/$path" ] || {
      oss_error "checksummed file is missing: $path"
      return 1
    }
    actual=$(oss_sha256 "$plugin/$path") || return 1
    [ "$actual" = "$expected" ] || {
      oss_error "checksum mismatch: $path"
      return 1
    }
    count=$((count + 1))
  done <"$plugin/SHA256SUMS"
  [ "$count" -gt 0 ] || {
    oss_error "SHA256SUMS is empty"
    return 1
  }
}

oss_validate_plugin() {
  local plugin=$1 version
  plugin=$(oss_abspath_dir "$plugin") || {
    oss_error "plugin directory not found: $1"
    return 3
  }
  [ -f "$plugin/.oss-skills-managed" ] || {
    oss_error "missing management marker"
    return 3
  }
  [ -f "$plugin/SOURCE.json" ] || {
    oss_error "missing SOURCE.json"
    return 3
  }
  version=$(sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$plugin/SOURCE.json")
  oss_validate_manifest "$plugin/.codex-plugin/plugin.json" "$version" || return 3
  [ -d "$plugin/skills" ] || {
    oss_error "missing generated skills directory"
    return 3
  }
  if find "$plugin" -type l -print | grep -q .; then
    oss_error "generated plugin contains symlinks"
    return 3
  fi
  oss_verify_checksums "$plugin" || return 3
}
