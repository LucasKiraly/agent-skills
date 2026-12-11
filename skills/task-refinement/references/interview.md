# Design Interview

The design interview resolves ambiguity systematically before creating tracker issues or writing an implementation plan.

Each unresolved decision is surfaced explicitly so assumptions are never hidden inside tickets or code.

## Preparation

- Codebase exploration happens before the first question in existing projects.
- Facts that can be verified by reading code, schemas, tests, or configuration are not asked.
- In greenfield projects, stack and directory layout are aligned early using installed stack skills when available.
- Open questions are grouped by dependency so foundational decisions come before details.

## Questioning style

- Questions cover one decision or a small tightly related set of decisions per turn.
- Each question includes a concrete recommendation and brief trade-off when a clear default exists.
- Vague or open-ended prompts are replaced with specific options and observable consequences.
- Answers that introduce new branches are followed up until every branch reaches a clear resolution.

## Areas to verify

- **Scope boundaries**: What is included now and what is explicitly deferred.
- **Architecture and layout**: Target modules, domains, and folder structure for new projects or features.
- **Behavior and edge cases**: Empty states, duplicates, retries, permissions, and invalid inputs.
- **Contracts and compatibility**: API shapes, schema changes, migrations, and backward compatibility.
- **Operational impact**: Error handling, logging, observability, and rollout constraints.
