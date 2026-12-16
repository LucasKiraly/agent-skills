# Design Interview

Build a shared understanding of what needs to be built while surfacing open decisions, hidden assumptions, and blind spots.

## Questioning style

- Resolve foundational decisions before implementation details, walking down each branch of the design tree as answers open new dependencies.
- Ask one decision (or a small cluster of closely related ones) per turn.
- Present concrete options with brief trade-offs and a clear recommendation, avoiding speculative abstractions.
- Challenge silent assumptions and surface unmentioned constraints instead of guessing.
- Keep interviewing across turns until all open decisions are resolved, rather than jumping to the plan after one round.

## Areas to explore

- **Scope**: What is included now, what is explicitly deferred, and what adjacent needs might matter.
- **Approach**: Competing technical or modeling strategies, affected modules, and their trade-offs.
- **Inputs and outputs**: Data shapes, interfaces, and compatibility with existing code or data.
- **Edge cases and failures**: Invalid inputs, missing data, partial failures, and recovery behavior.
