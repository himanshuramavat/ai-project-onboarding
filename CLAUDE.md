# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repository Is

`ai-project-onboarding` is a **content-only distribution** — markdown prompts, templates, and examples that get installed into *other* people's projects via `install.sh` to help AI coding assistants recover project context. There is no application code, no build step, no tests, and no linter. Treating it like a typical software project (adding build scripts, unit tests, etc.) would be wrong.

The product is the markdown itself; the shell script is the only executable surface.

## Common Commands

There is no `package.json`, `composer.json`, `Makefile`, or CI workflow. The only executable is `install.sh`.

```bash
# Lint/check install.sh (bash is the only language with real syntax)
bash -n install.sh

# Run the installer into a scratch project to smoke-test (Claude + Cursor)
mkdir /tmp/onb-test && ./install.sh --target /tmp/onb-test --agent both --no-examples
ls -R /tmp/onb-test/.ai-onboarding/

# Inspect what the installer would copy without running it
grep -nE '^[A-Z_]+FILES=\(' install.sh
```

For markdown content, there are no automated checks. Manual review only — see "Validation" below.

## Repository Architecture

The repo is organised around one workflow: **onboard once → daily ops forever**. Everything else is decoration.

```
install.sh                          # The only executable; copies files and generates tool-specific skills
PROJECT_ONBOARDING_PROMPT.md        # Cold-start prompt (8 phases, produces context report + memory)
DAILY_OPS.md                        # Cheatsheet that maps intent → prompt

prompts/                            # Daily workflow prompts (fallback/manual-paste)
  START_TASK.md                     # Scope + plan → TASK_BRIEF.md + approval gate
  FIX_BUG.md                        # Reproduce + root cause + fix plan
  PREPARE_PR.md                     # PR title/summary/test plan
  CLOSE_SESSION.md                  # Refresh AGENTS.md + staleness check

.claude/skills/                      # Source for auto-activating Agent Skills
  start-task/SKILL.md
  fix-bug/SKILL.md
  prepare-pr/SKILL.md
  close-session/SKILL.md

templates/                          # Reusable scaffolds (output targets, not inputs)
  AI_PROJECT_CONTEXT_REPORT.md.template   # Long, evidence-cited onboarding output
  AI_PROJECT_MEMORY.md.template           # Compact, durable agent memory
  CLAUDE.md.template                       # Per-project agent rules
  PROJECT_CONTEXT.md.template              # Human-maintained truth
  TASK_BRIEF.md.template                   # One-task scoped plan
  SESSION_NOTES.md.template                # End-of-session handoff

examples/                           # Reference outputs (NOT executed, only read for tone)
  universal-example.md
  web-example-nextjs.md
  typo3-example.md

.github/                            # Issue + PR templates (enforce contribution standards)
```

### Key relationships

- **`install.sh` is the source of truth for what ships.** The `FILES`, `PROMPT_FILES`, `TEMPLATE_FILES`, and `EXAMPLE_FILES` arrays enumerate the distribution. Any new file intended for end users must be added to these arrays. It also generates tool-specific pointers and `.cursor/rules/*.mdc` from the skill source.
- **`AGENTS.md` is the canonical context file.** All tool-specific config files (`CLAUDE.md`, `.cursorrules`, etc.) are thin pointers to this file to prevent configuration drift.
- **`PROJECT_ONBOARDING_PROMPT.md` ends with a pointer to `DAILY_OPS.md`** (Phase 8). Don't break that handoff — it's the bridge from one-time onboarding to daily use.
- **Templates vs. examples:** templates are scaffolds (with `{{PLACEHOLDER}}` fields and "How to fill this" guidance), examples are filled-in demonstrations of the templates in use. Keep them distinct.

## Content Standards (from CONTRIBUTING.md + PR template)

These are enforced via PR review, not automation:

- **Tool-agnostic language.** No Cursor-only or Claude-only instructions in `PROJECT_ONBOARDING_PROMPT.md`, `DAILY_OPS.md`, or `prompts/`. Tool-specific notes belong only in the README's "Usage Notes" table.
- **Evidence + assumption labelling.** Every prompt must require evidence citations for important claims and force explicit **Fact** vs **Assumption** labelling. The citation format is defined in `PROJECT_ONBOARDING_PROMPT.md` and re-stated in each daily prompt.
- **Completion gates.** Each prompt ends with an explicit gate ("ask the user: Proceed?") and must not write application code before approval. Preserve this in any prompt edits.
- **No secrets in examples.** Use fictional project names.
- **Examples ≤ ~300 lines** unless complexity demands more.
- **Naming:** templates use `*.template`; examples use kebab-case.

## Validation

Before considering a change done:

1. `bash -n install.sh` — syntax check the installer.
2. Run `./install.sh --target /tmp/scratch --no-examples` against a scratch directory and verify every file in the `*_FILES` arrays lands at the expected relative path.
3. Spot-check that any prompt reference in one file still resolves in another (e.g., `DAILY_OPS.md` links to `prompts/START_TASK.md`, `PROJECT_ONBOARDING_PROMPT.md` links to `templates/AI_PROJECT_MEMORY.md.template`).
4. If user-facing: add an `[Unreleased]` entry under `CHANGELOG.md` (Keep a Changelog format, SemVer).

## Editing Conventions

- Markdown per `.editorconfig`: LF line endings, 2-space indent, UTF-8, final newline. `trim_trailing_whitespace` is **off** for `*.md` (two-trailing-spaces is a legal markdown line break).
- Use relative links between repo files (e.g., `[DAILY_OPS.md](DAILY_OPS.md)`), not absolute GitHub URLs — the installer copies these files into other repos where absolute URLs would be wrong.
- When adding a new prompt or template, update **both** `install.sh` (file array) **and** the `README.md` "Repository Structure" tree, and add a CHANGELOG entry.

## What This Repo Is Not

- Not a framework. Don't add runtime dependencies or a build pipeline.
- Not a library. Files are consumed as markdown text by other AI agents, not imported programmatically.
- Not an application. There is nothing to `npm start` or `docker compose up`.
