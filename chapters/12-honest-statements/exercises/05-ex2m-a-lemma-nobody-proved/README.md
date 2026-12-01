---
id: 12-05-ex2m
tier: core
minutes: 8
lesson: 12-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A lemma nobody proved

A number divisible by 2 and by 3 is divisible by 6. A teammate's notes state that lemma as a basic principle with `axiom`, and Lean accepts it without a proof:

```lean
axiom dvd_six_of_two_three' : ∀ n : Nat, 2 ∣ n → 3 ∣ n → 6 ∣ n
```

`∣` is read "divides" (typed `\mid`). The lemma is true. A proof that rests on it still proves nothing until someone proves the lemma.

1. Prove `six_of_two_three` in GAP `g1` without the axiom. `omega` reads `d ∣ e` when `d` is a numeral, so it can use `h2` and `h3`.
2. Prove `twelve` in GAP `g2`: every multiple of 12 is a multiple of 6.
3. Optional, to see the rung: put `exact dvd_six_of_two_three' n h2 h3` in `g1` instead, and run `./prove check 12-05-ex2m`. Count the theorems the axiom reaches, and note whether Lean warns. Then restore your proof.

The witness `six_of_two_three_witness` is supplied. It applies `six_of_two_three` at `n = 6`, where both hypotheses hold, so the check knows the theorem is about at least one real number.

File: `chapters/12-honest-statements/exercises/05-ex2m-a-lemma-nobody-proved/SixDivides.lean`

Done when: `./prove check 12-05-ex2m` prints "goal met: pass".
