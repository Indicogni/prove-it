---
id: 32-04-ex1
tier: warm-up
minutes: 5
lesson: 32-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Turn it around

Two proofs from lesson 32-04 are worked for you at the top of the file: the ε squeeze, `le_zero_of_forall`, and the missing id, `not_in_range`. Each starts with `contrapose! h`. Read them, then adapt each one to a new statement.

1. `nonneg_of_forall` (GAP `g1`): a real number `x` with `-ε ≤ x` for every positive `ε` is at least `0`. Start as the ε squeeze does. Put the cursor after `contrapose! h` and read the new goal before you pick an `ε`: it must be positive, and it must leave room on both sides.
2. `in_image_of_forall` (GAP `g2`): if every id missing from the image `f '' s` (read "the image of s under f", two apostrophes) differs from `n`, then `n` is in the image. The goal is not a negation, and going forward you would have to decide whether `n` is in the image: that is where `contrapose!` earns its place (lesson 32-04's fold on its cost). Start as the missing id does, then read the new hypothesis and the new goal side by side: the goal asks for an id missing from the image that equals `n`.

Both GAPs must use `contrapose!`, because this item practises it. `aesop`, `exact?`, `apply?`, `hint` and `by_contra` are turned off; `by_contra` followed by `push Not` is a fine route on paper, but here write the `contrapose!` version.

The file is `math/chapters/32-sets-and-functions/exercises/04-ex1-turn-it-around/TurnItAround.lean`.

Done when: `./prove check 32-04-ex1` prints "goal met: pass".
