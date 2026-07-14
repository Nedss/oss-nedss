#!/usr/bin/env bash

oss_write_source_json() {
  local source=$1 output=$2 selected_ref=${3:-} version=$4 revision name first=true
  revision=$(oss_source_revision "$source")
  {
    printf '{\n  "version": "%s",\n' "$(oss_json_escape "$version")"
    printf '  "revision": "%s",\n' "$(oss_json_escape "$revision")"
    printf '  "ref": "%s",\n' "$(oss_json_escape "$selected_ref")"
    printf '  "skills": ['
    while IFS= read -r name || [ -n "$name" ]; do
      case $name in '' | \#*) continue ;; esac
      if [ "$first" = true ]; then first=false; else printf ', '; fi
      printf '"%s"' "$(oss_json_escape "$name")"
    done <"$source/skills.list"
    printf ']\n}\n'
  } >"$output"
}

oss_content_token() {
  local source=$1 aggregate file relative name digest token
  aggregate=$(mktemp "${TMPDIR:-/tmp}/oss-skills-content.XXXXXX") || return 1
  for relative in VERSION skills.list platforms/codex/plugin.json; do
    digest=$(oss_sha256 "$source/$relative") || {
      oss_remove_path "$aggregate"
      return 1
    }
    printf '%s  %s\n' "$digest" "$relative" >>"$aggregate"
  done
  while IFS= read -r name || [ -n "$name" ]; do
    case $name in '' | \#*) continue ;; esac
    while IFS= read -r file; do
      relative=${file#"$source/"}
      digest=$(oss_sha256 "$file") || {
        oss_remove_path "$aggregate"
        return 1
      }
      printf '%s  %s\n' "$digest" "$relative" >>"$aggregate"
    done < <(find "$source/skills/$name" -type f -print | LC_ALL=C sort)
  done <"$source/skills.list"
  token=$(oss_sha256 "$aggregate") || {
    oss_remove_path "$aggregate"
    return 1
  }
  oss_remove_path "$aggregate"
  printf '%.16s\n' "$token"
}

oss_write_checksums() {
  local plugin=$1 relative digest
  while IFS= read -r relative; do
    relative=${relative#./}
    digest=$(oss_sha256 "$plugin/$relative") || return 1
    printf '%s  %s\n' "$digest" "$relative"
  done < <(cd "$plugin" && find . -type f ! -name SHA256SUMS -print | LC_ALL=C sort) \
  >"$plugin/SHA256SUMS"
}

oss_build_plugin() {
  local source=$1 output=$2 selected_ref=${3:-} stage name token base_version generated_version
  source=$(oss_abspath_dir "$source") || return 3
  oss_validate_source "$source" || return $?
  stage=$(oss_make_staging_dir "$output") || {
    oss_error "could not create build staging directory"
    return 5
  }
  mkdir -p "$stage/.codex-plugin" "$stage/skills" || {
    oss_remove_path "$stage"
    return 5
  }
  token=$(oss_content_token "$source") || {
    oss_remove_path "$stage"
    return 5
  }
  base_version=$(sed -n '1p' "$source/VERSION")
  generated_version="${base_version}+codex.${token}"
  sed 's/"version"[[:space:]]*:[[:space:]]*"[^"]*"/"version": "'"$generated_version"'"/' \
    "$source/platforms/codex/plugin.json" >"$stage/.codex-plugin/plugin.json" || {
    oss_remove_path "$stage"
    return 5
  }
  while IFS= read -r name || [ -n "$name" ]; do
    case $name in '' | \#*) continue ;; esac
    cp -R "$source/skills/$name" "$stage/skills/$name" || {
      oss_remove_path "$stage"
      return 5
    }
  done <"$source/skills.list"
  printf 'oss-skills managed plugin\n' >"$stage/.oss-skills-managed"
  oss_write_source_json "$source" "$stage/SOURCE.json" "$selected_ref" "$generated_version" || {
    oss_remove_path "$stage"
    return 5
  }
  oss_write_checksums "$stage" || {
    oss_remove_path "$stage"
    return 5
  }
  oss_validate_plugin "$stage" || {
    oss_remove_path "$stage"
    return 3
  }
  oss_promote "$stage" "$output" false || {
    oss_remove_path "$stage" 2>/dev/null || true
    return 5
  }
  printf 'Built oss-skills plugin at %s (revision %s)\n' "$output" "$(oss_source_revision "$source")"
}
