<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-25-ai1 The vocabulary check names an auto-generated `match` auxiliary

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner). Not blocking: `25-ai1` passes its reference, and the hidden check added in fixer round 1 refuses the copy whatever the vocabulary check says. Recorded 2026-12-02 by the chapter 25 fixer.

## Evidence

In `chapters/25-refinement/ai/1-implemented-by-swap`, a learner who answers with a renamed copy of the slow recursive spec whose `match` has the spec's shape gets a vocabulary refusal that names `checksum.match_1`, a declaration Lean generates for the `match` and the learner never wrote. The message points at a name the learner cannot find in the file.

## What the chapter does now

The hidden fragment checks the real property (a loop that runs in constant stack on a long input) so the copy fails for the right reason; the vocabulary refusal still appears beside it.

## Request

In the vocabulary check (check 11), skip constants whose last component matches `match_<n>` (and the other auxiliaries Lean generates: `proof_<n>`, `_unary`, `eq_<n>`), or report them as "the `match` inside `<parent>`", naming the parent definition the learner wrote.

## Also affected: 25-05-ex2 (fixer round 2, 2026-12-02)

A learner's `match` on an `Option String` inside `Imp.compact` (for example `fun e => match e.2 with | some _ => true | none => false`) elaborates to the matcher Lean already generated for the supplied `reply`, and check 11 refused it: "`Imp.compact` uses `FixCompaction.reply.match_1`, a definition the exercise supplies that its vocabulary does not include". The learner wrote no reference to `reply`. **What the chapter does now:** `FixCompaction.reply.match_1` is listed in the item's `vocabulary` (with a comment naming this file); the same body then passes. **Restore step** when the request above lands: remove that entry from `chapters/25-refinement/exercises/05-ex2-fix-the-compaction/check.toml` and re-run the `match` body on a scratch copy.

## Engine owner resolution (branch fixes, 2026-12-02)

Resolved: check 11 follows a reused matcher (`checksum.match_1`, `reply.match_1`) as part of the learner definition that reaches it. Applied: the matcher entries were dropped from the vocabularies of 25-05-ex2 and 26-02-ex2; both pass `--reference`.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done. No engine item open.
