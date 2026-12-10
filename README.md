# agent-toolkit

A collection of reusable AI agent rules and skills for coding, documentation, and software development workflows.

## Structure

```text
agent-toolkit/
├── rules/
│   ├── conventional-commits.md
│   └── python-docstrings.md
└── install.sh
```

## Usage

Run the interactive installer inside your target project directory, specifying `--agent` (`antigravity` or `copilot`). No extra dependencies are required.

```bash
# Antigravity
curl -fsSL https://raw.githubusercontent.com/LucasKiraly/agent-toolkit/main/install.sh | bash -s -- --agent antigravity

# GitHub Copilot
curl -fsSL https://raw.githubusercontent.com/LucasKiraly/agent-toolkit/main/install.sh | bash -s -- --agent copilot
```

Or from a local clone:

```bash
/path/to/agent-toolkit/install.sh --agent <antigravity|copilot>
```

The installer always opens an interactive selector so you can choose which rules and skills to install, and formats them for the target agent:

| Agent | Rules | Skills |
| :--- | :--- | :--- |
| `antigravity` | `.agents/rules/<name>.md` | `.agents/skills/<name>/` |
| `copilot` | `.github/instructions/<name>.instructions.md` | `.github/skills/<name>/` |
