# Technical Plan

An implementation plan is a single self-contained document designed for user validation and hand-off to a smaller execution agent. It describes intent, ordered steps, and expected behavior in natural, human-readable language rather than embedded code or tool-specific commands.

## Structure

The plan is saved to `plan-<slug>.md` (for example, `plan-geodesic-distance.md`) covering the full scope of the work.

- **Goal**: A short, natural paragraph stating what will be built, the chosen approach, and any non-obvious out-of-scope boundaries.
- **Steps**: An ordered `- [ ]` checklist covering one function or responsibility per item, updated to `- [x]` as each step completes.
- **Expected behavior**: Observable outcomes, edge cases, and invariants that prove the work is complete, kept independent of language-specific tools.

## Writing guidelines

- Steps and expected behaviors are direct, plain sentences without redundant bold prefixes.
- Steps focus on deliverables and behavior rather than tooling commands.
- File paths appear only when needed to disambiguate existing modules in the repository.
- Out-of-scope items appear only when they resolve genuine ambiguity or scope-creep risk.

## Example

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
- Real coordinate pairs return the expected distance in kilometers.
- Opposite points on Earth return half of Earth's circumference.
- Latitude outside `[-90, 90]` or longitude outside `[-180, 180]` raises the invalid coordinate error.
- `NaN` or infinite values raise the invalid coordinate error.
```
