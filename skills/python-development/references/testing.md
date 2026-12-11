# Testing

Unit tests use `pytest` and stay concise, deterministic, and easy to read.

Tests cover only meaningful behavior owned by the codebase.

## What to test

- Tests focus on business rules, branching logic, transformations, edge cases, and error paths.
- Third-party packages, frameworks, and standard library behavior are not tested.
- Trivial pass-through functions, simple getters, and generated constructors without custom logic need no tests.

```python
def test_calculate_total_applies_bulk_discount_at_threshold() -> None:
    assert calculate_total(10_000) == 9_000
```

## Structure and naming

- Tests are plain functions rather than `Test*` classes unless grouping shared setup.
- Names follow `test_<behavior>_<scenario>` so failures explain what broke.
- Each test separates arrange, act, and assert clearly and verifies one behavior.

```python
def test_apply_discount_reduces_pending_order_total() -> None:
    order = Order(id="ord-1", status=OrderStatus.PENDING, total=100.0)

    updated = apply_discount(order, percent=15)

    assert updated.total == 85.0
```

## Parametrization

Input variations and boundary values use `@pytest.mark.parametrize` instead of duplicated test functions.

```python
@pytest.mark.parametrize(
    ("subtotal_cents", "expected_cents"),
    [
        (0, 0),
        (9_999, 9_999),
        (10_000, 9_000),
        (25_000, 22_500),
    ],
)
def test_calculate_total_boundary_values(subtotal_cents: int, expected_cents: int) -> None:
    assert calculate_total(subtotal_cents) == expected_cents
```

## Fixtures

Fixtures stay small, local, and explicit.

- Direct construction or simple factory helpers are preferred over deep `conftest.py` chains.
- Fixtures are reserved for genuine setup and teardown resources, with the narrowest possible scope.

## Fakes over mocks

Tests verify observable outcomes through public contracts rather than patching internals.

- Lightweight in-memory fakes implementing a `Protocol` are preferred over `unittest.mock.patch`.
- Mocks are reserved for external boundaries where a fake is impractical.
- Assertions check outcomes rather than internal call sequences.

```python
class FakePaymentGateway:
    def __init__(self, *, should_decline: bool = False) -> None:
        self.should_decline = should_decline
        self.charged_order_ids: list[str] = []

    def charge(self, order: Order) -> None:
        if self.should_decline:
            raise PaymentDeclinedError("Insufficient funds.")
        self.charged_order_ids.append(order.id)


def test_charge_order_marks_order_paid() -> None:
    order = Order(id="ord-1", status=OrderStatus.PENDING, total=50.0)
    gateway = FakePaymentGateway()

    charge_order(order, gateway)

    assert order.status is OrderStatus.PAID
    assert gateway.charged_order_ids == ["ord-1"]
```

## Testing errors

Error tests verify both the exception type and a meaningful part of the message with `pytest.raises(..., match=...)`.

```python
def test_apply_discount_rejects_paid_order() -> None:
    order = Order(id="ord-1", status=OrderStatus.PAID, total=100.0)

    with pytest.raises(InvalidOrderStateError, match="pending"):
        apply_discount(order, percent=10)
```
