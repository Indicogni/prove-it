---
id: 12-01-ex2
tier: core
minutes: 8
lesson: 12-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Each value once

A report wants each value of a list once, in increasing order: the running input `sample`, `[3, 1, 2, 1]`, should give `sampleAnswer`, `[1, 2, 3]`. Before anyone writes the function, you write the statement it must meet.

1. Write `UniqueSortsTo xs ys`: "`ys` lists each value of `xs` once, in increasing order, and nothing else". Use `List.Pairwise` with a relation of your choice, and `∈` (read "is an element of", typed `\in`).
2. Prove the locked theorems about your statement. `holds_ref` and `holds_pair` say it accepts right answers. Each `kills_…` theorem says it rejects one wrong answer: the honest insertion sort's output `[1, 1, 2, 3]` (right for a sort, wrong for this report), an output with an extra value, the empty list, the right values in the wrong order, and an output that misses a value. `kills_single_empty` rejects the empty output for every one-element input, and `kills_drop` rejects, for every `n`, an output that keeps `n` and drops `n + 1`.

Write each membership clause with a quantifier bounded by a list, `∀ x ∈ xs, …`: `decide` can check that on a concrete list, and it cannot check `∀ x : Nat, …`, even after `unfold` (lesson 12-01, read the error). For a concrete list, `unfold UniqueSortsTo` and then `decide`; for the theorems about every `n`, `unfold UniqueSortsTo` and then `simp`. If a kill will not go through, your statement accepts that wrong answer: change the statement, not the kill.

File: `chapters/12-honest-statements/exercises/01-ex2-unique-values/UniqueValues.lean`

Done when: `./prove check 12-01-ex2` prints "goal met: pass".
