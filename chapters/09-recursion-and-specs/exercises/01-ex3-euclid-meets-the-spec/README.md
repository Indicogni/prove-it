---
id: 09-01-ex3
tier: stretch
minutes: 20
lesson: 09-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Euclid meets the spec

Euclid's algorithm finds a gcd by replacing the pair `(a, b)` with `(b, a % b)` until the second number is `0`; then the first number is the answer. The file defines it as `euclid`. Its last two lines, `termination_by b` and `decreasing_by …`, tell Lean why the recursion stops, with the supplied lemma `rem_lt`; lesson 09-03 explains them, and you do not need to touch or understand them here. The spec is `IsGcd` from the lesson.

Prove `euclid_isGcd`: for every pair, whatever `euclid` returns meets `IsGcd`.

1. `rfl` cannot unfold `euclid`, so follow its two cases with `fun_induction euclid a b with` (lesson 08-05). Read both cases before you write anything.
2. In the case `b = 0`, the answer is `a`. Which number divides which?
3. In the other case, the hypothesis says that the answer is a gcd of `b` and `a % b`. You need it to be a gcd of `a` and `b`: a number that divides `b` divides `a % b` exactly when it divides `a`. Hint 3 names the library fact.

This is the chapter's Stretch: off the clock, and it counts toward mastery.

The file is `chapters/09-recursion-and-specs/exercises/01-ex3-euclid-meets-the-spec/EuclidSpec.lean`.

Done when: `./prove check 09-01-ex3` prints "goal met: pass".
