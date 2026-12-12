# agent-skills

A collection of reusable AI agent skills for coding, documentation, and software development workflows.

## Skills

| Skill | Description |
| :--- | :--- |
| [git-workflow](skills/git-workflow/SKILL.md) | Manages Git branches, atomic commits, and remote pushes with explicit confirmation gates. |
| [python-development](skills/python-development/SKILL.md) | Python development guidelines when writing, updating, or reviewing Python code. |
| [task-planning](skills/task-planning/SKILL.md) | Planning guidelines when scoping work, aligning on an approach, or writing implementation plans before coding. |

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
    └── task-planning/
        ├── SKILL.md
        └── references/
            ├── interview.md
            └── technical-plan.md
```

## Usage

Install the skills using the [Skills CLI](https://github.com/vercel-labs/skills):

```bash
npx skills add LucasKiraly/agent-skills
```
