<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 20-05-ex2m · model answer

`simp [triangle]` turns the loop over `List.range n` into a left fold, because its body ends in `pure (yield …)`. The fold lemma goes by induction on `n` with no generalizing: `List.range_succ` puts the new number `k` at the end of the list, `List.foldl_append` folds the old part first, so the accumulator of the old part is still 0 and `ih` applies to it as it stands; after `List.foldl_cons` and `List.foldl_nil` the goal says that twice the old fold plus twice `k + 1` is `(k + 1) * (k + 2)` in Lean's spelling, and `grind` closes it from `ih`, which gives twice the old fold. The chain is two rewrites. The theorem is Gauss's formula for every natural number `n`; it says nothing about the time the loop takes.
