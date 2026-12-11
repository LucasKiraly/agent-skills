# Branching

Branching follows a simple trunk-based workflow that keeps `main` clean and deployable, avoiding long-lived intermediate branches such as `develop` or `release`.

## Branch lifecycle

- `main` is the single permanent branch.
- Work happens on short-lived branches created directly from `main`.
- Each branch focuses on a single task, feature, or fix.
- Branches are deleted after they are merged.

## Naming

Branch names follow `<type>/<short-description>` in lowercase kebab-case.

- The prefix comes from the same types used in commit messages.
- The description is concise and specific enough to identify the work without opening the diff.

```text
feat/coupon-codes
fix/missing-gateway-token
refactor/checkout-gateway
docs/readme-usage
```

## Working with `main`

In shared repositories, changes live on short-lived branches rather than going directly to `main`. When pending changes sit on `main`, a dedicated branch is suggested unless the user prefers committing directly.

## Keeping branches updated

Short-lived branches stay close to `main` to minimize merge conflicts. Rebasing or rewriting commits on a branch that has already been pushed requires explicit user confirmation.
