---
id: 06-06-ex1
tier: warm-up
minutes: 5
lesson: 06-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# None means each fails

`P` stands for any property of natural numbers. "No number has `P`", `¬ ∃ n, P n`, and "each number fails `P`", `∀ n, ¬ P n`, say the same thing. This file proves both directions by hand.

1. Read the worked proof `each_fails`. The goal `∀ n, ¬ P n` is a function twice over, so `intro n hn` names a number and a proof of `P n`. Then `h`, a negation, is given the box `⟨n, hn⟩` and returns `False`.
2. Fill GAP g1 in `none_exists`. The goal is a negation of an `∃`: assume the box and open it in one step, then use `h` at the number you found.

The library already has this law, as `not_exists`, and `exact not_exists.mpr h` would close GAP g1. That line would pass the check and teach you nothing: the point of this warm-up is to see why the law needs no axiom, by writing the proof the library's lemma packs up. The check allows only the constructive axioms (`propext`, `Quot.sound`), so a proof that uses `Classical.choice` fails.

Each theorem has a witness at the end of the file: the theorem applied to the property "below zero", which no natural number has.

Repo path: `chapters/06-quantifiers/exercises/06-ex1-none-means-each-fails/NoneMeansEachFails.lean`

Done when: `./prove check 06-06-ex1` prints "goal met: pass".
