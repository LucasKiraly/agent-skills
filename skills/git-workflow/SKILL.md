---
name: git-workflow
description: Manages Git branches, atomic commits, and remote pushes with explicit confirmation gates. Use when creating or naming branches, staging and committing changes, or pushing commits to a remote.
---

# Git Workflow

Follow established repository conventions when they conflict with these defaults. Write branch names and commit messages in English.

## Workflow

1. **Inspect workspace and history**

   Inspect repository status, diffs, and recent commit history to understand pending changes and local conventions. Flag secrets or unintended artifacts before staging.

2. **Check target branch**

   When managing branches or when pending changes sit on `main`, follow [references/branching.md](references/branching.md).

3. **Plan atomic commits**

   When preparing commits, follow [references/conventional-commits.md](references/conventional-commits.md).

   Group pending changes into atomic commits, using non-interactive hunk staging when a file mixes unrelated edits. Present the commit plan (target branch, paths/scope, and messages) and **wait for explicit confirmation** before staging or committing.

4. **Stage, verify, and commit**

   For each approved commit, stage only its explicit paths or hunks, verify the staged diff against the plan, and commit without bypassing hooks (`--no-verify`). On hook failure, fix the root cause and retry rather than amending. Verify working tree status afterward.

5. **Push with explicit authorization**

   Never push automatically. Present the commits to be pushed, target remote, and branch, and **wait for explicit confirmation**. Never force-push or rewrite published history unless explicitly requested.
