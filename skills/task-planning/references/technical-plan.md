# Technical Plan

Write a single self-contained plan saved to `plan-<slug>.md` for user validation and hand-off to a smaller execution agent. Cover only agreed requirements in plain natural language, omitting embedded code, tool commands, and verification details owned by stack skills.

## Structure

- **Goal**: One or two sentences stating what will be built or changed and why.
- **Approach**: Chosen technical strategy and key modeling decisions.
- **Expected behavior**: Observable outcomes, edge cases, and invariants that prove completion.
- **Tasks**: Ordered checklist of single-responsibility deliverables rather than bundled modules or algorithms. Name affected files when modifying an existing codebase.

Write tasks as imperative deliverables and expected behaviors as observable outcomes. Use direct, plain sentences without redundant bold prefixes.

```markdown title="plan-geodesic-distance.md"
# Plan: Geodesic distance calculation

## Goal

Calculate the distance in kilometers between two geographic coordinates using the Haversine formula with Earth's mean radius (`6371.0088` km).

## Approach

Use the Python standard library to implement a dedicated domain error, an immutable coordinate that validates bounds on creation, and a pure distance calculation function.

## Expected behavior

- Equal origin and destination coordinates return `0.0`.
- Known coordinate pairs match the expected Haversine distance within floating-point tolerance.
- Opposite points on Earth return half of Earth's circumference.
- Latitude outside `[-90, 90]` or longitude outside `[-180, 180]` raises `InvalidCoordinateError`.
- `NaN` or infinite values raise `InvalidCoordinateError`.

## Tasks

- [ ] Define `InvalidCoordinateError` for out-of-range or non-finite coordinates.
- [ ] Define an immutable `Coordinate` that validates latitude and longitude bounds on creation.
- [ ] Compute the great-circle distance in kilometers between two coordinates.
```
