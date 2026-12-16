---
name: code-review
description: Performs a critical, read-only code review of uncommitted changes, branch diffs, or pull requests. Use when reviewing code before committing, auditing a branch before merging, or reviewing a pull request.
---

# Code Review

Review code strictly in read-only mode. Never edit files during a review without explicit confirmation. Question design choices, added complexity, and hidden assumptions instead of assuming the author's approach is right. Follow established repository conventions and installed stack skills when evaluating language-specific details.

## Workflow

1. **Inspect the diff and surrounding context**

   Inspect the target diff (uncommitted changes, staged changes, or branch diff against `main`). Read surrounding code, callers, and related tests so every finding is grounded in actual repository context rather than the diff in isolation.

   If a task specification or implementation plan (such as `plan-<slug>.md`) is available, read it to verify intent.

2. **Audit for high-signal issues**

   Focus on defects that automated linters and type checkers cannot catch:

   - Correctness bugs, subtle regressions, and unhandled edge cases.
   - Broken contracts, backward-compatibility risks, and unintended side effects.
   - Security flaws, data leaks, and unsafe error handling.
   - Missing or weak test coverage for critical behavior and failure paths, or tests that merely mirror implementation details.
   - Missing expected behaviors, unstated assumptions, deviations from the plan, or scope creep.
   - Unnecessary abstractions, indirection, or dead code that do not justify their complexity.

   Skip formatting nitpicks and mechanical issues already enforced by linters or formatters.

3. **Report findings with a clear verdict**

   Present findings grouped by severity:

   - **Blocker**: Bugs, security risks, data loss, or contract breaks that must be fixed before committing or merging.
   - **Suggestion**: Concrete improvements to clarity, design, or maintainability worth considering.
   - **Question**: Ambiguous intent or assumptions that need author clarification.

   For each finding, include `file:line`, the concrete impact, and a concise fix direction. If no meaningful issues exist, state that briefly and approve without inventing nitpicks.

   End with a clear verdict (`Ready to commit` / `Approve` or `Changes requested`), then **wait for explicit confirmation** before applying any fixes.
