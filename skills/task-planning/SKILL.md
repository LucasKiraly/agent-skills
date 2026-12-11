---
name: task-planning
description: Planning guidelines when scoping work, aligning on an approach, or writing implementation plans before coding.
---

# Task Planning

Implementation plans are clear, atomic, and written in English before coding begins.

Each plan is grounded in the existing codebase and shaped through a short design interview, focusing only on decisions the repository cannot answer.

## Workflow

1. **Understand the request and inspect context**

   Read the incoming request and any linked context. Inspect the codebase first in existing repositories, or define stack and project structure during the design interview for greenfield projects, following installed stack skills when available.

2. **Consult references as needed**

   - [Design interview](references/interview.md): Clarifying requirements and resolving open design decisions.
   - [Technical plan](references/technical-plan.md): Structuring the implementation plan.

3. **Run the design interview**

   Ask focused questions to settle each open decision, offering a concrete recommendation whenever a clear default exists. Keep going until scope, approach, inputs and outputs, and edge cases are clear.

4. **Write and validate the implementation plan**

   Save a single self-contained plan with clear steps and expected behaviors to a Markdown file in the workspace, then present it for user validation. Never start code implementation without explicit user confirmation.
