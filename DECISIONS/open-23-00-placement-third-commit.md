<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-23-00 A third placement commit in a first-time lesson

Status: open, not blocking (23-00 ships a two-item placement check that tests what its skip rule names). Recorded 2026-12-02 by the chapter 23 fixer (round 3). Owner: site owner (`site/lib/lint.mjs`, the COMMIT count) and the integrator or owner (AUTHORING §3.1, the COMMIT row; a line beside `DECISIONS/0006-owner-rulings-spine.md` #5).

## Evidence

The accepted round-3 finding "placement check does not test what 23-00 teaches" (math-learner reviewer, software branch) asks for three commits in 23-00: a byte-order or hex question, the existing wrap question (200 + 100 in an 8-bit register), and a question on what an "unsatisfiable" answer with a certificate establishes, with the skip rule "all three right at 90 %".

AUTHORING §3.1 allows three `commit` blocks only in a `lane: math-fast` lesson (ruling 0006 #5), and the lint enforces it:

```text
site/lib/lint.mjs: const maxCommits = fm.lane === 'math-fast' ? 3 : 2;
```

A third block in 23-00 makes `node site/build.mjs` report "COMMIT needs one or two commit blocks (found 3)". AUTHORING §4.1 says each first-time lesson (23-00, 26-00, 35-00, 36-00) is "skippable through a placement COMMIT", which is the reason ruling #5 gives for the fast lane: the predictions are the placement check, and with two items a topic the lesson teaches goes untested.

## What the chapter does now

23-00 keeps two commits, both on the topics its skip rule names: commit a, the bytes `0xBB`, `0x01` read little-endian (hex and byte order; answer from the fact `BinaryByHand#leHexBytes`, per-value bands for 188 and for the big-endian reading 47873); commit b, what a checked "unsatisfiable" with a certificate establishes (distractors `solver-tried-every-row`, `unsat-means-bug`, `certificate-lists-assignments`). The skip rule reads "if both are right at 90 %, go on to 23-01, which starts fixed-width arithmetic from the beginning": 23-01's own COMMIT and REASON teach wrap on `UInt8` from scratch, since on the Code lens 23-00 is not on the path. The wrap question and the `0b1011` question are "Write something before opening" folds in REASON, which nothing records.

## Request

Allow up to three `commit` blocks in a `lane: first-time` lesson, as in a `lane: math-fast` one (`maxCommits = ['math-fast', 'first-time'].includes(fm.lane) ? 3 : 2`), and name both lanes in the AUTHORING §3.1 COMMIT row.

## Restore, once it lands

Turn 23-00's wrap fold back into a commit between a and b (`id: b`, the old choices "300: the register grows a ninth bit" `misc=register-widens`, "255: the register stops at the largest value it holds" `misc=wrap-saturates`, "44: the register keeps the lowest eight bits of the sum" correct; feedback as in the round-2 text), rename the certificate commit `c`, re-add the two local tags to `chapters/23-bits/chapter.json`, move the fold's text into `:::reveal b` before the `(200 + 100) % 256` demo, and change the skip rule to "if all three are right at 90 %".

## Site owner, 2026-12-08 (Mastery pre-flight): site half resolved

The lint already allows one to four `commit` blocks in a `lane: first-time` lesson (`maxCommits` in `site/lib/lint.mjs`, with a test), since `open-35-00-placement-commits.md`; AUTHORING §3.1 carries the same sentence, and the owner's confirmation of the number is asked there. Nothing else is needed from the site: the restore above is the chapter's.
