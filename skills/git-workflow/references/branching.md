# Branching

Use trunk-based development off `main` with short-lived, single-task branches deleted after merge.

## Naming

Use `<type>/<short-description>` in lowercase kebab-case, where `<type>` is a Conventional Commits type and `<short-description>` identifies the task without opening the diff.

```text
feat/coupon-codes
fix/missing-gateway-token
refactor/checkout-gateway
docs/readme-usage
```

## Working on `main`

In shared repositories, avoid committing directly to `main`. If pending changes sit on `main`, propose moving them to a dedicated branch unless the user prefers committing directly.
