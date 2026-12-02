---
id: 34-02-ex2
tier: core
minutes: 10
lesson: 34-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Sums to

A loop that adds `f 0`, `f 1`, … into an accumulator has, after `n` rounds, a running total. You write the statement `SumsTo f g`: "for every `n`, `g n` is the running total `f 0 + f 1 + … + f (n - 1)`". Then you prove the locked theorems that test your statement.

**How a statement you write is graded.** Lean cannot compare your statement with the one the author had in mind, so the file tests it on examples whose answer is known. Each `holds_` theorem says your statement accepts a pair `f`, `g` that really is a function and its running total; each `kills_` theorem says it rejects a wrong pair. A statement that is always true cannot prove a `kills_` theorem, and one that is always false cannot prove a `holds_` theorem. A *family* theorem (`holds_const`, `kills_family`) tests a whole family at once, one pair for every `c`, so that a statement which only lists the right answers fails too. `at_zero` and `step` say what every running total must do; a statement that misses either fact cannot prove them.

1. Write `SumsTo` in GAP `s1`. Write the sum as `(Finset.range n).sum f`; it is the same sum as `∑ i ∈ Finset.range n, f i` (34-02 shows the two forms side by side).
2. `holds_ref`: the running total of `doubled` (`0, 2, 4, …`) is `pairsTotal`, which is `n * (n - 1)`. Fix `n` with `intro n`, then induction. In the step, `pairsTotal (k + 1)` contains `k + 1 - 1`, a `ℕ` subtraction: split `k` into `0` and `m + 1` with `cases`, and `Nat.add_sub_cancel` removes the `- 1`. `ring` then finishes.
3. `holds_const`: the running total of a constant `c` is `n * c`. No induction: a sum of `n` copies of `c` is `Finset.sum_const`, which leaves a size and a `•` (read "added that many times").
4. `kills_off_by_one` and `kills_family`: assume your statement, use it at a small `n` where the two sides differ, and let `omega` or `simp` find the clash. Which `n` gives an empty sum?
5. `at_zero` and `step`: rewrite each value of `g` back into a sum with your hypothesis (`rw [← h n]`), then use what you know about sums.

`aesop`, `exact?`, `apply?` and `hint` are turned off. Finding lemma names by other means, the lesson's `#check` cards and Mathlib's documentation, is part of the exercise.

File: `math/chapters/34-combinatorics/exercises/02-ex2-sums-to/RunningSums.lean`

Done when: `./prove check 34-02-ex2` prints "goal met: pass".
