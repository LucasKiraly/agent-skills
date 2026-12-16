# Testing

Write concise, deterministic unit tests with `pytest` focused on observable behavior owned by the codebase.

## Scope

- Test reusable production logic: business rules, branching, data transformations, leakage prevention, edge cases, and error paths.
- Start bug fixes with a test that reproduces the failure.
- Write tests from expected behavior rather than mirroring existing implementation.
- Test public interfaces rather than private helpers.
- Skip unit tests for exploratory work, notebooks, plots, one-off scripts, statistical model metrics, third-party or standard library behavior, and trivial pass-through code.

## Structure and naming

- Write plain test functions rather than `Test*` classes unless grouping shared setup.
- Name tests `test_<behavior>_<scenario>` so failures explain what broke.
- Organize each test with Arrange-Act-Assert around one behavior.

```python
def test_apply_discount_reduces_pending_order_total() -> None:
    order = Order(id="ord-1", status=OrderStatus.PENDING, total=100.0)

    updated = apply_discount(order, percent=15)

    assert updated.total == 85.0
```

## Parametrization and fixtures

- Use `@pytest.mark.parametrize` for input variations and boundary values instead of duplicating test functions.
- Prefer direct construction or simple factory helpers over deep `conftest.py` chains.
- Reserve fixtures for genuine setup and teardown resources with the narrowest possible scope.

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

## Fakes over mocks

- Prefer lightweight in-memory fakes implementing a `Protocol` over `unittest.mock.patch`.
- Reserve mocks for external boundaries where a fake is impractical.
- Assert observable outcomes through public contracts rather than internal call sequences.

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

Verify both the exception type and a meaningful part of the message with `pytest.raises(..., match=...)`.

```python
def test_apply_discount_rejects_paid_order() -> None:
    order = Order(id="ord-1", status=OrderStatus.PAID, total=100.0)

    with pytest.raises(InvalidOrderStateError, match="pending"):
        apply_discount(order, percent=10)
```
