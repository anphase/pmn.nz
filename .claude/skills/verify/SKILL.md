---
name: verify
description: Build pmn.nz from this checkout and drive it to the page you changed (browser) or run the full headless check.
---

# verify

pmn.nz is static: no sign-in, no seeded accounts, no fixtures.

1. Full gate (headless, exit 0 = pass): `bash scripts/ci-local.sh`.
2. To see the changed page: build into a temp dir and serve it on a free port, never a fixed one:
   ```
   d=$(mktemp -d) && JEKYLL_ENV=production bundle exec jekyll build --destination "$d" && python3 -u -m http.server 0 --bind 127.0.0.1 --directory "$d"   # note the port it prints; stop it by the PID you started
   ```
   Separately, `SITE_DIR="$d" npm run test:e2e` is a regression check (it serves the build itself, Chromium at 375px and 1280px, light and dark); it only visits the routes in `tests/e2e/pages.js` and leaves no preview running.
3. Open the page you changed, check the text, layout and both themes; report PASS, FAIL or SKIP (no runtime surface).

What only a person can check, and why: `docs/verification.md`. Do not report those as verified.
