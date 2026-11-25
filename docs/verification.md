# Verification

Everything an agent can check runs with `bash scripts/ci-local.sh` (see `AGENTS.md`). The site has
no sign-in and no stored data, so there are no test accounts or fixtures to seed; the Playwright
suite serves a fresh production build on a free local port (`tests/e2e/global-setup.js`).

## Only a person can check

| Check | Why |
| --- | --- |
| Pages source set to `gh-pages`, DNS for the custom domain | Needs GitHub Settings and DNS; outside the repo and no agent credentials. (With network, an agent can still fetch https://pmn.nz and check the certificate.) |
| PageSpeed Insights score on the deployed URL | Runs against the live origin and Google's lab hardware; an agent with network can request it, local builds only cover `scripts/check-perf-assets.sh`. |
| External links still resolve | `html-proofer` runs with `--disable-external` to stay deterministic and offline; a network-enabled agent can probe them by hand. |
| Whether copy, photos and tone read right | Editorial judgement; automated checks cover structure, contrast and alt text only. |
| Real screen-reader (VoiceOver/NVDA) behaviour | axe finds rule violations, not how the page sounds or feels. |
| Owner decisions pending in `.tracking.md` (footer contact, share image, what /fails/ may publish) | Owner input, not testable. |
