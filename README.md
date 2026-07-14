# OSS Skills

Version and distribute personal agent skills from one Git repository. The current adapter builds a
self-contained Codex plugin; canonical skills remain portable so a Claude Code adapter can be added
later.

## Requirements

- Bash 3.2 or newer
- Git for the `update` command
- standard Unix tools (`awk`, `sed`, `find`, `sort`, `cp`, `mv`)
- either `sha256sum` (typical Linux) or `shasum` (included with macOS)

No Python, Rust toolchain, Apple Developer account, signing identity, or `jq` is required at runtime.

## Repository model

- `skills/` is the canonical, platform-neutral source.
- `skills.list` selects the skills included in the collection.
- `platforms/codex/` contains reviewed Codex metadata.
- `dist/` and `marketplace/plugins/` are generated and never authoritative.
- `marketplace/.agents/plugins/marketplace.json` is the repository-local Codex catalog.

Installed plugins are outputs. Edit canonical skills here, commit them, and update installations from
Git; do not edit an installed copy and expect two-way synchronization.

## Commands

For the normal workflow, use only these two commands:

```bash
# Once, after cloning the repository on a machine:
bin/oss-skills setup

# Whenever you want to fetch and install updates:
bin/oss-skills sync
```

`setup` validates and builds the plugin, registers the local marketplace when necessary, and installs
the plugin in Codex. `sync` requires a clean checkout with an upstream branch, performs only a
fast-forward pull, then runs the same validated installation. Start a new Codex thread afterward.

The lower-level commands remain available for development and pinned deployments:

```bash
bin/oss-skills validate
bin/oss-skills build
bin/oss-skills install --destination "$HOME/plugins/oss-skills"
bin/oss-skills update \
  --repo https://github.com/OWNER/REPOSITORY.git \
  --ref v0.1.0 \
  --destination "$HOME/plugins/oss-skills"
```

`update` requires an explicit branch, tag, or commit. Prefer immutable tags or commit hashes. The
installed CLI clones the selected source but treats it only as data: it never sources or executes
scripts from the fetched checkout.

Use `install --replace` only when intentionally replacing an unmanaged destination. Regular updates
refuse unmanaged paths.

## Codex marketplace

`setup` normally handles all of this. Its equivalent manual commands are:

```bash
bin/oss-skills build --output marketplace/plugins/oss-skills
codex plugin marketplace add "$(pwd)/marketplace"
codex plugin add oss-skills@oss-nedss
```

The tool does not modify `~/.agents/plugins/marketplace.json`; it registers this repository's explicit
marketplace through the supported Codex CLI.

## GitHub publication and rollback

1. Create a Git repository and push it to GitHub.
2. Run CI and review the deterministic build and plugin-validation checks.
3. Tag reviewed revisions, for example `git tag v0.1.0`, then push the tag.
4. Run `bin/oss-skills setup` once on each clone; later run `bin/oss-skills sync`.

`sync` follows the current branch's configured upstream. It refuses dirty, detached, missing-upstream,
or divergent repositories. For immutable revisions, use the lower-level `update --ref` command.

Rollback by running `update` with an earlier tag or commit. Installation is staged beside the target;
if validation or promotion fails, the existing managed installation is preserved.

## Adding and maintaining skills

Copy a complete self-contained directory to `skills/<name>/`, add the kebab-case name to
`skills.list`, and run `bin/oss-skills validate`. Relative Markdown links must remain inside the skill.
Symlinks and parent-directory traversal are rejected because installed plugin caches cannot reliably
resolve external content.

The current `python` and `develop-from-spec` directories are explicit snapshots of the corresponding
local Codex skills. Refreshing them is a reviewed maintainer operation, not an automatic reverse sync.

## Future Claude Code adapter

The portable subset consists of a skill directory, `SKILL.md` YAML frontmatter, relative references,
and self-contained resources. A Claude adapter can copy the same selected directories and provide its
own `.claude-plugin/plugin.json` and marketplace. Vendor-specific agents, hooks, permissions, and
manifest fields belong in `platforms/claude/`, not in the canonical build logic.

Claude Code copies installed marketplace plugins into a cache, reinforcing the self-contained build
rule used here.

## Development

```bash
tests/run.sh
shellcheck -s bash bin/oss-skills lib/*.sh tests/*.sh
shfmt -d -i 2 bin lib tests
```

Tests use temporary directories, local Git repositories, and a fake `codex` executable. They do not
access the network or modify personal Codex configuration.
