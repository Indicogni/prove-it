<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 20-03-ex1 · maintainer notes

- g1: `exact?` fails on the folded goal `(bumpBucket hist i).size = hist.size` (the same reason as 11-03's `nextSlot`); after `unfold bumpBucket` it prints `exact Array.size_modify`. `exact Array.size_modify` also closes the folded goal directly (term check up to definitional unfolding).
- g2: after `unfold addBucket`, `exact Array.size_push 0`.
- `simp [bumpBucket]` and `simp [addBucket]` close both goals (the size lemmas are simp lemmas), hence the deny list. `rfl` fails on both goals (not definitional at default transparency), `omega` treats both sizes as atoms, and `decide` refuses the free variables (`examples/BucketSizes.lean`, the 20-03 Tactic Predictor).
- Policy: `Array.size_modify` and `Array.size_push` have no construct rows yet (DECISIONS/open-20-requests.md §3), so `search = true`.
