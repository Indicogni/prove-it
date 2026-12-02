---
id: 35-03-ex2
tier: core
minutes: 12
lesson: 35-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Bound the head too

A sequence with a limit is bounded. You write what "bounded" means, then prove it.

1. In GAP `s1`, write `Bounded a`, read "`a` is bounded": one number `C` is at least `abs (a n)`, the size of every term.
2. Prove the four theorems below it. They test your statement the way a counterexample tests a conjecture: `holds_…` says it accepts a sequence that really is bounded, and `kills_…` says it rejects one that is not. A statement that says something else makes one of them false.
3. Prove `bounded_of_tendsTo`: a sequence with a limit is bounded. `prefix_bounded`, supplied with its proof, bounds the finitely many terms before any index `N`.
4. Prove `bounds_every_term`: a bounded sequence has one bound for the size of every term, at every index. Whichever of the two theorems your statement makes harder, the first terms get their bound somewhere.

The two theorems at the end of the file, `bounded_of_tendsTo_witness` and `bounds_every_term_witness`, are supplied. Each applies one of your theorems to a constant sequence, which shows that its hypothesis can hold. The grader calls this the *witness check*; it is a different use of the word from the witness of an `∃`.

In your own proof lines write `abs x` for the absolute value; Lean prints it back as `|x|`. The grader refuses `Filter.Tendsto`, `BddAbove` and the best-known lemmas of Mathlib's limit and boundedness library here; bound the terms by hand. A theorem can cite only what is above it in the file, so a lemma you want early goes in the `helpers` region.

The file is `math/chapters/35-limits/exercises/03-ex2-bound-the-head-too/BoundTheHead.lean`.

Done when: `./prove check 35-03-ex2` prints "goal met: pass".
