# AGENTS.md
Last verified: 2026-08-31, bfee883

## Critical Commands
- **Syntax Check:** `bash -n install.sh` (Check installer syntax)
- **Smoke Test:** `mkdir /tmp/onb-test && ./install.sh --target /tmp/onb-test --no-examples` (Verify installation)

## Engineering Conventions
- **Templates:** Use `*.template` extension in `templates/` (e.g., `templates/AI_PROJECT_MEMORY.md.template`).
- **Examples:** Use kebab-case names in `examples/` (e.g., `examples/universal-example.md`).
- **Prompts:** Must be tool-agnostic, use evidence citations, and include explicit completion gates.
- **Distribution:** New files MUST be added to `FILES`, `PROMPT_FILES`, `TEMPLATE_FILES`, or `EXAMPLE_FILES` in `install.sh` to be shipped.

## High-Risk Zones
- **`install.sh`**: Only executable in the repo. Affects target project filesystem.
    - **Guard:** `set -euo pipefail`. Only `mkdir -p` and `cp`/`curl` are used.
    - **Verification:** Always test against a scratch directory.
