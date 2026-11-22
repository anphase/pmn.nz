# pmn.nz
PMN.NZ Site
Repo for my blog

## Local checks

`bash scripts/ci-local.sh` is the single local check. It installs gems into `vendor/bundle`,
builds the site in production mode into a temporary directory (the tracked `_site/` is never
touched), then runs html-proofer on that output with external links disabled: internal links,
images, alt text and scripts, and finally `scripts/check-seo.rb` (titles, descriptions, canonical
and Open Graph tags, sitemap and robots.txt) with its unit tests, then the Playwright accessibility tests (`npm run test:e2e`, see
`docs/quality/a11y.md`) against the same build. It exits non-zero on any failure.

## Fails ledger

Each entry on `/fails/` below the original two is one file in `_fails/` with `when`, `what`,
`cost`, `cause` and `revival` in its front matter. A drafted entry says `published: false`, so the
production build leaves it out; I approve it by changing that to `published: true`.
`bundle exec jekyll serve --unpublished --drafts` previews every draft, and the monthly graveyard
posts wait in `_drafts/` the same way. `test/fails_ledger_test.rb` checks the fields and keeps drafts
off the live page.

## Local deploy

`bash scripts/deploy.sh` builds the site (production) and force-pushes it to the `gh-pages` branch using your git credentials; `DEPLOY_DRY_RUN=1` builds and stages only. It needs Pages set to "Deploy from a branch: gh-pages".
