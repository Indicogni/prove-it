<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-04-04 The gate-leak lint matches statements whose printed type wraps

Status: resolved 2026-12-01 by the engine owner (below). Recorded 2026-11-30 by the 04-04 lesson builder. Not blocking: the chapter uses the documented exception marker meanwhile.

## Evidence

`./prove dev facts --only 04` reported:

```text
problem: chapters/04-the-proof-state/examples/PayoutRelease.lean:15: `PayoutRelease.release_ok` proves the statement of gate theorem `ReleasePipeline.merge_term` (chapters/04-the-proof-state/gate/ReleasePipeline.lean), up to names and the order of hypotheses; …
```

(also for `release_ok_backward`, `release_ok_suffices`, and the 04-05 builder's `TermBehindScript.release_ok_script`). The two statements differ: `release_ok` is `(A → B) → (B → C) → (C → B → D) → A → D`; `merge_term` is `(T → R → M) → T → R → S → M ∧ S`.

Cause, checked with `lake env lean` on a scratch file that imports `Prove.Dev.Facts`: `statementKey` gives the same degenerate key for both printed types,

```text
#eval statementKey "∀ (feeCapped feeFits sumsMatch releaseOk : Prop),\n  (feeCapped → feeFits) → …"
"               Prop), Prop), Prop), Prop), |  ⊢ "
#eval statementKey "∀ (testsPass reviewed signed canMerge : Prop),\n  (testsPass → reviewed → canMerge) → …"
"               Prop), Prop), Prop), Prop), |  ⊢ "
```

The worker's pretty-printed type breaks the line after the binder group (`,\n  `), so `leadingBinders` does not find `", "` at the top level, the binder group is parsed as words, and the body is empty. Any theorem with four `Prop` binders whose type wraps then matches any gate theorem of the same kind.

## What the chapter does now

Each of the three theorems in `chapters/04-the-proof-state/examples/PayoutRelease.lean` carries `-- @gate-leak-ok reason=no gate statement has this shape (…)` on the line above. The builder compared the statement by hand with every locked theorem of `gate/ReleasePipeline.lean` and `gate/twin/DivisorFacts.lean`: none has three rules, one fact and an atom as conclusion.

## Request

Normalise whitespace (collapse `\n` and runs of spaces to one space) before `leadingBinders` and `splitTop`, or compare the elaborated `Expr`s; then the three markers can go. A selftest row with a wrapped type would keep it fixed.

## Round 1 fixer (2026-11-30)

Two more theorems hit the same degenerate key and carry `-- @gate-leak-ok` with the same reason: `CommentRule.may_publish` (`chapters/04-the-proof-state/examples/CommentRule.lean`, a rule with three conditions and three facts; reported as matching `ReleasePipeline.merge_term`, whose conclusion is a conjunction) and `PrintProofs.release_ok_script` (`chapters/04-the-proof-state/demos/PrintProofs.lean`). Compared by hand with every locked gate and twin theorem: neither matches. Remove the markers when the engine fix lands.

## Resolution (engine owner, 2026-12-01)

Resolved: `statementKey` (`tools/Prove/Dev/Facts.lean`) collapses every run of whitespace to one space before splitting binders and premises, so a wrapped `→` splits like an unwrapped one (two `#guard`s pin it). The `-- @gate-leak-ok` markers added for this false match can be removed; run `./prove dev facts --only 04 --check` after removing them.
