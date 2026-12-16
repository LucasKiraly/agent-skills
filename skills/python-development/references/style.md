# Code Style

## Naming

- Start functions and methods with a clear verb (`charge_order`, `find_order`).
- Name booleans as predicates (`is_paid`, `has_discount`, `can_ship`, `should_retry`).
- Use full words instead of cryptic abbreviations (`customer`, not `cust`).

## Functions and control flow

- Keep each function focused on a single responsibility.
- Prefer plain functions over stateless or single-method classes.
- Use guard clauses and early returns to keep nesting shallow.
- Replace boolean flag parameters that switch unrelated behaviors with separate functions or an `Enum`.
- Use keyword-only parameters (`*`) for optional settings and multiple arguments of the same type.
- Return new collections instead of mutating caller-owned inputs.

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

- Use `X | None` for unions and PEP 695 syntax for generics and aliases (`def first[T](...)`, `type OrderId = str`).
- Accept abstract collection types in parameters (`Sequence`, `Mapping`, `Iterable`).
- Return concrete collection types (`list`, `dict`, `tuple`).
- Model structured data with dataclasses, `TypedDict`, or Pydantic models instead of untyped dicts.
- Define dependency boundaries with `Protocol` only when multiple implementations or an external boundary justify indirection.
- Mark overridden methods with `@override`.
- Avoid `Any` in favor of `object`, generics, or a `Protocol`.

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

- Raise domain exceptions for business rule failures and built-in exceptions for invalid inputs.
- Preserve context when translating exceptions with `raise ... from err`.
- Wrap only the operation that can raise in a `try` block.
- Never swallow exceptions silently.

```python
def charge_order(order: Order, gateway: PaymentGateway) -> None:
    payload = build_payload(order)
    try:
        response = gateway.charge(payload)
    except TimeoutError as err:
        raise PaymentGatewayError(f"Timed out charging order {order.id}.") from err

    order.mark_paid(response.transaction_id)
```

## Module organization and state

- Keep each module focused on a single responsibility.
- Add abstractions, wrappers, or helpers only when current code needs them, not for hypothetical future use.
- Separate pure domain logic from I/O (functional core, imperative shell).
- Define `__all__` in packages and modules with internal helpers to make the public surface explicit.
- Parse and validate configuration once at startup into an immutable typed object.
- Pass clients and settings via explicit dependency injection instead of mutable module-level globals.

```python
@dataclass(frozen=True, slots=True)
class GatewaySettings:
    token: str
    timeout_seconds: float = 10.0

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
