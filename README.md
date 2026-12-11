# agent-skills

A collection of reusable AI agent skills for coding, documentation, and software development workflows.

## Skills

| Skill | Description |
| :--- | :--- |
| [git-workflow](skills/git-workflow/SKILL.md) | Git workflow guidelines when managing branches, creating commits, or pushing changes. |
| [python-development](skills/python-development/SKILL.md) | Python development guidelines when writing, updating, or reviewing Python code. |
| [task-refinement](skills/task-refinement/SKILL.md) | Task refinement guidelines when clarifying requirements, drafting issue cards, or writing implementation plans. |

## Structure

```text
agent-skills/
└── skills/
    ├── git-workflow/
    │   ├── SKILL.md
    │   └── references/
    │       ├── branching.md
    │       └── conventional-commits.md
    ├── python-development/
    │   ├── SKILL.md
    │   ├── references/
    │   │   ├── docstrings.md
    │   │   ├── logging.md
    │   │   ├── project-structure.md
    │   │   ├── style.md
    │   │   └── testing.md
    │   └── scripts/
    │       └── verify.sh
    └── task-refinement/
        ├── SKILL.md
        ├── references/
        │   ├── interview.md
        │   ├── task-breakdown.md
        │   └── technical-plan.md
        └── scripts/
            └── read_catalog.py
```

## Usage

Install the skills using the [Skills CLI](https://github.com/vercel-labs/skills):

```bash
npx skills add LucasKiraly/agent-skills
```
