---
name: verify
description: Build pmn.nz from this checkout and drive it to the page you changed (browser) or run the full headless check.
---

# verify

pmn.nz is static: no sign-in, no seeded accounts, no fixtures.

1. Full gate (headless, exit 0 = pass): `bash scripts/ci-local.sh`.
2. To see a page: build into a temp dir and serve it on a free port, never a fixed one:
   ```
   d=$(mktemp -d "$TMPDIR/pmn.XXXXXX"); JEKYLL_ENV=production bundle exec jekyll build --destination "$d"
   python3 -m http.server 0 --bind 127.0.0.1 --directory "$d"   # note the port it prints; stop it by the PID you started
   ```
   or `SITE_DIR="$d" npm run test:e2e` (serves the build itself and drives Chromium at 375px and 1280px, light and dark).
3. Open the page you changed, check the text, layout and both themes; report PASS, FAIL or SKIP (no runtime surface).

What only a person can check, and why: `docs/verification.md`. Do not report those as verified.
