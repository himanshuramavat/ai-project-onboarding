# Repository statistics

> **Auto-generated.** Do not edit by hand. Updated by [`.github/workflows/update-repository-stats.yml`](../.github/workflows/update-repository-stats.yml).

**Last updated:** 2026-12-02 13:52 UTC  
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
| `install.sh` release downloads (all releases) | 5 |
| Git clones (14d) | 34 |
| Unique cloners (14d) | 22 |
| Page views (14d) | 51 |
| Unique visitors (14d) | 7 |
| Last push to default branch | 2026-12-01T10:34:25Z |

GitHub retains clone and view traffic for the **last 14 days** only.

## Install downloads (proxy)

We attach `install.sh` to each [GitHub Release](https://github.com/himanshuramavat/ai-project-onboarding/releases). Download counts on that asset approximate **one-command installs**:

```bash
curl -fsSL https://github.com/himanshuramavat/ai-project-onboarding/releases/latest/download/install.sh | bash
```

Raw `raw.githubusercontent.com` installs are **not** counted by GitHub.

### Per release (`install.sh` asset)

| Tag | Published | `install.sh` downloads |
| --- | --------- | -----------------------: |
| v2.1.0 | 2026-12-01 | 5 |
| v2.0.0 | 2026-09-01 | 0 |
| v1.0.0 | 2026-07-23 | 0 |
| v0.1.0 | 2026-07-22 | 0 |

## Maintainer notes

- Full traffic charts: GitHub → **Insights → Traffic** (repo admins).
- 14-day clone/view totals in this file and the chart need a `STATS_TOKEN` repository secret. The default Actions `GITHUB_TOKEN` cannot call the traffic API.
- Refresh this file manually: `STATS_TOKEN=...` (or `GITHUB_TOKEN=...`) `./scripts/update-repository-stats.sh`
- Create a release (uploads `install.sh`): push a version tag, e.g. `git tag v2.1.0 && git push origin v2.1.0` (see [`.github/workflows/release.yml`](../.github/workflows/release.yml)).

