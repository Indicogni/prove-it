---
id: 31-01-ex2
tier: core
minutes: 8
lesson: 31-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Prove or refute, by type

Three claims about every natural number, each followed by its negation (`¬`, read "not"). Exactly one statement of each pair is true. For each pair, decide which one, prove it, and leave the other slot exactly as shipped, with its `sorry -- GAP` line. This is the prove-or-refute workflow of lesson 06-06, now with numbers of different types.

1. `mid_le_hi`: when `lo ≤ hi`, the binary-search midpoint `mid lo hi` (supplied) never lands above `hi`. Try a few pairs by hand first.
2. `mid_lt_hi`: when `lo ≤ hi`, the midpoint always lands strictly below `hi`. Try the same pairs.
3. `half_back`: halve a natural number in ℕ, cast the result to ℤ, double it, and you get the number back. Try an even number and an odd one.

None of these statements is closed: each starts with `∀` (read "for all") over every natural number, so no tactic can settle it by evaluating it. To refute one, assume it (`intro h`), apply it to numbers of your choice, and show that the result is false for them; `absurd` turns a proof of a fact and a proof of its negation into any goal. To prove one, introduce the numbers and the hypothesis, unfold `mid` where it appears, and hand the arithmetic to the tactic from lesson 07-05 that knows how `-` and `/` behave on natural numbers.

If you fill both slots of a pair, the check names the false one and asks you to restore its GAP marker.

The file is `math/chapters/31-numbers-and-casts/exercises/01-ex2-prove-or-refute-by-type/PickTheType.lean`.

Done when: `./prove check 31-01-ex2` prints "goal met: pass".
