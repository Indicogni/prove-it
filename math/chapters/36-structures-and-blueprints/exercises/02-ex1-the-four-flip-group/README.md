---
id: 36-02-ex1
tier: warm-up
minutes: 7
lesson: 36-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The four-flip group

Four of the square's eight symmetries make a group on their own: doing nothing (`e`), the flip across the horizontal axis (`h`), the flip across the vertical axis (`v`) and the half turn (`r`). Mathematicians call it the Klein four-group. Every move undoes itself, and any two different moves other than `e` give the third one.

The file is `math/chapters/36-structures-and-blueprints/exercises/02-ex1-the-four-flip-group/KleinGroup.lean`. It supplies the type `Klein`, its multiplication table `Klein.mul` and its inverse `Klein.inv`.

1. Prove the four laws `klein_mul_assoc`, `klein_one_mul`, `klein_mul_one` and `klein_inv_mul_cancel` (GAPs `g1` to `g4`). There are only four moves, so checking every case is a proof.
2. Read the supplied `instance : Group Klein`. It hands your four proofs to Mathlib. From here on, `*`, `1` and `⁻¹` on `Klein` are Mathlib's.
3. Prove `klein_sq` (GAP `g5`): every move, done twice, gives `1`.
4. Prove `klein_identity` (GAP `g6`) with the tactic this lesson introduces for groups. The grader checks that your proof uses it.
5. Prove `square_diff` (GAP `g7`): in every ring, `(a + b) * (a - b) = a * a - a * b + b * a - b * b`. Multiplication in a ring need not commute, so `a * b` and `b * a` stay two terms. Use the tactic this lesson introduces for rings; the grader checks that your proof uses it.

Done when: `./prove check 36-02-ex1` prints "goal met: pass".
