# Conventional Commits

Follow the Conventional Commits specification.

## Subject line

Use `<type>(<scope>): <description>`, omitting `(<scope>)` when global or unhelpful. Keep it within 72 characters with a lowercase imperative description, no trailing period, and a lowercase kebab-case scope matching repository history.

```text
feat(checkout): support coupon codes
fix(payments): handle missing gateway token
chore: update pre-commit hooks
```

## Body and breaking changes

Add a body only when the subject alone cannot convey *why* (motivation, trade-offs, or edge cases). Mark breaking changes with `!` and include a `BREAKING CHANGE:` footer when needed.

```text
refactor(payments)!: require a gateway when creating a checkout

Checkout no longer creates a default gateway.
Tests can now inject a fake gateway without patching internal state.

BREAKING CHANGE: `Checkout` now requires a `gateway` argument.
```
