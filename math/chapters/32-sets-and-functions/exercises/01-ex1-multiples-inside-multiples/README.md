---
id: 32-01-ex1
tier: warm-up
minutes: 5
lesson: 32-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Multiples inside multiples

The file supplies a model, `four_sub_two`: every multiple of four is a multiple of two. It is the multiples of four from lesson 32-01, proved with `intro n hn` and one divisibility chain. Read it, then fill the two GAPs.

1. `six_sub_two` (GAP `g1`): every multiple of six is a multiple of two. Copy the model and change what has to change. The model chains through `2 ∣ 4`; this proof chains through a different divisor fact, with its own witness.
2. `fourteen_mem` (GAP `g2`): 14 is in the set of even numbers. Membership in `{n : ℕ | Even n}` is the predicate `Even 14`, and `Even 14` says that 14 is `r + r` for some `r`. Give the pair: the witness and the proof that the equation holds.

Other honest routes pass too. A witness's equation may be proved by `ring` in place of `rfl`, and `omega` can close `six_sub_two` once `have` restates the membership as `6 ∣ n`, as in the lesson's senior accounts, because `omega` reads divisibility by a numeral. The chain is the move this item practises, so try it first.

`decide`, `trivial` (which falls back on `decide`), `norm_cast` (which ends by trying `trivial`), `exact_mod_cast`, `simp`, `simp_all`, `aesop`, `norm_num`, `exact?`, `apply?` and `hint` are turned off for this item: each one would find the answer without the reading of membership this lesson teaches.

The file is `math/chapters/32-sets-and-functions/exercises/01-ex1-multiples-inside-multiples/MultiplesInside.lean`.

Done when: `./prove check 32-01-ex1` prints "goal met: pass".
