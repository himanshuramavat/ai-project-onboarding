# Contributing

Thank you for helping improve the universal AI project onboarding standard.

## What We Accept

- Improvements to `PROJECT_ONBOARDING_PROMPT.md`
- New or improved daily prompts in `prompts/`
- Improvements to `DAILY_OPS.md`
- New or improved templates in `templates/`
- New examples in `examples/` (must be minimal and tool-agnostic)
- Documentation fixes in `README.md` and related files
- GitHub templates and repo hygiene improvements

## What We Avoid

- Tool-specific prompts that cannot be used by other AI coding assistants
- Examples containing real secrets, credentials, or proprietary code
- Overly long examples — keep them focused and copy-paste friendly
- Changes that require proprietary tooling to use this repo

## How to Contribute

1. Fork the repository and create a branch from `master`.
2. Make your changes following the standards below.
3. Update `CHANGELOG.md` under `[Unreleased]` if the change is user-facing.
4. Open a pull request using the PR template.

## Publishing a release

Tagged releases attach `install.sh` as a downloadable asset (used for install statistics). From `master` after updating `CHANGELOG.md`:

```bash
git tag v2.1.0
git push origin v2.1.0
```

`.github/workflows/release.yml` creates the GitHub Release and uploads `install.sh`. Point users at:

`https://github.com/himanshuramavat/ai-project-onboarding/releases/latest/download/install.sh`

Weekly (or on demand), `.github/workflows/update-repository-stats.yml` refreshes [docs/STATISTICS.md](docs/STATISTICS.md), appends [docs/stats/history.csv](docs/stats/history.csv), and regenerates [docs/stats/usage.svg](docs/stats/usage.svg).

14-day clone and view counts need a `STATS_TOKEN` repository secret. Create a PAT with access to this repo (classic `repo` scope, or a fine-grained token that can read traffic), add it as `STATS_TOKEN`, then re-run **Update repository statistics**. The default `GITHUB_TOKEN` can update stars, forks, and release download counts, but GitHub does not let it call the traffic API.

## Standards

### Prompts and Templates

- Use clear phase-based structure with explicit completion gates.
- Distinguish **facts** from **assumptions** in examples.
- Require evidence citations for important claims.
- Keep language tool-agnostic (Cursor, Claude Code, Aider, Cline, etc.).

### Examples

Each example should:

- Demonstrate how an agent fills `AI_PROJECT_CONTEXT_REPORT.md` and `AI_PROJECT_MEMORY.md`
- Include at least one **Fact** and one **Assumption** with rationale
- Use fictional or generic project names (no real customer data)
- Stay under ~300 lines unless complexity truly requires more

### Naming Conventions

- Templates: `*.template` extension in `templates/`
- Examples: descriptive kebab-case names in `examples/`
- Use consistent terminology: "context report" (detailed) vs "memory" (compact)

## Review Process

Maintainers will review PRs for:

- Clarity and usability for AI agents
- Cross-tool compatibility
- No secrets or sensitive data
- Consistency with existing structure

## Questions

Open a GitHub issue with the "Template improvement" or "New example request" template.
