# Code Style

Code is clear, concise, and easy to follow.

Idioms target Python 3.15 unless `pyproject.toml` declares an older version.

Mechanical rules enforced by linters and type checkers are omitted here.

## Naming

Names express intent directly without requiring the reader to inspect the implementation.

- Functions and methods start with a clear verb (`charge_order`, `find_order`).
- Booleans read as predicates (`is_paid`, `has_discount`, `can_ship`, `should_retry`).
- Module-level constants use `UPPER_SNAKE_CASE`.
- Internal helpers and private attributes use a single leading underscore (`_build_payload`, `_client`).
- Names use full words instead of cryptic abbreviations (`customer`, not `cust`).

```python
DEFAULT_TIMEOUT_SECONDS = 30

def can_ship(order: Order, *, is_on_hold: bool) -> bool:
    return order.status is OrderStatus.PAID and not is_on_hold
```

## Functions and control flow

Functions do one clear job and keep the main execution path flat.

- Guard clauses and early returns keep nesting shallow.
- Boolean flag parameters that switch between unrelated behaviors are avoided in favor of separate functions or an `Enum`.
- Keyword-only parameters (`*`) separate optional settings and multiple arguments of the same type.
- Functions return new collections instead of mutating caller-owned inputs.

```python
def apply_discount(order: Order, *, percent: float) -> Order:
    if order.status is not OrderStatus.PENDING:
        raise InvalidOrderStateError("Only pending orders can receive a discount.")
    if not 0 < percent <= 100:
        raise ValueError("Discount percent must be between 0 and 100.")

    discounted_total = order.total * (1 - percent / 100)
    return replace(order, total=discounted_total)
```

## Typing

Type annotations document contracts and catch mismatches before runtime.

- Unions use `X | None` and generics use PEP 695 syntax (`def first[T](...)`, `type OrderId = str`).
- Parameters accept abstract collection types (`Sequence`, `Mapping`, `Iterable`).
- Return values use concrete types (`list`, `dict`, `tuple`).
- Structured data uses dataclasses, `TypedDict`, or Pydantic models instead of untyped dicts.
- Dependency boundaries are defined with `Protocol` so implementations stay decoupled.
- Overridden methods are marked with `@override`.
- `Any` is avoided in favor of `object`, generics, or a `Protocol`.

```python
from collections.abc import Sequence
from dataclasses import dataclass

type OrderId = str

@dataclass(frozen=True, slots=True)
class OrderSummary:
    count: int
    total_cents: int

def summarize_orders(orders: Sequence[Order]) -> OrderSummary | None:
    if not orders:
        return None
    return OrderSummary(
        count=len(orders),
        total_cents=sum(order.total_cents for order in orders),
    )
```

## Error handling

Errors fail early with specific types and preserve the original cause.

- Domain exceptions signal business rule failures, and built-in exceptions signal invalid inputs.
- Translated exceptions preserve context with `raise ... from err`.
- `try` blocks wrap only the operation that can raise.
- Exceptions are never silently swallowed.

```python
def charge_order(order: Order, gateway: PaymentGateway) -> None:
    payload = build_payload(order)
    try:
        response = gateway.charge(payload)
    except TimeoutError as err:
        raise PaymentGatewayError(f"Timed out charging order {order.id}.") from err

    order.mark_paid(response.transaction_id)
```

## Module organization

Modules stay focused and separate pure domain logic from I/O.

- Each module centers on a single responsibility.
- Pure calculations and validations are kept separate from I/O so core logic stays easy to read and test.
- Packages and modules with internal helpers define `__all__` to make their public surface explicit.

```python
def calculate_total(subtotal_cents: int) -> int:
    if subtotal_cents >= 10_000:
        return int(subtotal_cents * 0.9)
    return subtotal_cents

def checkout_order(
    order_id: OrderId,
    *,
    repository: OrderRepository,
    gateway: PaymentGateway,
) -> None:
    order = repository.get(order_id)
    total_cents = calculate_total(order.subtotal_cents)
    gateway.charge(order_id=order.id, amount_cents=total_cents)
    repository.mark_paid(order.id)
```

## Configuration and state

Dependencies and settings flow explicitly rather than through mutable global state.

- Configuration is parsed and validated once at startup into an immutable typed object.
- Clients and settings are passed explicitly instead of stored in mutable module-level globals.

```python
@dataclass(frozen=True, slots=True)
class GatewaySettings:
    token: str
    timeout_seconds: float = 10.0

class HttpPaymentGateway:
    def __init__(self, settings: GatewaySettings) -> None:
        self._settings = settings
```
