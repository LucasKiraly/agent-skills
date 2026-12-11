---
name: task-refinement
description: Task refinement guidelines when clarifying requirements, drafting issue cards, or writing implementation plans.
---

# Task Refinement

Vague requests are turned into clear issue cards and atomic implementation plans before coding begins.

Codebase reality is inspected before asking questions.

Issue cards default to Brazilian Portuguese (`pt-BR`) unless the tracker or catalog uses another language.

Existing repository and tracker conventions take precedence over the defaults in this skill.

## Workflow

1. **Understand the request and inspect context**

   Read the incoming request and any linked context.

   In existing repositories, inspect the codebase first so questions cover only decisions the repository cannot answer.

   In greenfield projects, define stack and project structure during the design interview, following installed stack skills when available.

2. **Consult references as needed**

   - [Design interview](references/interview.md): Clarifying requirements and resolving open design decisions.
   - [Task breakdown](references/task-breakdown.md): Drafting issue cards and matching against an optional local catalog.
   - [Technical plan](references/technical-plan.md): Writing an atomic implementation plan for a smaller execution agent.

3. **Run the design interview**

   Walk through each unresolved branch of the design with focused questions, offering a concrete recommendation for each decision.

   Continue until scope, structure, edge cases, interfaces, and failure behavior are clear.

4. **Draft issue cards**

   If a local catalog exists in the skill's resources directory, read it with [scripts/read_catalog.py](scripts/read_catalog.py).

   Write the drafted cards to a Markdown file and present them for user confirmation.

   When a tracker integration is available and the user approves, create the issues in the tracker. Otherwise, keep the Markdown file as the local reference.

5. **Write and validate the implementation plan**

   Using the confirmed cards as reference, write a self-contained implementation plan with a TODO checklist and one function or responsibility per task.

   Present the plan for user validation.

   Never start code implementation without explicit user confirmation.
