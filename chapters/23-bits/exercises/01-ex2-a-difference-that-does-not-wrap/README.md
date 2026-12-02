---
id: 23-01-ex2
tier: core
minutes: 8
lesson: 23-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A difference that does not wrap

A wallet stores a balance as a `UInt64` count of the smallest currency unit. A withdrawal of `b` from a balance `a` leaves `a - b`. Adding the withdrawal back should give the old balance. As natural numbers, read with `.toNat`, does it?

1. Prove `sub_add_toNat` (GAP `g1`): when the withdrawal fits in the balance, `h : b ≤ a`, the new balance plus the withdrawal is the old balance. Cross to `Nat` with `UInt64.toNat_sub_of_le`, which needs `h`, then finish with `omega`. Think about what `omega` needs to know about `a` and `b`, and in which type `h` is stated. The grader checks that your proof uses `UInt64.toNat_sub_of_le`, and refuses `grind` in this item.
2. Prove `sub_add_needs_le` (GAP `g2`): without the condition, the claim fails for some balance and withdrawal. Find a pair with `#eval` first, then give it as a pair of numerals and check the claim at those values with `decide`, as in lesson 06-04: `exact ⟨balance, withdrawal, by decide⟩`.
3. `sub_add_toNat_witness` is supplied: it applies `sub_add_toNat` to a balance of 100 and a withdrawal of 30.

Repo path: `chapters/23-bits/exercises/01-ex2-a-difference-that-does-not-wrap/SubBack.lean`

Done when: `./prove check 23-01-ex2` prints "goal met: pass".
