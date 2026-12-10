<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-41-02 The vocabulary check accepts a structurally recursive `learner_defs` body

Status: ruled 2026-12-09 (engine owner) (see the last section). Before: Not blocking: 41-02-ex2 works around it with `constructs_deny`. Recorded 2026-12-08 by the 41-02 lesson builder.

## Evidence

`41-02-ex2` (`chapters/41-under-the-hood/exercises/02-ex2-size-by-recursor/`) has `learner_defs = ["SizeRec.sizeR"]` and `vocabulary = ["SizeRec.Tree", "SizeRec.Tree.leaf", "SizeRec.Tree.node", "SizeRec.Tree.rec"]`. On a scratch copy, with the GAP `s1` filled by

```lean
  match t with
  | Tree.leaf => 1
  | Tree.node l r => sizeR l + sizeR r + 1
```

and without `constructs_deny`, `./prove --root <copy> check 41-02-ex2` printed "goal met: pass … vocabulary respected". The elaborated `sizeR` is `Tree.brecOn` applied to `sizeR.match_1`-style auxiliaries, none of which is in the vocabulary; chapter 40's `40-03-ex2` lists `Vec.brecOn` and `Vec.below` in its vocabulary, which suggests the walk was expected to see them.

## What the chapter does now

`41-02-ex2` sets `constructs_deny = ["match"]` with a `constructs_deny_reason`, and the learner walk shows "`match t with` (`match`) is not allowed in this exercise".

## Request

Say whether the vocabulary walk of a `learner_defs` body follows the structural-recursion compilation (`brecOn`, `below`, matchers) or the pre-definition with its recursive calls. If the second is intended, a line in `tools/ARCHITECTURE.md` would let builders plan for it; if not, the walk could report `Tree.brecOn` here.

## Engine owner resolution (Mastery fixes, 2026-12-09)

Ruled and documented (`tools/Grade/Vocabulary.lean`, module docstring; `tools/ARCHITECTURE.md`, "Mastery fixes"): the walk reads the compiled definition, not the pre-definition. Structural recursion is its `brecOn` and `below` terms, and a vocabulary entry that names a type (`SizeRec.Tree`) allows every constant under it, `Tree.brecOn` and `Tree.rec` included, which is why the `match` version passed. An item that asks for one eliminator denies the others (`constructs_deny = ["match"]`, as `41-02-ex2` does) or requires it with `names_used`. With `"match"` in the vocabulary, the definition's own matchers are not read either (this round).
