<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-03-01 One spoken reading for `=` and one for `==`

Status: resolved 2026-12-01: chapter 01 aligned 01-05; chapter 03 applied the restore (chapter 03 fixer, round 3, below). Recorded 2026-12-01 by the chapter 03 fixer (round 1). Not blocking.

## Evidence

- `chapters/01-values-types-functions/lessons/05-a-test-is-a-theorem-about.md` (line 101 on 2026-12-01) reads `==` aloud as "equals".
- `chapters/03-statements-are-types/lessons/01-prop-is-not-bool.md` reads `=` as "equals" and needs a different reading for `==`, because the lesson's point is that the two symbols do different jobs (`=` builds a statement of type `Prop`; `==` computes a `Bool`, `demos/PropOrBool.lean`).
- A round-1 reviewer of chapter 03 found that a learner who follows both lessons ends up with "equals" naming both symbols. The reading and input card I41 (chapter 00/01) carries the same row.

## What the chapter does now

03-01 says, in the `=` states, `==` computes section: "In lesson 01-05 you read `==` as "equals". From here on, read `=` as "equals" and `==` as "test-equals" (or "beq", after its class)." Chapter 01 is not edited.

## Request

Chapter 01 owner: align 01-05 (and the `==` row of card I41) with the readings above: `=` "equals", `==` "test-equals" or "beq". When that lands, 03-01 can drop its "In lesson 01-05 you read…" sentence.

**Chapter applied (2026-12-01, chapter 03 fixer, round 3).** Resolved. 01-05 (line 101) reads `==` as "test-equals" (its library name `beq`) and `=` as "equals", and I41 has no `==` row. 03-01's sentence "In lesson 01-05 you read `==` as "equals"" is gone; the section now reads "As in lesson 01-05, read `=` as "equals" and `==` as "test-equals" (or "beq", after its class)." No other chapter 03 file carried the old reading (`grep` for "01-05 you read" and "read `==` as").
