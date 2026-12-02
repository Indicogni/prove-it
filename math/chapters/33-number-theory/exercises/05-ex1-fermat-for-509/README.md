---
id: 33-05-ex1
tier: warm-up
minutes: 5
lesson: 33-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Fermat for 509

The file supplies a model, `pow_58_eq_one`: Fermat's little theorem for the prime 59, proved in two lines. The first line, `have : Fact (Nat.Prime 59) := ⟨by norm_num⟩`, puts an instance saying 59 is prime into the context; `by norm_num` proves `Nat.Prime 59`, and the brackets `⟨…⟩` wrap that proof as a `Fact`. The second line applies the library's lemma `ZMod.pow_card_sub_one_eq_one`, which finds the instance by itself. Lesson 33-05 shows both cards. Read the model, then fill the two GAPs for 509, the other prime of the toy key.

1. `pow_508_eq_one` (GAP `g1`): every nonzero `a` in `ZMod 509` has `a ^ 508 = 1`. Copy the model and change what has to change.
2. `pow_509_eq_self` (GAP `g2`): every `x` in `ZMod 509`, `0` included, has `x ^ 509 = x`. Use the same instance and the library's second form, `ZMod.pow_card`.

Delete the `have` line from your answer to `g1` once and run the check: the error is the one lesson 33-05 reads, and it does not claim that 509 is composite.

The last theorem in the file is supplied. It applies `pow_508_eq_one` at `2`, which is not `0` in `ZMod 509`, to show that the hypothesis `ha` can hold; it passes once your proofs do.

The file is `math/chapters/33-number-theory/exercises/05-ex1-fermat-for-509/FermatFor509.lean`.

Done when: `./prove check 33-05-ex1` prints "goal met: pass".
