<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-02-review The chapter page calls every review "a teammate's proof"

Status: resolved 2026-12-01 by the site owner. Before: open, not blocking. Owner: site (`site/build.mjs`, the "Beyond the lessons" list). Recorded 2026-12-01 by the chapter 02 review and AI builder.

## Evidence

`site/build.mjs` writes one fixed label for every chapter's review item:

```text
Review a teammate’s proof · <folder>/review/ · ./prove check <NN>-review
```

Chapter 02's review (`chapters/02-data-you-define/review/`) holds no proof: the teammate's change is a function, `canDo`, an access table written with a `match`, and the flaw is a wildcard row. Chapters 00 to 02 have no theorem in the learner's hands, so the label promises something the item does not contain. Built page: `dist/learn/prove-it/02-data-you-define/index.html`, "Beyond the lessons".

## What the chapter does now

Nothing in the chapter can change the label. `review/REVIEW.md` and `PR.md` call the item a review of a teammate's code, and the hint and answer files say "function" throughout.

## Request

Use a neutral label, "Review a teammate's change", or read the label from the first heading of `review/REVIEW.md` (chapter 02: "Review 02: an access table with wildcards").

**Site owner, 2026-12-01: resolved.** The chapter page reads "Review a teammate's change: <title>", the title taken from the first heading of `review/REVIEW.md` (with its "Review NN:" prefix dropped).
