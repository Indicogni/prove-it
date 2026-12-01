---
id: 02-01-ex2m
tier: core
minutes: 8
lesson: 02-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Multiply and compare fractions

The file stores a fraction as a structure `Frac` with two natural-number fields, `num` and `den`, as in the fraction example of lesson 02-01, and supplies `half` (`⟨1, 2⟩`) and `third` (`⟨1, 3⟩`). You write two operations. You write function bodies, not proofs.

1. In GAP g1, write `Frac.mul`, the product of two fractions as on paper: a/b times c/d is (a ⋅ c)/(b ⋅ d). Build the result with the anonymous constructor `⟨numerator, denominator⟩` (typed `\<` and `\>`), and read the parts of the inputs with `f.num`, `f.den`, `g.num` and `g.den`. In Lean, `*` multiplies.
2. In GAP g2, write `Frac.le`, which answers whether `f` is at most `g` as numbers. For positive denominators, a/b ≤ c/d exactly when a ⋅ d ≤ c ⋅ b: multiply both sides by b ⋅ d. `≤` is read "is at most" and typed `\le`; a comparison of two numbers written where a `Bool` is expected gives `true` or `false`.
3. Delete each `-- GAP` marker when you replace its `sorry`. Leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks evaluate `Frac.mul` on one half times one third and on two thirds times four fifths, and compare the numerator and the denominator of each result with the paper answer. They evaluate `Frac.le` on one third against one half (both ways round) and on one half against two quarters (both ways round: equal numbers are each at most the other). All denominators in the checks are positive.

Repo path: `chapters/02-data-you-define/exercises/01-ex2m-multiply-and-compare-fractions/FracOps.lean`

Done when: `./prove check 02-01-ex2m` prints "goal met: pass".
