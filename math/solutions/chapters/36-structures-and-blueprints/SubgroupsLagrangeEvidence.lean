-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.Coset.Card
import Mathlib.GroupTheory.SpecificGroups.Dihedral
import Mathlib.FieldTheory.Finite.Basic

/-!
# SubgroupsLagrangeEvidence
Maintainer evidence for the protected answers of 36-04-st and for the claims about the square and
the units modulo 10 in lesson 36-04's COMMIT feedback, REASON and EXPLAIN files. Not a learner
file. Paper `r k` is `r k`, paper `s k` is `sr k`, and `a * b` is "first `b`, then `a`". Checked
by `./prove check` with `SubgroupsLagrangeEvidence.check.toml`.
-/
namespace SubgroupsLagrangeEvidence

open DihedralGroup

/-! ## 36-04-st -/

/-- 3. `Nat.card` of the integers, a type with infinitely many elements, is `0`. -/
example : Nat.card ℤ = 0 := Nat.card_eq_zero_of_infinite

/-- 2. Mathlib's Lagrange is stated with `Nat.card` and needs no `Fintype` instance. -/
example {G : Type} [Group G] (H : Subgroup G) : Nat.card H ∣ Nat.card G :=
  Subgroup.card_subgroup_dvd_card H

/-! ## Commit a feedback -/

/-- {r0, r1, r2, s0} contains `r 0` and is not closed: `r 1 * r 2 = r 3`, outside it. -/
example : (r 1 * r 2 : DihedralGroup 4) = r 3 ∧ (r 3 : DihedralGroup 4) ≠ r 0 ∧
    (r 3 : DihedralGroup 4) ≠ r 1 ∧ (r 3 : DihedralGroup 4) ≠ r 2 ∧
    (r 3 : DihedralGroup 4) ≠ sr 0 := by decide

/-- Orders below 8: `r 2` and every flip square to `1`; `r 1` needs four quarter turns. -/
example : (r 2 : DihedralGroup 4) ^ 2 = 1 ∧ (∀ i : ZMod 4, (sr i : DihedralGroup 4) ^ 2 = 1) ∧
    (r 1 : DihedralGroup 4) ^ 4 = 1 ∧ (r 1 : DihedralGroup 4) ^ 2 ≠ 1 := by decide

/-- The rotations and {r0, r2, s0, s2} are closed under products: two subgroups with four
elements (inverses: rotations undo to rotations; each of r0, r2, s0, s2 is its own inverse). -/
example : ∀ i j : ZMod 4, ∃ k : ZMod 4, (r i * r j : DihedralGroup 4) = r k := by decide
example : ∀ a b : DihedralGroup 4,
    (a = r 0 ∨ a = r 2 ∨ a = sr 0 ∨ a = sr 2) → (b = r 0 ∨ b = r 2 ∨ b = sr 0 ∨ b = sr 2) →
    (a * b = r 0 ∨ a * b = r 2 ∨ a * b = sr 0 ∨ a * b = sr 2) := by decide
example : ∀ a : DihedralGroup 4, (a = r 0 ∨ a = r 2 ∨ a = sr 0 ∨ a = sr 2) → a * a = 1 := by
  decide

/-! ## The units modulo 10 (36-04-ex2's README and EXPLAIN) -/

/-- The residues with an inverse modulo 10 are 1, 3, 7 and 9. -/
example : ∀ a : ZMod 10, (∃ b : ZMod 10, a * b = 1) ↔ (a = 1 ∨ a = 3 ∨ a = 7 ∨ a = 9) := by
  decide

/-- 2 is not a unit modulo 10, and its fourth power is 6, not 1. -/
example : (2 : ZMod 10) ^ 4 = 6 := by decide

end SubgroupsLagrangeEvidence
