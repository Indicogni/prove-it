<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Launch checklist

For the course owner and the root-site owner, when version 2 is released (AUTHORING §1, §16.1). Builders never edit the root site repository (`indicogni-site`); the edits below are made by hand from this list.

Version 2 is published at [indicogni.com/learn/prove-it/](https://indicogni.com/learn/prove-it/). Each ticked box below names its evidence, checked on 2026-12-09 in the first pass of Phase 5 (`docs/BUILD-STATUS.md`). Each open box names its owner.

## Owner sign-offs (recorded in `DECISIONS/0000-owner-rulings.md`)

- [x] **#28 Accent waiver.** Green `#1E6B52` (light) / `#6CD9B2` (dark) sits 10° from the sibling accent `#0B6B5C`, below the 35° distinctness rule. Waiver granted: the accent is already live on the indicogni.com course index.
- [x] **#29 Prose licence.** New prose is CC BY-NC-SA 4.0, matching the sibling TLA+ course. Text published under CC BY 4.0 stays available under it in git history (`NOTICE.md` says so).
- [x] **#30 Retire the old course.** Yes. Every old URL under `/learn/prove-it/` redirects to its nearest new page.
- [ ] Release go/no-go, recorded in `DECISIONS/`. Open, owner: the course owner. The site went live before a recorded go/no-go; record one at the end of Phase 5.

## Redirects (owner ruling 30, AUTHORING §10.1)

- [x] `site/redirects.old.json` lists every URL the old site served with its new target, or `null` for old assets with no successor. Evidence: 61 entries; `node site/build.mjs` checks every target against the built pages.
- [x] The site build turns it into `dist/_redirects` as 301 redirects. Evidence: `dist/_redirects` (the old URLs and the short URLs that fit Cloudflare's redirect limit; the other `/x/` short URLs are forwarding pages, commit 627a157). Every chapter is released, so no redirect points at an "in preparation" anchor.
- [x] After deploy, a sample of old URLs answers with a 301 to the new page. Evidence: `/learn/prove-it/chapters/07` and `/learn/prove-it/chapters/07.html` → 301 to `/learn/prove-it/11-stuck/`; `/learn/prove-it/reference/glossary` → 301 to `/learn/prove-it/reference/#glossary`.

## Root site edits (by the root-site owner)

1. [x] Keep `Sitemap: https://indicogni.com/learn/prove-it/sitemap.xml` in `public/robots.txt`. Evidence: the live `https://indicogni.com/robots.txt` has the line.
2. [ ] Update the `projects.json` entry (the root card). Open, owner: the root-site owner. `{N}` is the generated lesson count and `{C}` the chapter count of the release, read from the build output `dist/learn/prove-it/assets/data/course.json` (`lessons` and `chapters`; `site/course.json` does not exist):

```json
{
  "title": "Prove It: Hands-On Mastery of Theorem Proving in Lean 4",
  "tag": "Learn",
  "url": "/learn/prove-it/",
  "blurb": "Lean checks the proof. You own the statement. Learn to state what you mean as a theorem, build a proof a machine checks, and say exactly what it does not establish. For programmers and mathematicians. A free course in a Git repository: Lean on your machine or in Codespaces, proof states in your browser, solutions included.",
  "meta": "{C} chapters · {N} lessons · Lean 4 · Mathlib",
  "accent": "#1E6B52",
  "accentDark": "#6CD9B2",
  "runs": "Your machine or Codespaces + browser"
}
```

## Deployment (owner only; not part of the build)

- [x] `wrangler.jsonc`: Worker `indicogni-prove-it`, route `indicogni.com/learn/prove-it*`, assets from `dist/`, no script, no bindings, no secrets. Evidence: the file as committed.
- [x] `node site/build.mjs && npx wrangler deploy`. Evidence: the live site serves the current build. Still open, with the release tag below: deploy from a clean checkout of that tag.
- [ ] The response headers on a lesson page match AUTHORING §10.8. CSP, `X-Frame-Options: DENY`, `X-Content-Type-Options`, `Referrer-Policy` and `Permissions-Policy` match (checked on `/learn/prove-it/start/`). HSTS does not: `dist/_headers` asks for `max-age=31536000`, and the live page sends `max-age=15552000`, which the zone's own HSTS setting sets. Open, owner: the course owner (the zone setting in Cloudflare).
- [x] No broken internal links. Evidence: the Phase 5 link crawl of `dist/` (2026-12-09): 18,601 links in 1,426 pages, 0 broken links and 0 bad anchors; its one hit is the skip link `#main` of `/404.html`, which the crawl counts as outside the base path.

## Repository (from `CONTRIBUTING.md`)

- [x] `main` replaced by `v2` only after the whole course passes validation (owner ruling "branch"). Evidence: the Phase 4 final gate (`docs/BUILD-STATUS.md`); Phase 5 validation continues on the published course.
- [ ] A release tag on `main`. Open, owner: the course owner. No tag exists yet.
- [ ] The repository settings checklist in `CONTRIBUTING.md` is complete (private vulnerability reporting, secret scanning, branch protection with Code Owner review, Dependabot, the `name-denylist` environment, tag protection, and "Template repository" on, which START.md's "Use this template" needs). Open, owner: the course owner.
- [ ] A human persona pilot is still recommended before wide promotion (owner ruling "pilot"). Open, owner: the course owner; the pilot backlog is in `docs/BUILD-STATUS.md`.
