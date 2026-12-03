---
id: 30-03-ex3
tier: stretch
minutes: 10
lesson: 30-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The lemma next door

You have the card of `mul_neg_iff`: a product of two real numbers is below 0 exactly when the factors have strictly opposite signs. The goal in this file is the `≤` version, "at most 0", with its two cases written in an order of its own. Mathlib states the `≤` version too, a few lines from the `<` one. Find it by reading, not by searching.

1. In a scratch file of your own under `math/my-proofs/` (run `./prove my-proofs init --math` once to create it; the exercise file must stay as supplied outside its GAP), write `import Mathlib` and `#check mul_neg_iff`, and read the card. Then go to definition on the name `mul_neg_iff` (rung 1 of lesson 11-03): the editor opens the Mathlib file that proves it.
2. Read the lemmas around it. Find the one whose conclusion has `a * b ≤ 0` on the left, and `#check` its name in your scratch file. You can also find it on the Mathlib documentation site, from a fragment of its name; lesson 30-03 shows both routes.
3. Compare its card with the goal of `prod_nonpos_iff`, case by case. They say the same thing; are they written the same way?
4. Restate the goal so that the neighbour fits it as written, then apply it. `or_comm`, whose card is in `math/chapters/30-meeting-mathlib/demos/NeighbourCards.lean`, is an iff you can rewrite with: it swaps the two sides of an `∨`.

The check asks for the neighbour by name. The search tactics, `simp` in all its forms (`simpa` too), `omega`, `decide` and `grind` are refused in the check; you may run `exact?` while you work, but on the goal as written it finds nothing (the same demo pins the failure). The theorem has no hypotheses, so the item has no witness.

The file is `math/chapters/30-meeting-mathlib/exercises/03-ex3-the-lemma-next-door/NextDoor.lean`.

Done when: `./prove check 30-03-ex3` prints "goal met: pass".
