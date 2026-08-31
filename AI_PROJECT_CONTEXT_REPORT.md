# AI Project Context Report: ai-project-onboarding

## Phase 0: Ground Truth
- **Repository Root:** `/Users/nitsan/www/t3-planet/ai-project-onboarding`
- **Project Type:** Single project (content-only distribution).
- **Package Manager:** None.
- **Primary Languages:** Bash (scripts), Markdown (content).
- **Local Start:** Not an application. `install.sh` is the primary executable.
- **Test Command:** `bash -n install.sh` (syntax check).
- **Lint Command:** No formal linter; manual review based on `CONTRIBUTING.md`.

## Phase 1: Context Sources
1. `CLAUDE.md` - Project-specific instructions for AI agents.
2. `README.md` - High-level overview and usage instructions.
3. `CONTRIBUTING.md` - Contribution standards and review process.
4. `.github/` - GitHub templates and workflows.
5. `.editorconfig` - Formatting rules.

## Phase 2: Project Structure
- **Purpose:** Provide a tool-agnostic standard (prompts and templates) for AI coding assistants to reconstruct project context and maintain alignment.
- **Technology Stack:** Bash, Markdown.
- **Architecture:** A distribution repository. The `install.sh` script copies a set of prompts, templates, and examples into a target project's `.ai-onboarding/` directory.
- **Deployment:** Distributed via GitHub; installed via `curl | bash`.
- **Major Modules:**
    - `install.sh`: Installation logic.
    - `PROJECT_ONBOARDING_PROMPT.md`: The primary context recovery prompt.
    - `DAILY_OPS.md` & `prompts/`: Workflow guides for ongoing tasks.
    - `templates/`: Scaffolds for context reports, memory, and task briefs.
    - `examples/`: Reference implementations of the workflow.

## Phase 3: Historical Context
- **Timeline:**
    - `4a508eb` (~3 months ago): Initial release v0.1.0.
    - `bfee883` (~6 weeks ago): Added one-command installer feature.
- **Observation:** The project is in early stages, focusing on the delivery mechanism (installer) and the core prompts.

## Phase 4: Current Work
- **WIP/Debt:** No internal `TODO`s or `FIXME`s found in the project logic.
- **Note:** `TODO`s and `FIXME`s found in `examples/` are intentional demonstrations for the recovery prompt.

## Phase 5: Engineering Conventions
- **Naming:**
    - Templates use `*.template` extension in `templates/` (e.g., `templates/AI_PROJECT_MEMORY.md.template`).
    - Examples use kebab-case in `examples/` (e.g., `examples/universal-example.md`).
- **Content Standards:**
    - **Tool-Agnostic:** No tool-specific instructions in prompts (e.g., no "Use Cursor's @ symbol").
    - **Evidence-Driven:** All claims must be cited (file path + line).
    - **Labelling:** Explicit use of `[Fact]` and `[Assumption]`.
    - **Gates:** Prompts must end with a completion gate ("Proceed?").
- **Development:**
    - Shell scripts must be syntax-checked with `bash -n`.
    - New files must be added to the `FILES` arrays in `install.sh` to be distributed.

## Phase 6: Risk Analysis
- **High-Risk Zones:**
    - `install.sh`: The only executable. Any bug here could affect the target project's filesystem.
    - **Guard:** Uses `set -euo pipefail` for strict error handling. Only performs `mkdir -p` and `cp`/`curl`.
- **Verification:** Verify `install.sh` against a scratch directory before release.
