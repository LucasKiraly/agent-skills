# Technical Plan

An implementation plan is a single self-contained document designed for user validation and hand-off to a smaller execution agent.

Even when a card groups a broad catalog activity, the plan breaks it into atomic tasks covering one function, class, or responsibility.

## Structure

One plan file (`plan.md`, or `plan-<slug>.md` when creating one plan per card) covers one confirmed card, or the entire request when the scope is small.

- **Context and decisions**: Card or issue reference, agreed choices from the interview, and what is out of scope.
- **TODO checklist**: Ordered `- [ ]` list at the top for quick review and progress tracking.
- **Atomic tasks**: Ordered by dependency, with one function or responsibility per task.
- **Stop conditions**: Concrete signals that the execution agent must stop and ask instead of improvising.

## Task fields

Each atomic task specifies four fields:

- **File**: Exact file path to create or modify.
- **Target**: Exact class, function, or method signature.
- **Behavior**: Exact logic, edge cases, and exceptions.
- **Verify**: Specific test or check confirming the task works.

## Example

```markdown
# Plan: Geodesic distance calculation

## Context and decisions
- **Card**: Implementar cálculo de distância geodésica entre coordenadas
- **Decisions**: Use Haversine with Earth mean radius `6371.0088` km, return distance in kilometers as `float`, and raise `InvalidCoordinateError` on invalid bounds.
- **Out of scope**: Road routing, elevation, and HTTP endpoints.

## TODO
- [ ] Task 1: Create `InvalidCoordinateError` in `geo/distances/exceptions.py`
- [ ] Task 2: Create `Coordinate` dataclass in `geo/distances/models.py`
- [ ] Task 3: Implement `calculate_distance_km` in `geo/distances/service.py`
- [ ] Task 4: Add unit tests in `tests/distances/test_service.py`
- [ ] Task 5: Run verification checks

## Tasks

### Task 1: Create `InvalidCoordinateError`
- **File**: `geo/distances/exceptions.py`
- **Target**: `class InvalidCoordinateError(ValueError)`
- **Behavior**: Domain exception raised when latitude or longitude is outside valid bounds.
- **Verify**: Importable from `geo.distances.exceptions`.

### Task 2: Create `Coordinate` dataclass
- **File**: `geo/distances/models.py`
- **Target**: `@dataclass(frozen=True, slots=True) class Coordinate` with `latitude: float` and `longitude: float`
- **Behavior**: Validate in `__post_init__` that `latitude` is in `[-90.0, 90.0]`, `longitude` is in `[-180.0, 180.0]`, and neither is `NaN` or infinite. Raise `InvalidCoordinateError` otherwise.
- **Verify**: Covered by validation tests in Task 4.

### Task 3: Implement `calculate_distance_km`
- **File**: `geo/distances/service.py`
- **Target**: `def calculate_distance_km(origin: Coordinate, destination: Coordinate) -> float`
- **Behavior**: Compute great-circle distance in kilometers using Haversine with `EARTH_RADIUS_KM = 6371.0088`, returning `0.0` when `origin == destination`.
- **Verify**: Covered by distance tests in Task 4.

### Task 4: Add unit tests
- **File**: `tests/distances/test_service.py`
- **Target**: `pytest` functions testing `Coordinate` and `calculate_distance_km`
- **Behavior**: Parametrize invalid bounds (`-90.1`, `90.1`, `nan`, `-180.1`, `180.1`, `inf`), verify identical points return `0.0`, and check known distances and antipodal points with `pytest.approx`.
- **Verify**: `pytest tests/distances/test_service.py` passes cleanly.

### Task 5: Run verification checks
- **File**: `geo/distances`, `tests/distances/test_service.py`
- **Target**: Linting, formatting, type checking, and unit tests
- **Behavior**: Run project checks against all modified paths and fix any root causes.
- **Verify**: All checks exit zero.

## Stop conditions
- `geo/` already defines a conflicting coordinate model or exception hierarchy.
- Required verification tools are missing (report without installing).
- Existing tests outside this plan fail unexpectedly.
```
