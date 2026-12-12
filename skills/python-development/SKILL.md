---
name: python-development
description: Guides Python project structure, code style, docstrings, logging, TDD, and automated verification. Use when writing, refactoring, testing, or reviewing Python code.
---

# Python Development

Follow established repository conventions unless the user asks to refactor toward these defaults. Write code, docstrings, comments, and messages in English, targeting Python 3.15 unless `pyproject.toml` declares an older version.

## Workflow

1. **Inspect project context**

   Read `pyproject.toml` and neighboring modules to understand the project's setup, target Python version, and local conventions before editing.

2. **Test and implement**

   Follow the references relevant to the task:

   - Organizing projects, packages, or modules: [references/project-structure.md](references/project-structure.md)
   - Writing or refactoring code: [references/style.md](references/style.md)
   - Writing or updating docstrings: [references/docstrings.md](references/docstrings.md)
   - Configuring logging or emitting logs: [references/logging.md](references/logging.md)
   - Writing or updating unit tests: [references/testing.md](references/testing.md)

   When a change warrants unit tests, follow red-green-refactor TDD: write the failing test first and verify it fails before writing production code.

3. **Verify**

   Run [scripts/verify.sh](scripts/verify.sh) against the modified paths, including matching test paths when tests exist (or omit paths to check the full repository):

   ```bash
   bash <skill-dir>/scripts/verify.sh <paths...>
   ```

   Fix root causes and re-run until all available checks pass, avoiding inline suppressions unless justified. If `verify.sh` reports missing tools, inform the user and **wait for explicit confirmation** before installing packages or modifying `pyproject.toml`.
