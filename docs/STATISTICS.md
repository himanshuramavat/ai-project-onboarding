# Repository statistics

> **Auto-generated.** Do not edit by hand. Updated by [`.github/workflows/update-repository-stats.yml`](../.github/workflows/update-repository-stats.yml).

**Last updated:** 2026-12-01 10:26 UTC  
**Repository:** [himanshuramavat/ai-project-onboarding](https://github.com/himanshuramavat/ai-project-onboarding)

[![Usage statistics](stats/usage.svg)](stats/usage.svg)

Weekly snapshots are stored in [`stats/history.csv`](stats/history.csv) and rendered to the chart above (stars, 14-day clones/views, and cumulative `install.sh` release downloads).

## Summary

| Metric | Value |
| ------ | -----: |
| GitHub stars | 3 |
| Forks | 0 |
| Watchers | 0 |
| Open issues | 0 |
| `install.sh` release downloads (all releases) | 3 |
| Git clones (14d) | — |
| Unique cloners (14d) | — |
| Page views (14d) | — |
| Unique visitors (14d) | — |
| Last push to default branch | 2026-12-01T07:52:08Z |

Clone/view traffic is unavailable with the current token (the default Actions `GITHUB_TOKEN` cannot access this endpoint). Add a `STATS_TOKEN` repository secret — a PAT with access to this repo (classic `repo` scope, or a fine-grained token that can read traffic) — and re-run the workflow.

## Install downloads (proxy)

We attach `install.sh` to each [GitHub Release](https://github.com/himanshuramavat/ai-project-onboarding/releases). Download counts on that asset approximate **one-command installs**:

```bash
curl -fsSL https://github.com/himanshuramavat/ai-project-onboarding/releases/latest/download/install.sh | bash
```

Raw `raw.githubusercontent.com` installs are **not** counted by GitHub.

### Per release (`install.sh` asset)

| Tag | Published | `install.sh` downloads |
| --- | --------- | -----------------------: |
| v2.1.0 | 2026-12-01 | 3 |
| v2.0.0 | 2026-09-01 | 0 |
| v1.0.0 | 2026-07-23 | 0 |
| v0.1.0 | 2026-07-22 | 0 |

## Maintainer notes

- Full traffic charts: GitHub → **Insights → Traffic** (repo admins).
- 14-day clone/view totals in this file and the chart need a `STATS_TOKEN` repository secret. The default Actions `GITHUB_TOKEN` cannot call the traffic API.
- Refresh this file manually: `STATS_TOKEN=...` (or `GITHUB_TOKEN=...`) `./scripts/update-repository-stats.sh`
- Create a release (uploads `install.sh`): push a version tag, e.g. `git tag v2.1.0 && git push origin v2.1.0` (see [`.github/workflows/release.yml`](../.github/workflows/release.yml)).

