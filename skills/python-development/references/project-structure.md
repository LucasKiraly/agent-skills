# Project Structure

Organize projects by business domain using vertical-slice architecture (Netflix Dispatch style) rather than by technical layer.

## Directory layout

Place application code in a top-level package (`<package>/`), with shared infrastructure at the root, domain subpackages containing only needed modules, and `tests/` mirroring the domain layout. For distributable libraries, use `src/<package>/` instead.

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

Include only the modules a domain needs. Omit empty placeholder files.

- `models.py`: Data models, schemas, or ORM entities owned by the domain.
- `service.py`: Domain business logic and orchestration functions.
- `views.py` (or `router.py`): Transport handlers that delegate work to `service.py`.
- `enums.py`: Domain enumerations.
- `exceptions.py`: Domain-specific exception classes.
- `flows.py`: Multi-step workflows that coordinate several services or external integrations.

## Boundaries and imports

- Keep transport layers thin, delegating business logic to `service.py`.
- Call across domains only through the target domain's public interface, never private helpers or internal storage.
- Keep shared modules at the package root small and cross-cutting.
- Avoid catch-all utility modules such as `utils.py`.
- Register domain models in a single root `models.py` when a migration tool requires centralized discovery.
