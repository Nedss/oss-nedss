---
name: python
description: "Develop, review, test, or configure Python projects according to the user's standards: uv project and dependency management, Ruff formatting and linting, pytest tests, modern built-in typing, useful docstrings, clear decomposition, 100-character lines, and centralized commands through a proposed justfile. Use whenever Codex creates a Python project or writes, modifies, reviews, fixes, tests, packages, or configures Python code."
---

# Python Development

Apply these standards to all Python work. Inspect repository instructions and existing configuration first. Preserve stricter compatible project rules; never silently weaken checks or migrate an existing project.

## Manage projects with uv

Initialize every new Python project with `uv` and use its standard `pyproject.toml` and `uv.lock` workflow. Choose the appropriate `uv init` application, package, or library layout for the requested deliverable. Manage runtime and development dependencies with `uv add` rather than editing resolved environments manually. Run project tools through `uv run`.

For an existing non-uv project, explain the mismatch and propose a migration; do not migrate without user approval.

## Configure Ruff and pytest

Read [project-configuration.md](references/project-configuration.md) when creating or updating project configuration. Set Ruff's maximum line length to 100 and enable these required rule families at minimum: `E`, `W`, `F`, `B`, `UP`, `N`, `S`, `PLC`, `PLR`, and `PTH`.

Do not add broad ignores or `noqa` markers merely to make checks pass. Fix the underlying issue. Add a narrow, documented exception only when the rule is genuinely inappropriate and the user or existing project policy permits it.

Use pytest for tests. Add `pytest` as a development dependency with uv when absent. Cover expected behavior, errors, edge cases, and regressions in proportion to the change.

## Write maintainable Python

Use modern built-in generic types such as `list`, `dict`, `tuple`, and `set`. Import from `typing` only for concepts not provided directly by the supported Python version. Type public APIs and all code where annotations improve correctness or comprehension. Avoid legacy aliases such as `typing.List` when built-in syntax is supported.

Write meaningful docstrings for modules, public classes, public functions, and non-obvious internal APIs. Describe intent, important parameters, return values, raised exceptions, and constraints without restating the implementation.

Prefer expressive names, small cohesive functions, early validation, and clear control flow. Write comments only for non-obvious reasoning, invariants, workarounds, or external constraints. If a comment is needed to narrate complicated mechanics, first try to simplify or split the code.

## Centralize commands with Just

Check for `justfile` or `Justfile`. If neither exists, propose creating one and wait for approval. Do not create it implicitly. When approved, include the useful commands for that project, normally formatting, linting, tests, and any relevant type-checking, run, build, or Docker commands. Use uv-backed commands such as `uv run pytest` and `uv run ruff check .`.

If a justfile already exists, reuse its recipes and propose focused additions for missing commands rather than replacing its conventions.

## Verify every change

After generating or modifying Python code, run at minimum:

```bash
uv run ruff format .
uv run ruff check .
uv run pytest
```

Run the equivalent existing just recipes when they faithfully execute these commands. Also run configured type checks and relevant builds or smoke tests. Apply formatting changes, fix lint failures, and rerun affected checks. Report actual results and clearly identify any command that could not run; never claim compliance from inspection alone.
