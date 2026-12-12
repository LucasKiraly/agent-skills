# Docstrings

Follow Google docstring style. Document what callers need to use the code without reading the implementation. Keep implementation details in code comments.

Add or update a docstring only when it is missing, incomplete, or out of sync with the code. Leave other docstrings untouched.

## Style

- Start with a single-line summary ending with a period.
- Add a body paragraph after a blank line only when extra context or restrictions are needed.
- Use descriptive mood for functions and methods (`Fetches rows.`, not `Fetch rows.`).
- Use noun phrases for modules, classes, properties, and attributes (`The request timeout, in seconds.`).
- Write `Args:`, `Returns:`, `Yields:`, and `Attributes:` entries as full phrases with articles (`The page number to retrieve.`).
- Put code references, parameters, and literals in backticks.
- Never repeat type annotations in descriptions.
- Include an `Example:` block only when usage is not obvious from the summary and signature.

## Modules

Place module docstrings after any copyright header and before imports.

```python
"""Order checkout and shipping.

Charging an order requires network access to the payment gateway.
"""
```

## Classes, data models, and enums

- Describe what the class represents or does, listing public attributes under `Attributes:`.
- For dataclasses, Pydantic models, and enums, document fields or public members under `Attributes:`.
- Omit docstrings for generated constructors on dataclasses and Pydantic models.
- For classes exposing event handlers, list handler names in backticks with an `Example:` showing registration.

```python
class ShippingOptions(BaseModel):
    """Shipping preferences for an order.

    Attributes:
        carrier: The name of the shipping carrier.
        express: Whether the order is delivered by express shipping.
        max_days: The maximum number of delivery days. Must be positive.
    """

    carrier: str
    express: bool = False
    max_days: int = Field(gt=0)


class OrderStatus(Enum):
    """Lifecycle state of an order.

    Attributes:
        PENDING: An order awaiting payment.
        PAID: An order paid and awaiting shipment.
        SHIPPED: An order handed to the carrier.
    """

    PENDING = 1
    PAID = 2
    SHIPPED = 3


class Checkout:
    """Checkout flow that charges an order and emits lifecycle events.

    Event handlers available:

    - `on_before_charge`: Called before the payment is charged.
    - `on_after_charge`: Called after the payment is charged.

    Example:

        @checkout.event_handler("on_after_charge")
        async def on_after_charge(checkout: Checkout, order: Order) -> None:
            logger.info("Charged order %s", order.id)
    """
```

## Functions and methods

Include only the sections that apply:

- **`Args:`**: List each parameter by exact signature name, keeping `*args` and `**kwargs`.
- **`Returns:`**: Describe the returned value, including a possible `None`.
- **`Yields:`**: Use `Yields:` instead of `Returns:` for generators, describing each yielded object.
- **`Raises:`**: List only exceptions callers can reasonably expect to handle, omitting misuse errors such as invalid argument types.
- Omit docstrings on trivial private helpers.
- Omit docstrings on test modules and functions when the name already states what they test.

```python
def search_products(
    query: str,
    *categories: str,
    **filters: object,
) -> list[Product]:
    """Searches the catalog for products matching a query.

    Results are ordered by relevance and limited to 100 products.

    Args:
        query: The text to search for.
        *categories: The categories to restrict the search to.
        **filters: The additional filters to apply, such as `max_price` or `in_stock`.

    Returns:
        The matching products, or an empty list if there are none.

    Raises:
        CatalogUnavailableError: If the catalog backend does not respond.
    """


def read_orders(path: Path) -> Iterator[Order]:
    """Reads orders from a CSV file lazily.

    Args:
        path: The path of the CSV file.

    Yields:
        An order for each valid row. Rows with missing fields are skipped.
    """
```

## Constructors, overrides, and properties

- Always document explicit `__init__` methods with `Args:`.
- Omit docstrings on simple dunder methods (`__str__`, `__repr__`, `__post_init__`).
- Omit docstrings on `@override` methods that preserve the inherited contract.
- Document only what differs from the base when an `@override` refines behavior or adds side effects.
- Use a noun phrase describing the value for property docstrings.
- Omit docstrings on pass-through properties that only expose a private attribute.

```python
class SmsNotifier(Notifier):
    def __init__(self, *, token: str, timeout: float = 10.0) -> None:
        """Initializes the SMS notifier client.

        Args:
            token: The token used to authenticate with the provider.
            timeout: The maximum time to wait for a response, in seconds.
        """
        self._token = token
        self._timeout = timeout

    @property
    def timeout(self) -> float:
        """The maximum wait time for provider requests, in seconds."""
        return self._timeout

    @override
    def send(self, message: str) -> None:
        """Sends a message by SMS.

        Messages longer than 160 characters are truncated.
        """
        self._client.deliver(message[:160])


class EmailNotifier(Notifier):
    @override
    def send(self, message: str) -> None:
        self._client.deliver(message)
```
