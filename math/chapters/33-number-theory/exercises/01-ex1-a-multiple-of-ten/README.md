---
id: 33-01-ex1
tier: warm-up
minutes: 5
lesson: 33-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A multiple of ten

The file supplies a model, `three_dvd_of_six_dvd`: every multiple of six is a multiple of three. It is the multiple of six from lesson 33-01, proved in two lines: `obtain` takes the hypothesis `6 ∣ n` apart into a witness `c` and an equation `hc : n = 6 * c`, and `exact` hands back the pair for `3 ∣ n`, a new witness with a proof of its equation. Read it, then fill the two GAPs.

1. `five_dvd_of_ten_dvd` (GAP `g1`): every multiple of ten is a multiple of five. Copy the model, then check its witness before you keep it: the witness is what you multiply 5 by to get `10 * k`, and it depends on the two divisors. Does the model's witness still fit?
2. `dvd_mul_of_dvd'` (GAP `g2`): if `a` divides `b`, then `a` divides `b * c`. Same two moves, with letters for numbers. Write `b * c` as `a` times something, using the witness inside `h`.

`omega` is turned off for this item: it reads numeral divisors and would close the first statement without any witness. `exact?`, `apply?`, `hint` and `aesop` are turned off too, since each could find a library lemma in place of the witness. Library facts that skip the witness, like the lab's `Dvd.dvd.mul_left`, are turned off here as well. `ring` is allowed, and is what the model uses for the equation.

The last two theorems in the file are supplied. Each applies one of yours to concrete numbers, to show that its hypothesis can hold; they pass once your two proofs do.

The file is `math/chapters/33-number-theory/exercises/01-ex1-a-multiple-of-ten/MultipleOfTen.lean`.

Done when: `./prove check 33-01-ex1` prints "goal met: pass".
