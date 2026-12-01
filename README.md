# AI Project Onboarding

[![Release](https://img.shields.io/github/v/release/himanshuramavat/ai-project-onboarding)](https://github.com/himanshuramavat/ai-project-onboarding/releases)
[![GitHub stars](https://img.shields.io/github/stars/himanshuramavat/ai-project-onboarding)](https://github.com/himanshuramavat/ai-project-onboarding/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/himanshuramavat/ai-project-onboarding)](https://github.com/himanshuramavat/ai-project-onboarding/forks)
[![install.sh downloads](https://img.shields.io/github/downloads/himanshuramavat/ai-project-onboarding/total?label=install.sh%20downloads)](https://github.com/himanshuramavat/ai-project-onboarding/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

[![Usage statistics](docs/stats/usage.svg)](docs/STATISTICS.md)

A **tool-agnostic standard** for helping AI coding assistants reconstruct project context before making changes — and stay aligned during everyday development.

Works with Cursor, Claude Code, Aider, Cline, Roo Code, Gemini CLI, OpenAI Codex, and future agents.

## Demo (~90 seconds)

**First time (onboard once):**

0. Install (one command): `curl -fsSL https://github.com/himanshuramavat/ai-project-onboarding/releases/latest/download/install.sh | bash`
1. Tell the agent: *"Follow `.ai-onboarding/PROJECT_ONBOARDING_PROMPT.md`. Write `AI_PROJECT_CONTEXT_REPORT.md` and `AI_PROJECT_MEMORY.md`. Do not change source code."*
2. Review the artifacts, then approve implementation.

**Every day after that:**

1. Open [DAILY_OPS.md](DAILY_OPS.md) (or `.ai-onboarding/DAILY_OPS.md`) and pick a prompt.
2. **Start work:** paste [prompts/START_TASK.md](prompts/START_TASK.md) (or [FIX_BUG.md](prompts/FIX_BUG.md) for bugs) → review plan → say *"Proceed"*.
3. **Before merge:** paste [prompts/PREPARE_PR.md](prompts/PREPARE_PR.md) → get PR summary and test plan.
4. **End of day:** paste [prompts/CLOSE_SESSION.md](prompts/CLOSE_SESSION.md) → refresh `AI_PROJECT_MEMORY.md`.

Example outputs:

- [Universal example](examples/universal-example.md)
- [Next.js web example](examples/web-example-nextjs.md)
- [TYPO3 example](examples/typo3-example.md)

## Works for Any Stack

This repo is intentionally **stack-agnostic**. The workflow is the same everywhere (discover sources of truth → map architecture → recover history → identify WIP/risks → write memory artifacts). Only the *entrypoints, commands, and key files* vary by ecosystem.

Commonly used with:

- **PHP** (Composer), **TYPO3**, **Laravel**
- **Node.js** (Express), **Next.js**
- **Python** (FastAPI/Django/CLI)
- And any other stack with a filesystem + git history

See the **"Stack Add-ons (Optional)"** section inside [PROJECT_ONBOARDING_PROMPT.md](PROJECT_ONBOARDING_PROMPT.md) for quick stack-specific discovery checklists.

## The Problem

Every new AI session starts cold. Assistants miss architecture decisions, conventions, active work, and risk areas — then propose changes that break things. Even after onboarding, memory goes stale without a daily loop.

## The Solution

This repository provides:

1. **[PROJECT_ONBOARDING_PROMPT.md](PROJECT_ONBOARDING_PROMPT.md)** — Cold-start prompt for systematic context recovery
2. **[DAILY_OPS.md](DAILY_OPS.md)** — Cheatsheet for everyday prompts (start task, fix bug, prepare PR, close session)
3. **[prompts/](prompts/)** — Copy-paste daily workflow prompts
4. **[templates/](templates/)** — Reusable templates for project truth files and AI-generated outputs
5. **[examples/](examples/)** — Sample outputs showing evidence-driven analysis

## Quickstart

### Option A: One command (recommended)

From your project directory:

```bash
curl -fsSL https://github.com/himanshuramavat/ai-project-onboarding/releases/latest/download/install.sh | bash
```

This installs everything into `.ai-onboarding/` (prompts, templates, examples, optional agent skills). **Use this release URL** so installs appear in [repository statistics](docs/STATISTICS.md). A `raw.githubusercontent.com` URL still works but is **not** counted as a release download.

To install specific AI agent skills (e.g. for Claude Code or Cursor), use the `--agent` flag:

```bash
curl -fsSL https://github.com/himanshuramavat/ai-project-onboarding/releases/latest/download/install.sh | bash -s -- --agent both
```

Other variants:

```bash
# Install into a specific project
curl -fsSL https://github.com/himanshuramavat/ai-project-onboarding/releases/latest/download/install.sh | bash -s -- --target /path/to/my-app

# Install directly into project root (no subfolder)
curl -fsSL https://github.com/himanshuramavat/ai-project-onboarding/releases/latest/download/install.sh | bash -s -- --root

# From a local clone of this repo
./install.sh --target /path/to/my-app
```

Then onboard once and use [DAILY_OPS.md](DAILY_OPS.md) for daily work.

### Option B: Onboard once, then use Daily Ops (manual copy)

1. Copy [PROJECT_ONBOARDING_PROMPT.md](PROJECT_ONBOARDING_PROMPT.md) into your project root (or paste into a new AI chat).
2. Run onboarding → get `AI_PROJECT_CONTEXT_REPORT.md` and `AI_PROJECT_MEMORY.md`.
3. For daily work, open [DAILY_OPS.md](DAILY_OPS.md) and paste the matching prompt.

### Option C: Bootstrap persistent project context

Copy templates into your project and fill them in over time:

```bash
cp templates/CLAUDE.md.template ./CLAUDE.md
cp templates/PROJECT_CONTEXT.md.template ./PROJECT_CONTEXT.md
```

Keep `PROJECT_CONTEXT.md` updated as the human-maintained source of truth. AI agents should read it before making changes.

### Option D: Use as a submodule or reference

Add this repo as a reference in your team docs:

```bash
git submodule add https://github.com/himanshuramavat/ai-project-onboarding.git .ai-onboarding
```

Point new team members and AI sessions to `.ai-onboarding/DAILY_OPS.md`.

## Repository Structure

```text
ai-project-onboarding/
├── README.md
├── install.sh                      # One-command installer
├── PROJECT_ONBOARDING_PROMPT.md    # Cold-start onboarding prompt
├── DAILY_OPS.md                    # Daily cheatsheet: which prompt when
├── CONTRIBUTING.md
├── CHANGELOG.md
├── LICENSE
├── prompts/
│   ├── START_TASK.md               # Scope and plan before coding
│   ├── FIX_BUG.md                  # Reproduce, root cause, fix plan
│   ├── PREPARE_PR.md               # PR summary and test plan
│   └── CLOSE_SESSION.md            # Refresh memory at session end
├── templates/
│   ├── CLAUDE.md.template          # Agent operating rules
│   ├── PROJECT_CONTEXT.md.template # Human-maintained project truth
│   ├── AI_PROJECT_CONTEXT_REPORT.md.template
│   ├── AI_PROJECT_MEMORY.md.template
│   ├── TASK_BRIEF.md.template
│   └── SESSION_NOTES.md.template
└── examples/
    ├── universal-example.md        # Generic project walkthrough
    ├── web-example-nextjs.md       # Next.js web app example
    └── typo3-example.md            # TYPO3 Composer + DDEV example
```

## Recommended Workflow

```mermaid
flowchart TD
    onboard[Onboard once] --> memory[AI_PROJECT_MEMORY.md exists]
    memory --> pick[Open DAILY_OPS.md]
    pick --> start[START_TASK or FIX_BUG]
    start --> gate{User approves?}
    gate -->|Yes| implement[Implement]
    gate -->|No| refine[Refine task brief]
    refine --> gate
    implement --> pr[PREPARE_PR]
    pr --> close[CLOSE_SESSION]
    close --> pick
```

## Usage Notes by Tool

| Tool | How to use |
| ---- | ---------- |
| **Cursor** | Paste prompts in Agent/Chat mode; agent can read files and git history |
| **Claude Code** | Paste at session start; reference `CLAUDE.md` if present |
| **Aider** | Paste at session start or add key prompts to project docs |
| **Cline / Roo Code** | Paste prompt; ensure file read and git access are enabled |
| **Any CLI agent** | Paste prompt; verify the agent can read repo files before proceeding |

## Context Report vs Memory

| Artifact | Purpose | Audience | Length |
| -------- | ------- | -------- | ------ |
| `AI_PROJECT_CONTEXT_REPORT.md` | Detailed analysis with evidence citations | Human review, audits, onboarding | Long |
| `AI_PROJECT_MEMORY.md` | Compact durable context for future sessions | AI agents | Short |
| `TASK_BRIEF.md` | Scoped plan for one task | Human + AI during work | Medium |
| `SESSION_NOTES.md` | Handoff notes at session end | Human + next session | Short |

## Examples

- [Universal example](examples/universal-example.md) — Generic small project
- [Next.js web example](examples/web-example-nextjs.md) — Typical React/Next.js conventions and risks
- [TYPO3 example](examples/typo3-example.md) — Daily Ops on a Composer + DDEV TYPO3 site

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). We welcome new examples, template improvements, and prompt refinements — as long as they stay tool-agnostic.

## License

[MIT](LICENSE)
