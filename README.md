# AI Project Onboarding

[![Release](https://img.shields.io/github/v/release/HimanshuRamavat/ai-project-onboarding)](https://github.com/HimanshuRamavat/ai-project-onboarding/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A **tool-agnostic standard** for helping AI coding assistants reconstruct project context before making changes.

Works with Cursor, Claude Code, Aider, Cline, Roo Code, Gemini CLI, OpenAI Codex, and future agents.

## Demo (60 seconds)

Goal: in a target repo, the agent produces two durable artifacts **before** touching source code:

- `AI_PROJECT_CONTEXT_REPORT.md` (detailed, evidence-cited)
- `AI_PROJECT_MEMORY.md` (compact, durable)

Copy/paste prompt:

1. Copy [PROJECT_ONBOARDING_PROMPT.md](PROJECT_ONBOARDING_PROMPT.md) into your target project root (or paste it into a new AI chat).
2. Tell the agent: “Follow `PROJECT_ONBOARDING_PROMPT.md` for this repo. Write/refresh `AI_PROJECT_CONTEXT_REPORT.md` and `AI_PROJECT_MEMORY.md`. Do not change source code.”
3. Review the artifacts, then instruct the agent to proceed with implementation.

See example outputs:

- [Universal example](examples/universal-example.md)
- [Next.js web example](examples/web-example-nextjs.md)

## Works for Any Stack

This repo is intentionally **stack-agnostic**. The workflow is the same everywhere (discover sources of truth → map architecture → recover history → identify WIP/risks → write memory artifacts). Only the *entrypoints, commands, and key files* vary by ecosystem.

Commonly used with:

- **PHP** (Composer), **TYPO3**, **Laravel**
- **Node.js** (Express), **Next.js**
- **Python** (FastAPI/Django/CLI)
- And any other stack with a filesystem + git history

See the **“Stack Add-ons (Optional)”** section inside [PROJECT_ONBOARDING_PROMPT.md](PROJECT_ONBOARDING_PROMPT.md) for quick stack-specific discovery checklists.

## The Problem

Every new AI session starts cold. Assistants miss architecture decisions, conventions, active work, and risk areas — then propose changes that break things.

## The Solution

This repository provides:

1. **[PROJECT_ONBOARDING_PROMPT.md](PROJECT_ONBOARDING_PROMPT.md)** — A production-ready prompt that guides any AI agent through systematic context recovery
2. **[templates/](templates/)** — Reusable templates for project truth files and AI-generated outputs
3. **[examples/](examples/)** — Sample outputs showing evidence-driven analysis

## Quickstart

### Option A: Copy the prompt into your project

1. Copy [PROJECT_ONBOARDING_PROMPT.md](PROJECT_ONBOARDING_PROMPT.md) into your project root (or paste its contents into a new AI chat).
2. Start a fresh AI session in your project and paste the prompt.
3. Let the agent complete all phases and produce:
   - `AI_PROJECT_CONTEXT_REPORT.md` (detailed, evidence-cited)
   - `AI_PROJECT_MEMORY.md` (compact, durable)
4. Review the outputs, then ask the agent to proceed with implementation.

### Option B: Bootstrap persistent project context

Copy templates into your project and fill them in over time:

```bash
cp templates/CLAUDE.md.template ./CLAUDE.md
cp templates/PROJECT_CONTEXT.md.template ./PROJECT_CONTEXT.md
```

Keep `PROJECT_CONTEXT.md` updated as the human-maintained source of truth. AI agents should read it before making changes.

### Option C: Use as a submodule or reference

Add this repo as a reference in your team docs:

```bash
git submodule add https://github.com/HimanshuRamavat/ai-project-onboarding.git .ai-onboarding
```

Point new team members and AI sessions to `.ai-onboarding/PROJECT_ONBOARDING_PROMPT.md`.

## Repository Structure

```text
ai-project-onboarding/
├── README.md
├── PROJECT_ONBOARDING_PROMPT.md    # Drop-in prompt for any AI agent
├── CONTRIBUTING.md
├── CHANGELOG.md
├── LICENSE
├── templates/
│   ├── CLAUDE.md.template          # Agent operating rules
│   ├── PROJECT_CONTEXT.md.template # Human-maintained project truth
│   ├── AI_PROJECT_CONTEXT_REPORT.md.template
│   └── AI_PROJECT_MEMORY.md.template
└── examples/
    ├── universal-example.md        # Generic project walkthrough
    └── web-example-nextjs.md       # Next.js web app example
```

## Recommended Workflow

```mermaid
flowchart TD
    start[New AI session] --> prompt[Paste PROJECT_ONBOARDING_PROMPT]
    prompt --> phase1[Discover context sources]
    phase1 --> phase2[Map architecture]
    phase2 --> phase3[Recover git history]
    phase3 --> phase4[Find WIP and debt]
    phase4 --> phase5[Infer conventions]
    phase5 --> phase6[Risk analysis]
    phase6 --> report[Write AI_PROJECT_CONTEXT_REPORT.md]
    report --> memory[Write AI_PROJECT_MEMORY.md]
    memory --> gate{User approves?}
    gate -->|Yes| implement[Proceed to implementation]
    gate -->|No| refine[Refine context artifacts]
    refine --> gate
```

## Usage Notes by Tool

| Tool | How to use |
| ---- | ---------- |
| **Cursor** | Paste prompt in Agent/Chat mode; agent can read files and git history |
| **Claude Code** | Paste prompt at session start; reference `CLAUDE.md` if present |
| **Aider** | Add prompt to `.aider.conf.yml` or paste at session start |
| **Cline / Roo Code** | Paste prompt; ensure file read and git access are enabled |
| **Any CLI agent** | Paste prompt; verify the agent can read repo files before proceeding |

## Context Report vs Memory

| Artifact | Purpose | Audience | Length |
| -------- | ------- | -------- | ------ |
| `AI_PROJECT_CONTEXT_REPORT.md` | Detailed analysis with evidence citations | Human review, audits, onboarding | Long |
| `AI_PROJECT_MEMORY.md` | Compact durable context for future sessions | AI agents | Short |

## Examples

- [Universal example](examples/universal-example.md) — Generic small project
- [Next.js web example](examples/web-example-nextjs.md) — Typical React/Next.js conventions and risks

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). We welcome new examples, template improvements, and prompt refinements — as long as they stay tool-agnostic.

## License

[MIT](LICENSE)
