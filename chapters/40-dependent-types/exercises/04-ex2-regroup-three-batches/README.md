---
id: 40-04-ex2
tier: core
minutes: 11
lesson: 40-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Regroup three batches

Three batches of readings, `xs`, `ys` and `zs`, can be merged two ways: `xs` with `ys` first and then `zs`, or `xs` with the merge of `ys` and `zs`. The results hold the same readings in the same order, but Lean gives them the types `Vec α (k + (m + n))` and `Vec α (k + m + n)`, so `=` cannot compare them. `RegroupBatches.lean` states the fact in the first two ways of lesson 40-04, and you write the third. The helpers `cast_cons`, `cons_heq` and `toList_append` are supplied and proved. Each proof is yours, from a blank.

1. `append_assoc_cast` (GAP `g1`): the left-hand merge moved along `k + (m + n) = k + m + n` is the right-hand merge.
2. `append_assoc_heq` (GAP `g2`): the two merges are heterogeneously equal.
3. Write `SameReadings app` in region `s1`: the statement that a merge `app` gives the same readings, in the same order, in both groupings of any three batches, said in a type where the two sides agree. Then prove `append_assoc_toList : SameReadings Vec.append` (GAP `g3`), and `kills_appendBump`: an earlier merge, `appendBump`, which adds a calibration offset of 1 to every reading of the first batch, does not satisfy your statement. Nobody grades your statement by reading it: the grader refutes it on `appendBump` and applies it at every three batches of readings.

When you are done, compare the three proofs. Which statement would you rather use in a later proof, and why?

The file is `chapters/40-dependent-types/exercises/04-ex2-regroup-three-batches/RegroupBatches.lean`.

Done when: `./prove check 40-04-ex2` prints "goal met: pass".
