#!/usr/bin/env bash
# Install ai-project-onboarding into a target project (one command).
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/himanshuramavat/ai-project-onboarding/master/install.sh | bash
#   curl -fsSL ... | bash -s -- --target /path/to/project
#   ./install.sh --target /path/to/project
set -euo pipefail

REPO="himanshuramavat/ai-project-onboarding"
BRANCH="master"
RAW_BASE="https://raw.githubusercontent.com/${REPO}/${BRANCH}"

TARGET_DIR=""
INSTALL_INTO=".ai-onboarding"
INSTALL_TO_ROOT=false
INCLUDE_EXAMPLES=true

usage() {
  cat <<'EOF'
Install ai-project-onboarding into a project.

Usage:
  install.sh [options]

Options:
  --target DIR      Project directory (default: current directory)
  --into DIR        Subfolder inside target (default: .ai-onboarding)
  --root            Install directly into target root (no subfolder)
  --no-examples     Skip copying examples/
  -h, --help        Show this help

One-liner (from any machine):
  curl -fsSL https://raw.githubusercontent.com/himanshuramavat/ai-project-onboarding/master/install.sh | bash

With options:
  curl -fsSL .../install.sh | bash -s -- --target /path/to/my-app

After install:
  1. cd into your project
  2. Tell your AI: "Follow .ai-onboarding/PROJECT_ONBOARDING_PROMPT.md ..."
  3. Daily work: open .ai-onboarding/DAILY_OPS.md
EOF
}

log() { printf '==> %s\n' "$*"; }
err() { printf 'install.sh: error: %s\n' "$*" >&2; exit 1; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)   TARGET_DIR="${2:-}"; shift 2 ;;
    --into)     INSTALL_INTO="${2:-}"; shift 2 ;;
    --root)     INSTALL_TO_ROOT=true; shift ;;
    --no-examples) INCLUDE_EXAMPLES=false; shift ;;
    -h|--help)  usage; exit 0 ;;
    *)          err "unknown option: $1 (use --help)" ;;
  esac
done

SCRIPT_PATH="${BASH_SOURCE[0]:-}"
SCRIPT_DIR=""
if [[ -n "$SCRIPT_PATH" && "$SCRIPT_PATH" != "bash" && "$SCRIPT_PATH" != "-" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"
fi

if [[ -z "$TARGET_DIR" ]]; then
  TARGET_DIR="$(pwd)"
fi

TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"

if $INSTALL_TO_ROOT; then
  DEST="$TARGET_DIR"
else
  DEST="${TARGET_DIR%/}/${INSTALL_INTO}"
fi

mkdir -p "$DEST"

# Files to install (paths relative to repo root)
FILES=(
  PROJECT_ONBOARDING_PROMPT.md
  DAILY_OPS.md
)
PROMPT_FILES=(
  prompts/START_TASK.md
  prompts/FIX_BUG.md
  prompts/PREPARE_PR.md
  prompts/CLOSE_SESSION.md
)
TEMPLATE_FILES=(
  templates/AI_PROJECT_CONTEXT_REPORT.md.template
  templates/AI_PROJECT_MEMORY.md.template
  templates/CLAUDE.md.template
  templates/PROJECT_CONTEXT.md.template
  templates/TASK_BRIEF.md.template
  templates/SESSION_NOTES.md.template
)
EXAMPLE_FILES=(
  examples/universal-example.md
  examples/web-example-nextjs.md
  examples/typo3-example.md
)

ALL_FILES=("${FILES[@]}" "${PROMPT_FILES[@]}" "${TEMPLATE_FILES[@]}")
if $INCLUDE_EXAMPLES; then
  ALL_FILES+=("${EXAMPLE_FILES[@]}")
fi

is_local_repo=false
if [[ -n "$SCRIPT_DIR" && -f "${SCRIPT_DIR}/PROJECT_ONBOARDING_PROMPT.md" && -d "${SCRIPT_DIR}/prompts" ]]; then
  is_local_repo=true
fi

copy_file() {
  local rel="$1"
  local src dest_dir dest
  dest_dir="$(dirname "${DEST}/${rel}")"
  mkdir -p "$dest_dir"
  dest="${DEST}/${rel}"

  if $is_local_repo; then
    src="${SCRIPT_DIR}/${rel}"
    [[ -f "$src" ]] || err "missing local file: $src"
    cp "$src" "$dest"
  else
    curl -fsSL "${RAW_BASE}/${rel}" -o "$dest"
  fi
}

log "Installing to ${DEST}"

for rel in "${ALL_FILES[@]}"; do
  copy_file "$rel"
done

log "Done. Installed $((${#ALL_FILES[@]})) files."

if $INSTALL_TO_ROOT; then
  ONBOARDING_PATH="PROJECT_ONBOARDING_PROMPT.md"
  DAILY_OPS_PATH="DAILY_OPS.md"
else
  ONBOARDING_PATH="${INSTALL_INTO}/PROJECT_ONBOARDING_PROMPT.md"
  DAILY_OPS_PATH="${INSTALL_INTO}/DAILY_OPS.md"
fi

cat <<EOF

Next steps:
  1. Open your AI assistant in: ${TARGET_DIR}
  2. Onboard once:
     "Follow ${ONBOARDING_PATH}. Write AI_PROJECT_CONTEXT_REPORT.md and AI_PROJECT_MEMORY.md. Do not change source code."
  3. Daily work: open ${DAILY_OPS_PATH}

EOF
