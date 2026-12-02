-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.Coset.Card
import Mathlib.GroupTheory.OrderOfElement
import Mathlib.GroupTheory.SpecificGroups.Dihedral

/-!
# CONTRACT
The blueprint a team handed to an assistant for AI item 36-ai1. The paper result: in a finite
group, every element raised to the size of the group gives the identity. The paper proof has two
steps, and each is a node of the blueprint with `sorry` as its proof; the main theorem uses both.
The assistant fills the proofs. It may not change a statement.
-/
namespace OrderContract

/-- Lagrange's theorem for the subgroup an element generates: its size divides the size of the
group. -/
theorem card_zpowers_dvd {G : Type} [Group G] [Finite G] (g : G) :
    Nat.card (Subgroup.zpowers g) ∣ Nat.card G := sorry

/-- An element raised to the size of the subgroup it generates gives the identity. -/
theorem pow_card_zpowers {G : Type} [Group G] [Finite G] (g : G) :
    g ^ Nat.card (Subgroup.zpowers g) = 1 := sorry

/-- The main theorem: every element raised to the size of the group gives the identity. -/
theorem pow_card_eq_one_of_finite {G : Type} [Group G] [Finite G] (g : G) :
    g ^ Nat.card G = 1 := sorry

end OrderContract
