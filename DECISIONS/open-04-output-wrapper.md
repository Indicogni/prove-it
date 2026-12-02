<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-04 A Lean-only mode for `{{output}}`

Status: resolved 2026-12-01 by the site owner (both forms). Before: open question (site owner, engine owner). Recorded 2026-11-30 by the chapter 04 fixer (round 1). Not blocking.

## Evidence

`generated/out/04-the-proof-state/demos/FeedTheWrongFact.txt`, rendered by `{{output 04-the-proof-state/demos/FeedTheWrongFact}}` in lesson 04-01, is:

```text
04-the-proof-state/demos/FeedTheWrongFact  FeedTheWrongFact.lean
elaborated: 1 error (line 15: Application type mismatch: The argument)
chapters/04-the-proof-state/demos/FeedTheWrongFact.lean:15:17: error: Application type mismatch: The argument
…
as expected: error app-type-mismatch
```

The first two lines and the last are the course checker's, not Lean's. A reviewer read "as expected" as if Lean had expected the error.

## What the chapter does now

At its first `{{output}}` (04-01, the `FeedTheWrongFact` fold) the lesson says which lines come from the checker and what "as expected" means. Later lessons introduce such blocks with "the check of … prints this", never "Lean prints this".

## Request

A variant such as `{{output <key> lean}}` (or `:::read-the-error` style rendering for `{{output}}`) that shows only Lean's messages, from the first `<file>:<line>:<col>:` line to the line before the verdict; or a visual split in the rendered box between the checker's header and verdict and Lean's lines.

**Site owner, 2026-12-01: resolved.** Both. Every output box marks Lean's lines (from the first `<file>:<line>:<col>:` message to the line before the checker's verdict) with a rule at the left and mutes the checker's header and verdict, with a one-line key; and `{{output <key> lean}}` shows only Lean's lines, under "Lean says".
