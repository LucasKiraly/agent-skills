# Logging

Logging is configured declaratively through `logging.config.dictConfig` from a dedicated configuration module.

Events propagate to the root logger, which centralizes handlers and formatting, while named loggers identify the origin and adjust log levels when needed.

## Configuration

The logging configuration dictionary lives in its own module, separated from business logic and general settings.

- `"version": 1` and `"disable_existing_loggers": False` keep existing module loggers active.
- Handlers are attached only to the `root` logger.
- Entries under `"loggers"` keep propagation enabled and attach no handlers.
- Named loggers in the configuration are used only to adjust levels, such as quieting noisy dependencies.
- Logging is configured once at application startup, never at module import time.

Library packages do not configure logging or attach output handlers. They emit to `logging.getLogger(__name__)` and optionally attach a `logging.NullHandler()` at the package root.

```python
# shop/logging_config.py
import logging.config

LOGGING_CONFIG: dict[str, object] = {
    "version": 1,
    "disable_existing_loggers": False,
    "formatters": {
        "standard": {
            "format": "%(asctime)s %(levelname)s %(name)s %(message)s",
        },
    },
    "handlers": {
        "console": {
            "class": "logging.StreamHandler",
            "formatter": "standard",
            "stream": "ext://sys.stdout",
        },
    },
    "root": {
        "level": "INFO",
        "handlers": ["console"],
    },
    "loggers": {
        "httpx": {
            "level": "WARNING",
        },
    },
}


def configure_logging() -> None:
    logging.config.dictConfig(LOGGING_CONFIG)
```

```python
# shop/main.py
from shop.logging_config import configure_logging


def main() -> None:
    configure_logging()
```

## Writing log messages

Log messages describe concrete events with enough context to diagnose behavior without reading the source code.

- Each module creates its own logger with `logger = logging.getLogger(__name__)`.
- `print()` and root module helpers (`logging.info(...)`) are not used for logging.
- Messages use lazy `%`-formatting (`logger.info("Charged order %s", order.id)`) instead of f-strings.
- Messages include stable identifiers such as `order_id` or `gateway`.
- Structured fields are passed via `extra={...}` when using a structured formatter.
- Tight loops avoid per-item logs and summarize batch outcomes instead.

```python
import logging

logger = logging.getLogger(__name__)

def charge_order(order: Order, gateway: PaymentGateway) -> None:
    logger.info(
        "Charging order %s via %s",
        order.id,
        gateway.name,
        extra={"order_id": order.id, "gateway": gateway.name},
    )
```

## Log levels

The level reflects operational impact:

- `DEBUG`: Diagnostic detail for development or troubleshooting.
- `INFO`: Normal lifecycle milestones and significant domain events.
- `WARNING`: Unexpected but recoverable conditions.
- `ERROR`: An operation failed and could not recover.
- `CRITICAL`: Application-wide failure requiring immediate intervention.

## Exceptions

Failures are logged once at the boundary that handles them.

- Inside an `except` block, `logger.exception(...)` attaches the traceback automatically.
- Inner layers raise cleanly instead of logging and re-raising, avoiding duplicate tracebacks.

```python
def handle_checkout(order: Order, gateway: PaymentGateway) -> CheckoutResult:
    try:
        charge_order(order, gateway)
    except PaymentDeclinedError:
        logger.warning("Payment declined for order %s", order.id)
        return CheckoutResult.DECLINED
    except PaymentGatewayError:
        logger.exception("Payment gateway error for order %s", order.id)
        return CheckoutResult.FAILED
    return CheckoutResult.PAID
```

## Sensitive data

Secrets, credentials, and unnecessary personal data are never logged.

Opaque identifiers (`order_id`, `customer_id`) replace raw payloads and sensitive fields.
