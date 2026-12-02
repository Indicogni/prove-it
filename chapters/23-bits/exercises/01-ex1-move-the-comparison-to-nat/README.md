---
id: 23-01-ex1
tier: warm-up
minutes: 5
lesson: 23-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Move the comparison to Nat

A log reader holds two byte offsets, `a` and `b`, as `UInt64` words, and knows `h : a ≤ b`. The arithmetic it does next is about natural numbers, so it needs `a.toNat ≤ b.toNat`.

In lesson 23-01, `omega` failed on exactly this statement (`chapters/23-bits/demos/OmegaBlindToUInt.lean`): its report listed `a.toNat` and `b.toNat` as atoms, and nothing from `h`, because `h` compares two `UInt64` words and `omega` reads only facts about `Nat` and `Int`.

1. Prove `toNat_le_of_le`: fill the one GAP. Move `h` to `Nat` with the library fact `UInt64.le_iff_toNat_le` (its `#check` card is in `demos/ToNatCards.lean`), then close the goal. Write the crossing as `rw [UInt64.le_iff_toNat_le] at h`, or as the term `(UInt64.le_iff_toNat_le).1 h`. The grader checks that the lemma's name is written in your proof; it does not see the name in the dotted form `UInt64.le_iff_toNat_le.mp h`. `exact h` alone also compiles, and is refused for the reason the lesson's fold gives. `grind` is refused in this proof.
2. `toNat_le_of_le_witness` is supplied: it applies your theorem to the offsets 5 and 7, so the hypothesis can be met.

Repo path: `chapters/23-bits/exercises/01-ex1-move-the-comparison-to-nat/ToNatLe.lean`

Done when: `./prove check 23-01-ex1` prints "goal met: pass".
