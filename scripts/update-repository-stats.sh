#!/usr/bin/env bash
# Generate docs/STATISTICS.md from the GitHub REST API.
# Requires GITHUB_TOKEN for traffic and higher rate limits (CI provides this automatically).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

REPO="${GITHUB_REPOSITORY:-himanshuramavat/ai-project-onboarding}"
OUT="${1:-docs/STATISTICS.md}"
API="https://api.github.com"
RELEASE_INSTALL="https://github.com/${REPO}/releases/latest/download/install.sh"

auth_header() {
  if [[ -n "${GITHUB_TOKEN:-}" ]]; then
    printf 'Authorization: Bearer %s' "$GITHUB_TOKEN"
  fi
}

api_get() {
  local path="$1"
  local args=(-fsSL)
  if [[ -n "${GITHUB_TOKEN:-}" ]]; then
    args+=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
  fi
  args+=(-H "Accept: application/vnd.github+json")
  args+=(-H "X-GitHub-Api-Version: 2022-11-28")
  curl "${args[@]}" "${API}/repos/${REPO}${path}"
}

require_jq() {
  command -v jq >/dev/null 2>&1 || { echo "jq is required" >&2; exit 1; }
}

require_jq

generated_at="$(date -u +"%Y-%m-%d %H:%M UTC")"

repo_json="$(api_get "")"
stars="$(jq '.stargazers_count' <<<"$repo_json")"
forks="$(jq '.forks_count' <<<"$repo_json")"
watchers="$(jq '.subscribers_count // .watchers_count' <<<"$repo_json")"
open_issues="$(jq '.open_issues_count' <<<"$repo_json")"
pushed_at="$(jq -r '.pushed_at' <<<"$repo_json")"

clone_total="—"
clone_uniques="—"
views_total="—"
views_uniques="—"
traffic_note=""

if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  clones_json="$(api_get "/traffic/clones" 2>/dev/null || echo '{"count":0,"uniques":0}')"
  views_json="$(api_get "/traffic/views" 2>/dev/null || echo '{"count":0,"uniques":0}')"
  clone_total="$(jq '[.clones[].count] | add // 0' <<<"$clones_json" 2>/dev/null || echo "—")"
  clone_uniques="$(jq '[.clones[].uniques] | add // 0' <<<"$clones_json" 2>/dev/null || echo "—")"
  views_total="$(jq '[.views[].count] | add // 0' <<<"$views_json" 2>/dev/null || echo "—")"
  views_uniques="$(jq '[.views[].uniques] | add // 0' <<<"$views_json" 2>/dev/null || echo "—")"
  traffic_note="GitHub retains clone and view traffic for the **last 14 days** only."
else
  traffic_note="Clone/view traffic requires \`GITHUB_TOKEN\` (set automatically in GitHub Actions)."
fi

releases_json="$(api_get "/releases?per_page=100" 2>/dev/null || echo '[]')"

install_downloads_total="$(jq -f "${SCRIPT_DIR}/jq-install-downloads.jq" <<<"$releases_json")"

release_rows="$(jq -r -f "${SCRIPT_DIR}/jq-release-rows.jq" <<<"$releases_json" 2>/dev/null || true)"

if [[ -z "$release_rows" || "$release_rows" == "" ]]; then
  release_rows="| (no releases yet) | — | 0 |"
fi

mkdir -p "$(dirname "$OUT")"

cat >"$OUT" <<EOF
# Repository statistics

> **Auto-generated.** Do not edit by hand. Updated by [\`.github/workflows/update-repository-stats.yml\`](../.github/workflows/update-repository-stats.yml).

**Last updated:** ${generated_at}  
**Repository:** [${REPO}](https://github.com/${REPO})

## Summary

| Metric | Value |
| ------ | -----: |
| GitHub stars | ${stars} |
| Forks | ${forks} |
| Watchers | ${watchers} |
| Open issues | ${open_issues} |
| \`install.sh\` release downloads (all releases) | ${install_downloads_total} |
| Git clones (14d) | ${clone_total} |
| Unique cloners (14d) | ${clone_uniques} |
| Page views (14d) | ${views_total} |
| Unique visitors (14d) | ${views_uniques} |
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
- Refresh this file manually: \`GITHUB_TOKEN=... ./scripts/update-repository-stats.sh\`
- Create a release (uploads \`install.sh\`): push a version tag, e.g. \`git tag v2.1.0 && git push origin v2.1.0\` (see [\`.github/workflows/release.yml\`](../.github/workflows/release.yml)).

EOF

echo "Wrote ${OUT}"