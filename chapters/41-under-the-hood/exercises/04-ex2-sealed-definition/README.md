---
id: 41-04-ex2
tier: core
minutes: 9
lesson: 41-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# An API over a sealed definition

A storage layer packs bits into 8-bit slots, rounding up: `slots bits` is `(bits + 7) / 8`. The author sealed the definition with `@[irreducible]` and published one equation, `slots_eq`, which says what `slots` computes. Callers are meant to use the equation, never the body, so the author may change the body later without breaking their proofs. `Sealed.lean` supplies both. You prove three facts a caller relies on, each from a blank proof.

1. `slots_zero` (GAP `g1`): no bits need no slots.
2. `slots_add_8` (GAP `g2`): eight more bits need exactly one more slot.
3. `slots_mono` (GAP `g3`): more bits never need fewer slots. The witness below applies it to 9 and 16 bits.

In this exercise `unfold` and `decide` are turned off, and your proofs may not name `slots` itself (as in `simp [slots]`): work through `slots_eq`. Before you write a proof, try `exact rfl` on `slots_zero` and read what Lean says.

File: `chapters/41-under-the-hood/exercises/04-ex2-sealed-definition/Sealed.lean`

Done when: `./prove check 41-04-ex2` prints "goal met: pass".
