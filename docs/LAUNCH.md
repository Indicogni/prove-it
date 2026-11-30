<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Launch checklist

For the course owner and the root-site owner, when version 2 is released (AUTHORING §1, §16.1). Builders never edit the root site repository (`indicogni-site`); the edits below are made by hand from this list.

## Owner sign-offs (recorded in `DECISIONS/0000-owner-rulings.md`)

- [x] **#28 Accent waiver.** Green `#1E6B52` (light) / `#6CD9B2` (dark) sits 10° from the sibling accent `#0B6B5C`, below the 35° distinctness rule. Waiver granted: the accent is already live on the indicogni.com course index.
- [x] **#29 Prose licence.** New prose is CC BY-NC-SA 4.0, matching the sibling TLA+ course. Text published under CC BY 4.0 stays available under it in git history (`NOTICE.md` says so).
- [x] **#30 Retire the old course.** Yes. Every old URL under `/learn/prove-it/` redirects to its nearest new page.
- [ ] Release go/no-go after chapter 05 (Phase 1, §16.1 step 9), recorded in `DECISIONS/`.

## Redirects (owner ruling 30, AUTHORING §10.1)

- [ ] `site/redirects.old.json` lists every URL the old site served (index, chapters 01–16, cp1–cp4, labs, capstones, the three reference pages, 404, sitemap, old assets) with its suggested new target, or `null` for old assets with no successor.
- [ ] The site build turns it into `dist/_redirects` as 301 redirects. Until a target chapter is released, its redirect points at the course map anchor for that chapter, which lists it as "in preparation".
- [ ] After deploy, request a sample of old URLs (`/learn/prove-it/chapters/07`, `/learn/prove-it/chapters/07.html`, `/learn/prove-it/reference/glossary`) and confirm a 301 to the new page.

## Root site edits (by the root-site owner)

1. [ ] Keep `Sitemap: https://indicogni.com/learn/prove-it/sitemap.xml` in `public/robots.txt`.
2. [ ] Update the `projects.json` entry. `{N}` is the generated lesson count and `{C}` the chapter count of the release (from `site/course.json`):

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

- [ ] `wrangler.jsonc`: Worker `indicogni-prove-it`, route `indicogni.com/learn/prove-it*`, assets from `dist/`, no script, no bindings, no secrets.
- [ ] `node site/build.mjs && npx wrangler deploy` from a clean checkout of the release tag.
- [ ] The response headers on a lesson page match AUTHORING §10.8 (CSP, HSTS, `X-Frame-Options: DENY`, and the rest).

## Repository (from `CONTRIBUTING.md`)

- [ ] `main` replaced by `v2` only after the whole course passes validation (owner ruling "branch").
- [ ] The repository settings checklist in `CONTRIBUTING.md` is complete (private vulnerability reporting, secret scanning, branch protection with Code Owner review, Dependabot, the `name-denylist` environment, tag protection).
- [ ] A human persona pilot is still recommended before wide promotion (owner ruling "pilot").
