#!/usr/bin/env bash
# Install ai-project-onboarding into a target project (one command).
# Usage (recommended — counted in GitHub release download stats):
#   curl -fsSL https://github.com/himanshuramavat/ai-project-onboarding/releases/latest/download/install.sh | bash
# Fallback (not counted as a release download):
#   curl -fsSL https://raw.githubusercontent.com/himanshuramavat/ai-project-onboarding/master/install.sh | bash
#   ./install.sh --target /path/to/project
set -euo pipefail

REPO="himanshuramavat/ai-project-onboarding"
BRANCH="master"
RAW_BASE="https://raw.githubusercontent.com/${REPO}/${BRANCH}"
RELEASE_INSTALL_URL="https://github.com/${REPO}/releases/latest/download/install.sh"

TARGET_DIR=""
INSTALL_INTO=".ai-onboarding"
INSTALL_TO_ROOT=false
AGENT="none"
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
  --agent AGENT      AI tool selection: claude | cursor | both | none
  --no-examples     Skip copying examples/
  -h, --help        Show this help

One-liner (recommended — release download is tracked):
  curl -fsSL https://github.com/himanshuramavat/ai-project-onboarding/releases/latest/download/install.sh | bash

With options:
  curl -fsSL https://github.com/himanshuramavat/ai-project-onboarding/releases/latest/download/install.sh | bash -s -- --target /path/to/my-app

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
    --agent)    AGENT="${2:-}"; shift 2 ;;
    --no-examples) INCLUDE_EXAMPLES=false; shift ;;
    -h|--help)  usage; exit 0 ;;
    *)          err "unknown option: $1 (use --help)" ;;
  esac
done

# Handle interactive tool selection if --agent was not specified
if [[ "$AGENT" == "none" ]]; then
  if [[ -t 0 ]]; then
    printf "Which AI tool(s) do you use?\n[1] Claude Code\n[2] Cursor\n[3] Both\n[4] Skip\nSelection: "
    read -r choice
    case "$choice" in
      1) AGENT="claude" ;;
      2) AGENT="cursor" ;;
      3) AGENT="both" ;;
      *) AGENT="none" ;;
    esac
  else
    log "Non-interactive shell detected. Skipping agent skill installation. Use --agent [claude|cursor|both] to opt in."
  fi
fi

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
  AGENTS.md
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

POINTER_FILES=(
  "CLAUDE.md"
  ".cursorrules"
  "GEMINI.md"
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

  if [[ -f "$dest" ]]; then
    log "Skipping $rel: file already exists at $dest. Please merge manually."
    return 0
  fi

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

for ptr in "${POINTER_FILES[@]}"; do
  dest="${DEST}/${ptr}"
  if [[ -f "$dest" ]]; then
    log "Skipping $ptr: file already exists. Please merge manually."
  else
    printf "See AGENTS.md." > "$dest"
  fi
done

# Agent skill installation
if [[ "$AGENT" == "claude" || "$AGENT" == "both" ]]; then
  log "Installing Claude Code skills..."
  CLAUDE_SKILLS_DEST="${DEST}/.claude/skills"
  mkdir -p "$CLAUDE_SKILLS_DEST"

  if $is_local_repo; then
    # Copy local skills directory
    cp -r "${SCRIPT_DIR}/.claude/skills/"* "$CLAUDE_SKILLS_DEST/"
  else
    # Fetch skills from remote
    # Note: curl doesn't do recursive dir copies, so we iterate the known skills
    for skill in start-task fix-bug prepare-pr close-session; do
      mkdir -p "$CLAUDE_SKILLS_DEST/$skill"
      curl -fsSL "${RAW_BASE}/.claude/skills/$skill/SKILL.md" -o "$CLAUDE_SKILLS_DEST/$skill/SKILL.md"
    done
  fi
fi

if [[ "$AGENT" == "cursor" || "$AGENT" == "both" ]]; then
  log "Installing Cursor rules..."
  CURSOR_RULES_DEST="${DEST}/.cursor/rules"
  mkdir -p "$CURSOR_RULES_DEST"

  for skill in start-task fix-bug prepare-pr close-session; do
    # Source the content from local or remote
    if $is_local_repo; then
      src_file="${SCRIPT_DIR}/.claude/skills/$skill/SKILL.md"
    else
      src_file=$(mktemp)
      curl -fsSL "${RAW_BASE}/.claude/skills/$skill/SKILL.md" -o "$src_file"
    fi

    # Extract description from YAML frontmatter
    # Format: description: Triggers when...
    desc=$(grep "description:" "$src_file" | sed 's/^description: //' | sed 's/^"//;s/"$//;s/^'\''//;s/'\''$//')

    # Extract body (everything after the first ---)
    # Use sed to delete from first line to the second ---
    body=$(sed '1,/---/d' "$src_file" | sed '1,/---/d')

    # Adjust phrasing for Cursor @-mention
    body=$(echo "$body" | sed "s/activates automatically/invoked via @-mention (e.g., @$skill)/g")
    body=$(echo "$body" | sed "s/paste this/invoke @$skill/")

    # Write .mdc file
    cat <<EOF > "${CURSOR_RULES_DEST}/${skill}.mdc"
---
description: ${desc}
alwaysApply: false
---

This rule is invoked via @${skill} to help with the corresponding workflow.

${body}
EOF

    [[ "$src_file" == /tmp/* ]] && rm "$src_file"
  done
fi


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
