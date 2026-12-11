# Design Interview

A design interview aligns on what needs to be built and how to build it before writing an implementation plan.

Every open decision is surfaced explicitly so assumptions never hide inside the code.

## Preparation

- Codebase exploration comes before the first question in existing projects.
- Questions skip facts that can be verified directly from code, schemas, tests, or configuration.
- Greenfield projects settle the stack early, leaving language conventions to installed stack skills.
- Foundational decisions come before implementation details.

## Questioning style

- Each turn covers one decision or a small set of closely related ones.
- Every question offers a concrete recommendation and a brief trade-off when a clear default exists.
- Concrete options and observable consequences replace vague, open-ended prompts.
- Follow-up questions resolve any new branches opened by an answer.

## Areas to verify

- **Scope**: What is included now and what is explicitly deferred.
- **Approach**: Which technical or modeling strategy fits best when multiple paths exist.
- **Inputs and outputs**: Data shapes, interfaces, and compatibility with existing code or data.
- **Edge cases and failures**: How invalid inputs, missing data, or external failures should behave.
