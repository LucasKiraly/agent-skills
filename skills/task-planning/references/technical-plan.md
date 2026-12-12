# Technical Plan

Write a single self-contained plan saved to `plan-<slug>.md` (for example, `plan-geodesic-distance.md`) for user validation and hand-off to a smaller execution agent. Use plain, natural language describing deliverables and behavior without embedded code or tool-specific commands.

## Structure

- **Goal**: Short paragraph stating what will be built, the chosen approach, and out-of-scope boundaries only when they resolve genuine ambiguity or scope-creep risk.
- **Steps**: Ordered `- [ ]` checklist with one function or responsibility per item. Include file paths only when needed to disambiguate existing modules.
- **Expected behavior**: Observable outcomes, edge cases, and invariants that prove completion.

Write steps and expected behaviors as direct, plain sentences without redundant bold prefixes.

```markdown
# Plan: Geodesic distance calculation

## Goal

Calculate the distance in kilometers between two geographic coordinates using the Haversine formula with Earth's mean radius (`6371.0088` km). Elevation and ellipsoid formulas such as Vincenty are out of scope.

## Steps

- [ ] Define a dedicated domain error for invalid latitude or longitude values.
- [ ] Model an immutable coordinate with latitude and longitude that validates its bounds on creation.
- [ ] Compute the great-circle distance in kilometers between an origin and a destination coordinate.

## Expected behavior

- Equal origin and destination coordinates return `0.0`.
- Known coordinate pairs match the expected Haversine distance within floating-point tolerance.
- Opposite points on Earth return half of Earth's circumference.
- Latitude outside `[-90, 90]` or longitude outside `[-180, 180]` raises the invalid coordinate error.
- `NaN` or infinite values raise the invalid coordinate error.
```
