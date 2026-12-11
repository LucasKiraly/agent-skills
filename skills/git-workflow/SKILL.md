---
name: git-workflow
description: Git workflow guidelines when managing branches, creating commits, or pushing changes.
---

# Git Workflow

Git history is clean, atomic, and intentional. Each commit captures a single logical change, with branch names and commit messages written in English.

Existing repository conventions take precedence over the defaults in this skill.

## Workflow

1. **Inspect workspace and history**

   Inspect the workspace state, diffs, and recent commit history to understand all pending changes and local conventions. Verify that no sensitive files or unintended artifacts are included.

2. **Consult references as needed**

   - [Branching](references/branching.md): Creating, naming, or managing branches.
   - [Conventional Commits](references/conventional-commits.md): Writing or reviewing commit messages.

3. **Plan atomic commits**

   Group changes so each commit represents one logical change and leaves the repository in a coherent state. Split unrelated concerns into separate commits, using partial staging by hunks when a single file mixes unrelated edits.

   Present the proposed commits with their target branch, scope of changes, and messages, then wait for user confirmation before committing.

4. **Stage and commit**

   Stage only the explicit paths or hunks for each planned commit instead of staging the entire workspace at once. Commit without bypassing repository hooks unless explicitly requested.

5. **Push with authorization**

   Never push automatically after committing. State the commits to be pushed along with the target remote and branch, and wait for explicit user confirmation before pushing. Never rewrite published history or force-push unless explicitly requested.
