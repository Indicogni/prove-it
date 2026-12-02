<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-01 The RECALL block shows cards from lessons that are not on the viewer's path

Status: resolved 2026-12-01 by the site owner. Before: open question (site owner). Not blocking for the chapter files; it changes what every lesson's RECALL shows. Recorded 2026-12-01 by the chapter 01 fixer (round 1).

## Evidence

`site/assets/course.js`, `initRecall`: when the viewer has no cards due, the block replaces the author's front-matter cards (`recall:` in the lesson) with a fallback of the cards from 1, 3 and 7 lessons back, counted in global course order. That order ignores the viewer's path. On lesson 01-03 the rendered RECALL therefore shows card 01-00-a, from the math fast lane, which a reader on Essentials never takes, and card 00-02-a, while the prose of the RECALL section, written for the front matter `recall: [01-02-a, 01-01-b, 01-02-b]`, names three different cards. The same happens on every lesson whose neighbours in global order include a lane lesson (01-00, 02-00) or a lesson of another branch.

## What the chapter does now

Nothing in the chapter files: each RECALL paragraph names the cards of its own front matter, as AUTHORING §5.5 asks, and keeps doing so.

## Request

1. When no cards are due, keep the author's front-matter cards; use the 1/3/7-lessons-back fallback only for a lesson whose front matter lists none.
2. Wherever a fallback is used, count back along the viewer's path (`site/paths.json`), never in global course order, and never pick a card from a lesson that is not on that path.

**Site owner, 2026-12-01: resolved.** Both points. RECALL shows due cards first (only from earlier lessons), and otherwise keeps the front-matter cards; it never replaces them with a fallback. Only a lesson whose front matter lists no card gets a fallback, computed at build time along each path and lens route that holds the lesson (1, 3 and 7 lessons back), and the page picks the reader's route. Card 01-00-a no longer shows on 01-01 or 01-03.

## Round 2 evidence (2026-12-01, chapter 01 fixer)

The fallback affects the whole chapter, not only 01-03. On a fresh browser (no review data), lesson 01-01 renders cards 01-00-a and 00-04-a in its RECALL block, in place of its front matter `recall: [00-05-a, 00-03-a, 00-01-a]`. Card 01-00-a asks what `(5 : Nat) - 7` and `(7 : Nat) / 2` give and answers "0 and 3", which is the answer of 01-02's commit a. So every Code-lens learner on Essentials, who never takes 01-00, sees the answer to 01-02's first prediction one lesson before it is asked. This is **blocking for 01-02's predict loop** (the COMMIT answerability and "no answer before the commitment" rules of §3.1), though not for the chapter files.

**Request (unchanged, restated).** Keep the front-matter cards when none are due; if a fallback is ever used, count back along the viewer's path and skip lessons of other lanes (01-00, 02-00) and branches.
