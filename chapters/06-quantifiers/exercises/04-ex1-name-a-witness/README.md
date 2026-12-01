---
id: 06-04-ex1
tier: warm-up
minutes: 5
lesson: 06-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Name a witness

1. Read the worked proof `square_49`: `exists` names the witness of an `∃`, and then checks the rest on its own.
2. Fill GAP `g1`: prove `seven_divides_91`. On `Nat`, `7 ∣ 91` means "there is a `c` with `91 = 7 * c`", so it is an `∃` in disguise. Which `c`?
3. Fill GAP `g2`: prove `big_member`. `∃ x ∈ [3, 8, 5], x > 6` means "there is an `x` with `x ∈ [3, 8, 5]` and `x > 6`". Name the member.

`decide` and `trivial` are turned off in this file. On these closed statements they would settle the goal without anyone naming a witness, and naming one is the point. `exists`, or a pair `⟨w, …⟩`, is the move to use.

When `big_member` passes, its axiom list includes `Classical.choice`. That comes from the library's procedure that checks membership in a list, not from your witness: `demos/MemberAxioms.lean` pins `'MemberAxioms.four_member' depends on axioms: [propext, Classical.choice, Quot.sound]` for `4 ∈ [1, 4, 9]` by `decide`, and no axiom at all for `9 > 5`.

The file is `chapters/06-quantifiers/exercises/04-ex1-name-a-witness/NameAWitness.lean`.

Done when: `./prove check 06-04-ex1` prints "goal met: pass".
