---
id: 34-02-ex3
tier: stretch
minutes: 15
lesson: 34-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Cubes and squares

Add the cubes `0 ^ 3 + 1 ^ 3 + … + n ^ 3`, then add the numbers `0 + 1 + … + n` and square the result. For `n = 3` both give 36. The claim, often credited to Nicomachus of Gerasa, is that the two agree for every `n`:

`sum_cubes (n : ℕ) : ∑ i ∈ Finset.range (n + 1), i ^ 3 = (∑ i ∈ Finset.range (n + 1), i) ^ 2`

This is the chapter's Stretch, off the clock. Try the induction first: the step needs a fact about the plain sum `0 + 1 + … + k` that the statement does not mention. State a helper yourself in the `helpers` region, or find one in Mathlib; either is fine. Write the sum as `(Finset.range n).sum f` if you state one; it is the same sum as `∑ i ∈ Finset.range n, f i` (34-02 shows the two forms side by side). The checker does not yet accept `^` in lines you write either: rewrite with `pow_succ` rather than stating a power in a `have`, and state your helper without a power (the plain sum needs none). Hints 1 to 3 in `HINTS.md` lay out the step if you get stuck.

`aesop`, `exact?`, `apply?` and `hint` are turned off.

File: `math/chapters/34-combinatorics/exercises/02-ex3-cubes-and-squares/Nicomachus.lean`

Done when: `./prove check 34-02-ex3` prints "goal met: pass".
