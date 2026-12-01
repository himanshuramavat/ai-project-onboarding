# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- **Usage chart** — weekly workflow appends a dated row to [docs/stats/history.csv](docs/stats/history.csv) and renders a theme-aware [docs/stats/usage.svg](docs/stats/usage.svg) (stars, 14-day clones/views, unique cloners, and cumulative `install.sh` downloads). The README embeds the chart and an `install.sh` downloads badge.

### Fixed

- Traffic totals in [docs/STATISTICS.md](docs/STATISTICS.md) no longer render as "—" when the traffic API is missing a `clones`/`views` array. Documented that the default Actions `GITHUB_TOKEN` cannot read GitHub traffic; set a `STATS_TOKEN` PAT secret for 14-day clone/view data.

## [2.1.0] - 2026-12-01

### Added

- **Repository statistics** — weekly GitHub Action updates [docs/STATISTICS.md](docs/STATISTICS.md) (stars, forks, 14-day clone/view traffic, release `install.sh` download totals).
- **Release workflow** — pushing a `v*.*.*` tag publishes a GitHub Release with `install.sh` attached (proxies install counts).

### Changed

- **Recommended install URL** — use `releases/latest/download/install.sh` instead of `raw.githubusercontent.com` so downloads are tracked.
- README badges for stars/forks and link to statistics.

## [2.0.0] - 2026-08-31

### Added
- **Canonical context model** — `AGENTS.md` now serves as the tool-agnostic source of truth for agent rules.
- **Agent Skills** — daily-ops prompts migrated to `.claude/skills/` for auto-activation in Claude Code.
- **Cursor Rule Generation** — `install.sh` now generates `.cursor/rules/*.mdc` workflows based on skill source.
- **Tool-specific installation** — added `--agent` flag to `install.sh` and interactive tool selection.
- **Memory staleness check** — `close-session` now includes shell logic to detect when `AGENTS.md` is outdated.

### Changed
- **Pointer-based configs** — `CLAUDE.md`, `.cursorrules`, and `GEMINI.md` are now thin pointers to `AGENTS.md`.
- **Installer safety** — `install.sh` now prevents overwriting existing `AGENTS.md` or pointer files.
- **README** — updated Quickstart to include agent selection.

## [1.0.0] - 2026-07-23

### Added

- One-command installer (`install.sh`) — copies prompts, templates, and examples into `.ai-onboarding/`
- Daily Ops cheatsheet (`DAILY_OPS.md`) — which prompt to use for everyday work
- Daily workflow prompts in `prompts/`:
  - `START_TASK.md` — scope and plan before coding
  - `FIX_BUG.md` — reproduce, root cause, minimal fix plan
  - `PREPARE_PR.md` — PR summary, test plan, risk notes
  - `CLOSE_SESSION.md` — refresh `AI_PROJECT_MEMORY.md` at session end
- Templates: `TASK_BRIEF.md.template`, `SESSION_NOTES.md.template`
- TYPO3 Daily Ops example (`examples/typo3-example.md`)

### Changed

- README: full lifecycle demo (~90 seconds), Daily Ops quickstart, updated structure and workflow diagram
- `PROJECT_ONBOARDING_PROMPT.md` Phase 8: points to `DAILY_OPS.md` for ongoing work
- CONTRIBUTING: branch reference `main` → `master`; daily prompts in scope

## [0.1.0] - 2026-07-22

### Added

- Universal AI project context recovery prompt (`PROJECT_ONBOARDING_PROMPT.md`)
- Stack add-on discovery checklists for common ecosystems (PHP/Composer, TYPO3, Laravel, Node/Express, Next.js, Python)
- Templates for project context, agent rules, context report, and durable memory
- Minimal examples: universal and Next.js web
- Repository documentation: README, CONTRIBUTING, SECURITY
- GitHub issue and pull request templates

[2.1.0]: https://github.com/himanshuramavat/ai-project-onboarding/releases/tag/v2.1.0
[2.0.0]: https://github.com/himanshuramavat/ai-project-onboarding/releases/tag/v2.0.0
[1.0.0]: https://github.com/himanshuramavat/ai-project-onboarding/releases/tag/v1.0.0
[0.1.0]: https://github.com/himanshuramavat/ai-project-onboarding/releases/tag/v0.1.0
