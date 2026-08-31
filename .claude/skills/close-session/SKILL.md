---
name: Close Session
description: Triggers when wrapping up a session, ending the day, or saving context for next time. Phrases: 'wrap up for today', 'end of session', 'save context', 'close session'.
---

# Close Session

You are ending a development session. Your job is to **capture what changed and refresh project memory** so the next AI session (or teammate) starts warm — not cold.

---

## Non-Negotiable Rules

- **Read context first:** existing `AI_PROJECT_MEMORY.md` (or `AGENTS.md`), `PROJECT_CONTEXT.md`, and any `TASK_BRIEF.md` or `SESSION_NOTES.md` from this session.
- **Base updates on evidence:** inspect `git diff`, `git status`, and files touched during the session.
- **Prefer evidence over inference.** Label inferences as **Assumption** with rationale.
- **Keep memory short and high-signal.** Do not bloat `AI_PROJECT_MEMORY.md` / `AGENTS.md`.
- **No unrelated refactors.** Do not "clean up" code during session close.
- **Do not delete** existing memory content unless it is clearly outdated (replace with updated fact + evidence).

---

## Step 1: Session Summary

Document what happened this session:

- Tasks completed or partially completed
- Files created or modified
- Decisions made (with rationale)
- Bugs found or fixed
- Tests added or updated
- Commands run and their results (pass/fail)

Use [templates/SESSION_NOTES.md.template](templates/SESSION_NOTES.md.template) if the project does not already have session notes.

---

## Step 2: Refresh AI_PROJECT_MEMORY.md / AGENTS.md

Update memory sections as needed:

| Section | Update when... |
| ------- | -------------- |
| Last updated | Always — set to today's date and current commit hash |
| Active Development | Work started, continued, or finished |
| Conventions (Easy to Violate) | New pattern discovered or violation risk found |
| Common Pitfalls | New footgun encountered |
| When Touching X, Also Check Y | New coupling discovered |
| High-Risk Zones | New sensitive area touched |
| Verification Checklist | Commands or checks changed |

**Do not rewrite the entire file.** Patch only sections that changed. Keep the file compact.

---

## Step 3: Verify Memory Staleness

Run the following check to ensure the project memory is not silently rotting:

```bash
# Check if AGENTS.md is stale
AGENTS_PATH=$(ls AGENTS.md .ai-onboarding/AGENTS.md 2>/dev/null | head -n 1)

if [[ -n "$AGENTS_PATH" ]]; then
  last_verified_commit=$(grep "Last verified:" "$AGENTS_PATH" | awk '{print $NF}')
  if [[ -n "$last_verified_commit" ]]; then
    count=$(git rev-list --count "$last_verified_commit..HEAD" 2>/dev/null || echo "error")
    if [[ "$count" == "error" ]]; then
      echo "⚠️ Could not determine commit distance from $last_verified_commit. Please check manually."
    elif [[ $count -gt 15 ]]; then
      echo "⚠️ AGENTS.md is stale ($count commits since last verification). Please re-run onboarding on changed areas."
    fi
  else
    echo "⚠️ AGENTS.md has no 'Last verified' line. Please re-run onboarding."
  fi
else
  echo "⚠️ AGENTS.md not found in root or .ai-onboarding/. Please re-run onboarding."
fi
```

---

## Step 4: Flag Human Updates

If anything belongs in human-maintained docs, recommend updates to:

- `PROJECT_CONTEXT.md` — architecture, conventions, active work
- `CHANGELOG.md` or project changelog — user-facing changes
- README — setup or command changes

List these as recommendations; do not edit human docs unless the user asks.

---

## Step 5: Leftover Work

List clearly:

- Incomplete tasks
- Known bugs not fixed
- TODOs introduced this session
- Follow-up items for next session

---

## Step 6: Completion Gate

1. Present session summary (5–8 bullets).
2. Show diff or summary of memory changes.
3. List leftover work for next session.
4. Ask the user: **"Session close complete. Anything to add?"**

---

## Evidence Citation Format

```text
[Fact] Added Solr indexing for news records.
Evidence: packages/site_news/Classes/Indexer/NewsIndexer.php (new file), git diff
```

```text
[Assumption] Memory update covers all session changes.
Rationale: based on git diff; uncommitted editor buffers may exist — user should confirm.
```
