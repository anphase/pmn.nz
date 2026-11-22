# Changelog

## [Unreleased]

### Changed
- 2026-11-22: `pages.yml` is `workflow_dispatch` only (no push trigger), with `timeout-minutes: 15` on both jobs and `cancel-in-progress: true`; deploys go through `coord ship` and `scripts/deploy.sh`.

### Added
- 2026-11-12: `bundle-audit check` in `scripts/ci-local.sh`, so a gem with a known advisory fails the local check.
- 2026-11-23: the `/fails/` ledger: one `_fails/` file per entry (when, what, cost, cause of death, revival condition), rendered on the Fails page only once published; two draft entries (Tenandlord, Looper) and a draft November 2026 graveyard post in `_drafts/`, all awaiting approval.
- 2026-11-07: `scripts/deploy.sh`, a local deploy that builds the site as pages.yml does and pushes the output to the `gh-pages` branch (`DEPLOY_DRY_RUN=1` builds without pushing).

### Fixed
- 2026-11-12: Updated nokogiri to 1.19.7 and addressable to 2.9.2 to pick up their security fixes.
