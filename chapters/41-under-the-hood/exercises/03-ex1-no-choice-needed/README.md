---
id: 41-03-ex1
tier: warm-up
minutes: 6
lesson: 41-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# No choice needed

Three statements, each proved from a blank. This item admits only `propext` and `Quot.sound` in a footprint: a proof that reaches `Classical.choice`, directly or through a lemma, is refused, even though the editor shows no error.

1. `not_not_em`: excluded middle can never be refuted, `¬¬(p ∨ ¬p)`. Excluded middle itself needs choice (lesson 41-03); this weaker statement does not need any axiom.
2. `restate_or`: any property `P` of `a ∨ b` holds of `b ∨ a`. You know nothing about `P`, so make the two propositions equal first.
3. `refactor_add`: any property `P` of the function `fun n => n + 1` holds of `fun n => 1 + n`. Make the two functions equal first.

Before you run the check, write down which axiom each proof will need, and compare with `./prove axioms` afterwards.

File: `chapters/41-under-the-hood/exercises/03-ex1-no-choice-needed/NoChoice.lean`

Done when: `./prove check 41-03-ex1` prints "goal met: pass".
