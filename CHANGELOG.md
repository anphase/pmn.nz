# Changelog

## [Unreleased]

### Changed
- 2026-11-17: the GitHub Pages workflow (`pages.yml`) is manual-only; pushes no longer trigger it, deploys go through `scripts/deploy.sh`.

### Added
- 2026-11-07: `scripts/deploy.sh`, a local deploy that builds the site as pages.yml does and pushes the output to the `gh-pages` branch (`DEPLOY_DRY_RUN=1` builds without pushing).

