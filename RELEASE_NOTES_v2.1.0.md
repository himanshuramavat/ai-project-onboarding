# v2.1.0 — Usage statistics and release-based install

## Added

- Weekly [docs/STATISTICS.md](docs/STATISTICS.md) (stars, forks, clone/view traffic, release install downloads).
- Release workflow: tag `v*.*.*` → GitHub Release with `install.sh` asset.

## Changed

- Recommended install URL:

```bash
curl -fsSL https://github.com/himanshuramavat/ai-project-onboarding/releases/latest/download/install.sh | bash
```

Installs via this URL are counted toward release download statistics.