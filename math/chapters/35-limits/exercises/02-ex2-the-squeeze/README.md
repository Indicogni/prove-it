---
id: 35-02-ex2
tier: core
minutes: 12
lesson: 35-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The squeeze

The squeeze needs `b n` between `a n` and `c n` only from some index on, not at every index. You write that statement, then prove the squeeze with it.

1. In GAP `s1`, write `EventuallyBetween b a c`, read "`b` is eventually between `a` and `c`": from some index on, `a n ≤ b n` and `b n ≤ c n`.
2. Prove the five theorems below it. They test your statement the way a counterexample tests a conjecture: `holds_…` says it accepts a triple that really is eventually between, and `kills_…` says it rejects one that is not. A statement that says something else makes one of them false.
3. Prove `tendsTo_squeeze`: if `b` is eventually between `a` and `c`, and both tend to `L`, then `b` tends to `L`.

The theorem at the end of the file, `tendsTo_squeeze_witness`, is supplied. It applies your squeeze to half the reciprocal sequence, which shows that the hypotheses can all hold together. The grader calls this the *witness check*; it is a different use of the word from the witness of an `∃`.

In your own proof lines write `abs x` for the absolute value; Lean prints it back as `|x|`. The grader refuses `Filter.Tendsto`, its squeeze lemmas and the best-known lemmas of Mathlib's limit library here; it cannot catch every lemma, so do the squeeze by hand. A theorem can cite only what is above it in the file, so a lemma you want early goes in the `helpers` region.

The file is `math/chapters/35-limits/exercises/02-ex2-the-squeeze/Squeeze.lean`.

Done when: `./prove check 35-02-ex2` prints "goal met: pass".
