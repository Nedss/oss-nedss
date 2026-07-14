# Python Project Configuration

Use this baseline for a new project and merge it carefully with existing `pyproject.toml` settings. Preserve project metadata and stricter compatible rules.

```toml
[dependency-groups]
dev = [
    "pytest",
    "ruff",
]

[tool.ruff]
line-length = 100

[tool.ruff.lint]
select = [
    "E",   # pycodestyle errors
    "W",   # pycodestyle warnings
    "F",   # Pyflakes
    "B",   # flake8-bugbear
    "UP",  # pyupgrade
    "N",   # pep8-naming
    "S",   # flake8-bandit security checks
    "PLC", # Pylint conventions
    "PLR", # Pylint refactoring suggestions
    "PTH", # prefer pathlib
]

[tool.pytest.ini_options]
testpaths = ["tests"]
```

Add dependencies with commands rather than copying versionless entries blindly:

```bash
uv add --dev ruff pytest
```

Adapt the dependency-group syntax only when the project's supported uv version or established configuration requires another form. Commit `uv.lock` for applications and other reproducible projects unless repository policy explicitly says otherwise.

When proposing a justfile, adapt this minimal shape to the project:

```just
format:
    uv run ruff format .

lint:
    uv run ruff check .

test:
    uv run pytest

check: format lint test
```

Do not add Docker, run, build, or deployment recipes unless the project actually uses them. Preserve existing recipe names and conventions when extending an existing justfile.
