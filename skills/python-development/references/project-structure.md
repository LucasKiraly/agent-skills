# Project Structure

Projects are organized by business domain rather than by technical layer, following the vertical-slice style popularized by Netflix Dispatch.

Grouping code by domain keeps related models, business logic, endpoints, and errors together, making features easy to read, evolve, and remove.

## Directory layout

Application code lives in a top-level package (`<package>/`), with shared infrastructure at the package root. Distributable libraries can place the package under `src/<package>/` instead.

Each domain is a subpackage containing only the modules it needs.

Tests live under `tests/` and mirror the domain layout.

```text
shop/
├── pyproject.toml
├── shop/
│   ├── __init__.py
│   ├── main.py             # Application entrypoint and startup wiring
│   ├── config.py           # Typed application settings
│   ├── logging_config.py   # Logging configuration
│   ├── models.py           # Shared base models or ORM registry
│   ├── database/           # Session management and DB helpers
│   ├── orders/
│   │   ├── __init__.py
│   │   ├── enums.py
│   │   ├── exceptions.py
│   │   ├── models.py
│   │   ├── service.py
│   │   └── views.py
│   ├── payments/
│   │   ├── __init__.py
│   │   ├── exceptions.py
│   │   ├── gateway.py
│   │   └── service.py
│   └── catalog/
│       ├── __init__.py
│       ├── models.py
│       └── service.py
└── tests/
    ├── orders/
    │   └── test_service.py
    ├── payments/
    │   └── test_service.py
    └── catalog/
        └── test_service.py
```

## Domain modules

A domain contains only the modules it actually needs. Empty placeholder files are omitted.

- `models.py`: Data models, schemas, or ORM entities owned by the domain.
- `service.py`: Domain business logic and orchestration functions.
- `views.py` (or `router.py`): Transport handlers that delegate work to `service.py`.
- `enums.py`: Domain enumerations.
- `exceptions.py`: Domain-specific exception classes.
- `flows.py`: Multi-step workflows that coordinate several services or external integrations.

## Boundaries and imports

- Transport layers stay thin, delegating business logic to `service.py`.
- Cross-domain calls use the target domain's public interface rather than private helpers or internal storage.
- Shared modules at the package root stay small and genuinely cross-cutting.
- Catch-all utility modules such as `utils.py` are avoided.
- When a migration tool requires centralized model discovery, domain models are registered in a single root `models.py`.
