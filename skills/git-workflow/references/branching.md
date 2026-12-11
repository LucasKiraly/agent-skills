# Branching

Branching follows a simple trunk-based workflow (GitHub Flow), keeping `main` always clean and deployable.

Long-lived intermediate branches such as `develop` or `release` are avoided.

## Branch lifecycle

- `main` is the single permanent branch.
- Work happens on short-lived branches created directly from `main`.
- Each branch focuses on a single task, feature, or fix.
- Branches are deleted after they are merged.

## Naming

Branch names are lowercase kebab-case with a short type prefix matching the nature of the change.

```text
<type>/<short-description>
```

```text
feat/coupon-codes
```

```text
fix/missing-gateway-token
```

```text
refactor/checkout-gateway
```

```text
docs/readme-usage
```

- The prefix comes from the same types used in commit messages.
- The description is concise and specific enough to identify the work without opening the diff.

## Working with `main`

In shared repositories, changes are made on a short-lived branch rather than committed directly to `main`.

When the workspace is on `main` with pending changes, creating a dedicated branch is suggested unless the user prefers committing directly to `main`.

## Keeping branches updated

Short-lived branches stay close to `main` to minimize merge conflicts.

Rebasing or rewriting commits on a branch that has already been pushed requires explicit user confirmation.
