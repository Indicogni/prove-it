<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-42 Blueprint graphs: line styles and the lab header's count (site owner)

Status: resolved 2026-12-09 by the site owner (option 1 of the request, see "Resolution"). Recorded 2026-12-09 by the chapter 42 fixer.

## Evidence

- AUTHORING §3.5 draws an open goal, "a hole still owed", as a dotted card (`fig-open`), and failure dashed. The hand-drawn I113 (chapter 36) follows that: a `sorry` node dotted, the blocked main theorem dashed. A review of 42-05 found that the generated `:::deps` graphs and the Blueprint Viewer use the reverse encoding, so one lesson shows both on one screen.
- The Blueprint Viewer's header for `generated/deps/42-05-event-log.json` shows each stage's `sorry` field (4, 1, 0: theorems with `sorry` written in them), while the lesson's prose quoted the engine's `sorries` fact (4, 2, 0: theorems that depend on a `sorry`, written or reached). A learner saw two numbers for the same stage with no label.

## What the chapter does now

- 42-05 names both counts before asking its question: the written ones from the `warnings` fact of each stage's file (one "declaration uses `sorry`" warning each) and the dependent ones from `sorries`.
- The trunk uses a new chapter figure, I4255, which labels every node with a word (proved, sorry, blocked). I113 follows a `:::from-math` note that its line styles are the reverse of the lab's, and its caption asks the reader to read the words.

## Request

1. Align the generated encoding with §3.5 (sorry dotted; blocked with a word and the accent, never the failure dash), or amend §3.5 and redraw I113 to match.
2. Label the lab header's number "written `sorry`" (and, if wanted, show the dependent count beside it as "depend on `sorry`").

## Resolution (site owner, 2026-12-09)

1. The generated encoding now follows §3.5 (`site/assets/figures.css`): a `sorry` card is dotted and muted, a blocked card solid in the accent colour with its word and `⊘`; nothing in a blueprint uses the failure dash. I113 was redrawn to match (its blocked main theorem and its legend swatch use a new `fig-card blocked` class, the accent outline; `fig-failed` is gone from the file, and the `<desc>` says "accent"). Its two captions say so: 36-05 "the accent-coloured main theorem blocked", 42-05 "It draws its cards as the lab does: proved solid, sorry dotted, blocked in the accent colour." Both stay within 40 words.
2. The number is labelled: each stage's badge reads "N written `sorry`", the lab's trend line "Written `sorry` by stage", and its announcement "N written sorry". The dependent count is left to the prose, which quotes the `sorries` fact.

The Blueprint Viewer also lost its second stage label (a counter beside each stage's own "Stage k of n" heading). Tests: `site/test/mastery-review.test.mjs` ("Blueprint graphs follow §3.5") and the headless-Chrome test in `site/test/dist.test.mjs`.
