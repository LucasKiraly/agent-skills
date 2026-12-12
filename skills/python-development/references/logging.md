# Logging

Configure logging declaratively through `logging.config.dictConfig` in a dedicated configuration module. Propagate events to the `root` logger for centralized handlers and formatting, using named loggers to identify origins and tune levels.

## Configuration

- Keep the logging configuration in its own module, separate from business logic and general settings.
- Set `"version": 1` and `"disable_existing_loggers": False` so existing module loggers stay active.
- Attach handlers only to the `root` logger.
- Keep propagation enabled and attach no handlers on entries under `"loggers"`.
- Use named loggers in `"loggers"` only to tune levels, such as quieting noisy dependencies.
- Configure logging once at application startup, never at module import time.
- In library packages, never configure logging or attach output handlers.
- Emit library logs to `logging.getLogger(__name__)` and optionally attach a `logging.NullHandler()` at the package root.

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

## Writing log messages

- Create a module logger with `logger = logging.getLogger(__name__)`.
- Never use `print()` or root module helpers (`logging.info(...)`) for logging.
- Use lazy `%`-formatting (`logger.info("Charged order %s", order.id)`) instead of f-strings.
- Include stable identifiers such as `order_id` or `gateway` in log messages.
- Pass structured fields via `extra={...}` when using a structured formatter.
- Summarize batch outcomes instead of logging every iteration of tight loops.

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

## Exceptions and sensitive data

- Log failures once at the boundary that handles them.
- Use `logger.exception(...)` inside `except` blocks to attach the traceback automatically.
- Let inner layers raise cleanly without logging and re-raising.
- Never log secrets, credentials, or unnecessary personal data.
- Log opaque identifiers (`order_id`, `customer_id`) instead of raw payloads.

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
