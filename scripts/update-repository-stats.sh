#!/usr/bin/env bash
# Generate docs/STATISTICS.md, append a dated row to docs/stats/history.csv,
# and render docs/stats/usage.svg from the GitHub REST API.
#
# Auth: STATS_TOKEN (a PAT) is preferred because the default Actions
# GITHUB_TOKEN cannot call the repository traffic API. GITHUB_TOKEN is still
# enough for stars, forks, and release download counts.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

REPO="${GITHUB_REPOSITORY:-himanshuramavat/ai-project-onboarding}"
OUT="${1:-docs/STATISTICS.md}"
HISTORY="${2:-docs/stats/history.csv}"
SVG="${3:-docs/stats/usage.svg}"
API="https://api.github.com"
RELEASE_INSTALL="https://github.com/${REPO}/releases/latest/download/install.sh"

# Prefer a PAT for traffic access; fall back to the Actions token.
AUTH_TOKEN="${STATS_TOKEN:-${GITHUB_TOKEN:-}}"

api_get() {
  local path="$1"
  local tmp code
  tmp="$(mktemp)"
  local args=(-sS -o "$tmp" -w "%{http_code}")
  if [[ -n "$AUTH_TOKEN" ]]; then
    args+=(-H "Authorization: Bearer ${AUTH_TOKEN}")
  fi
  args+=(-H "Accept: application/vnd.github+json")
  args+=(-H "X-GitHub-Api-Version: 2022-11-28")
  code="$(curl "${args[@]}" "${API}/repos/${REPO}${path}" || true)"
  if [[ "$code" != "200" ]]; then
    rm -f "$tmp"
    return 1
  fi
  cat "$tmp"
  rm -f "$tmp"
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || { echo "$1 is required" >&2; exit 1; }
}

require_cmd jq
require_cmd curl
require_cmd python3

generated_at="$(date -u +"%Y-%m-%d %H:%M UTC")"
today="$(date -u +"%Y-%m-%d")"

repo_json="$(api_get "")"
stars="$(jq '.stargazers_count' <<<"$repo_json")"
forks="$(jq '.forks_count' <<<"$repo_json")"
watchers="$(jq '.subscribers_count // .watchers_count' <<<"$repo_json")"
open_issues="$(jq '.open_issues_count' <<<"$repo_json")"
pushed_at="$(jq -r '.pushed_at' <<<"$repo_json")"

clone_total=""
clone_uniques=""
views_total=""
views_uniques=""
traffic_note=""
traffic_display() { [[ -n "$1" ]] && printf '%s' "$1" || printf '—'; }

if [[ -z "$AUTH_TOKEN" ]]; then
  traffic_note="Clone/view traffic requires authentication. In GitHub Actions, set a \`STATS_TOKEN\` repository secret (a PAT with access to this repo; classic \`repo\` scope, or a fine-grained token that can read traffic). The default \`GITHUB_TOKEN\` cannot call the traffic API."
elif clones_json="$(api_get "/traffic/clones" 2>/dev/null)" && views_json="$(api_get "/traffic/views" 2>/dev/null)" \
  && jq -e 'has("count")' <<<"$clones_json" >/dev/null 2>&1 \
  && jq -e 'has("count")' <<<"$views_json" >/dev/null 2>&1; then
  clone_total="$(jq -r '.count // 0' <<<"$clones_json")"
  clone_uniques="$(jq -r '.uniques // 0' <<<"$clones_json")"
  views_total="$(jq -r '.count // 0' <<<"$views_json")"
  views_uniques="$(jq -r '.uniques // 0' <<<"$views_json")"
  traffic_note="GitHub retains clone and view traffic for the **last 14 days** only."
else
  traffic_note="Clone/view traffic is unavailable with the current token (the default Actions \`GITHUB_TOKEN\` cannot access this endpoint). Add a \`STATS_TOKEN\` repository secret — a PAT with access to this repo (classic \`repo\` scope, or a fine-grained token that can read traffic) — and re-run the workflow."
fi

releases_json="$(api_get "/releases?per_page=100" 2>/dev/null || echo '[]')"

install_downloads_total="$(jq -f "${SCRIPT_DIR}/jq-install-downloads.jq" <<<"$releases_json")"

release_rows="$(jq -r -f "${SCRIPT_DIR}/jq-release-rows.jq" <<<"$releases_json" 2>/dev/null || true)"

if [[ -z "$release_rows" ]]; then
  release_rows="| (no releases yet) | — | 0 |"
fi

mkdir -p "$(dirname "$OUT")" "$(dirname "$HISTORY")" "$(dirname "$SVG")"

# Resolve paths relative to the repo root when the caller passes a relative path.
if [[ "$OUT" != /* ]]; then OUT="${ROOT_DIR}/${OUT}"; fi
if [[ "$HISTORY" != /* ]]; then HISTORY="${ROOT_DIR}/${HISTORY}"; fi
if [[ "$SVG" != /* ]]; then SVG="${ROOT_DIR}/${SVG}"; fi

python3 "${SCRIPT_DIR}/render-stats-chart.py" \
  --history "$HISTORY" \
  --svg "$SVG" \
  --theme auto \
  --date "$today" \
  --generated-at "$generated_at" \
  --stars "$stars" \
  --forks "$forks" \
  --watchers "$watchers" \
  --open-issues "$open_issues" \
  --install-downloads "$install_downloads_total" \
  --clones "$clone_total" \
  --unique-cloners "$clone_uniques" \
  --views "$views_total" \
  --unique-visitors "$views_uniques"

# Relative links from docs/STATISTICS.md
chart_link="stats/usage.svg"
history_link="stats/history.csv"

cat >"$OUT" <<EOF
# Repository statistics

> **Auto-generated.** Do not edit by hand. Updated by [\`.github/workflows/update-repository-stats.yml\`](../.github/workflows/update-repository-stats.yml).

**Last updated:** ${generated_at}  
**Repository:** [${REPO}](https://github.com/${REPO})

[![Usage statistics](${chart_link})](${chart_link})

Weekly snapshots are stored in [\`${history_link}\`](${history_link}) and rendered to the chart above (stars, 14-day clones/views, and cumulative \`install.sh\` release downloads).

## Summary

| Metric | Value |
| ------ | -----: |
| GitHub stars | ${stars} |
| Forks | ${forks} |
| Watchers | ${watchers} |
| Open issues | ${open_issues} |
| \`install.sh\` release downloads (all releases) | ${install_downloads_total} |
| Git clones (14d) | $(traffic_display "$clone_total") |
| Unique cloners (14d) | $(traffic_display "$clone_uniques") |
| Page views (14d) | $(traffic_display "$views_total") |
| Unique visitors (14d) | $(traffic_display "$views_uniques") |
| Last push to default branch | ${pushed_at} |

${traffic_note}

## Install downloads (proxy)

We attach \`install.sh\` to each [GitHub Release](https://github.com/${REPO}/releases). Download counts on that asset approximate **one-command installs**:

\`\`\`bash
curl -fsSL ${RELEASE_INSTALL} | bash
\`\`\`

Raw \`raw.githubusercontent.com\` installs are **not** counted by GitHub.

### Per release (\`install.sh\` asset)

| Tag | Published | \`install.sh\` downloads |
| --- | --------- | -----------------------: |
${release_rows}

## Maintainer notes

- Full traffic charts: GitHub → **Insights → Traffic** (repo admins).
- 14-day clone/view totals in this file and the chart need a \`STATS_TOKEN\` repository secret. The default Actions \`GITHUB_TOKEN\` cannot call the traffic API.
- Refresh this file manually: \`STATS_TOKEN=...\` (or \`GITHUB_TOKEN=...\`) \`./scripts/update-repository-stats.sh\`
- Create a release (uploads \`install.sh\`): push a version tag, e.g. \`git tag v2.1.0 && git push origin v2.1.0\` (see [\`.github/workflows/release.yml\`](../.github/workflows/release.yml)).

EOF

echo "Wrote ${OUT}"
