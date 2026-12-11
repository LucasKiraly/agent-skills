---
name: python-development
description: Python development guidelines when writing, updating, or reviewing Python code.
---

# Python Development

Python code is clear, modular, well-typed, and verified with automated checks. Code, docstrings, comments, and messages are written in English, targeting Python 3.15 unless `pyproject.toml` declares an older version.

Existing repository conventions take precedence unless the user asks to refactor toward these guidelines.

## Workflow

1. **Inspect project context**

   Read `pyproject.toml` and neighboring modules to understand the project's setup and conventions before editing.

2. **Consult references as needed**

   - [Project structure](references/project-structure.md): Organizing projects, packages, and directories.
   - [Code style](references/style.md): Writing or refactoring Python code.
   - [Docstrings](references/docstrings.md): Writing or updating docstrings.
   - [Logging](references/logging.md): Configuring logging and writing log statements.
   - [Testing](references/testing.md): Writing or updating unit tests.

3. **Implement and test**

   When a change warrants unit tests, write the failing test first from the expected behavior before implementing the code. Write clear, typed code and keep docstrings up to date, skipping unit tests for exploratory work, trivial code, and third-party behavior.

4. **Verify**

   Run [scripts/verify.sh](scripts/verify.sh) against the modified paths:

   ```bash
   bash <skill-dir>/scripts/verify.sh <paths...>
   ```

   Fix root causes and re-run until all available checks pass, avoiding inline suppressions unless justified.

   If `verify.sh` reports missing tools, inform the user and offer to install them using the suggested command. Do not install packages or modify `pyproject.toml` without user confirmation.
