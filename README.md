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

Run the interactive installer inside your target project directory:

```bash
curl -fsSL https://raw.githubusercontent.com/LucasKiraly/agent-toolkit/main/install.sh | bash
```

The installer prompts you to pick the target agent and choose which rules and skills to install, formatting them for the selected agent.

## Supported Agents

| Agent | Rules | Skills |
| :--- | :--- | :--- |
| Antigravity | `.agents/rules/<name>.md` | `.agents/skills/<name>/` |
| GitHub Copilot | `.github/instructions/<name>.instructions.md` | `.github/skills/<name>/` |
