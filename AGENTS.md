# AGENTS.md

pmn.nz is a static Jekyll 4 site (no server, no sign-in, no database).

## The one headless command

```
bash scripts/ci-local.sh
```

Builds the site in production mode into a temp dir and runs the advisory audit, html-proofer,
SEO checks, unit tests, the performance-asset check and the Playwright accessibility/keyboard/theme
suite (Chromium, 4 workers). Exit 0 means pass. Needs Ruby/bundler and Node; no network beyond
gem/npm/Chromium install and the advisory-db update.

Faster loop while iterating: `npm test` (unit) and `SITE_DIR=<built dir> npm run test:e2e`.

## Verifying a change

Use the `verify` skill (`.claude/skills/verify/SKILL.md`). What only a person can check is listed
in `docs/verification.md`. Test accounts and fixtures: none needed, the site has no sign-in or data.
