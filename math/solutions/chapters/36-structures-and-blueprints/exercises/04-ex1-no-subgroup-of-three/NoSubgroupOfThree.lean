-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.Coset.Card
import Mathlib.GroupTheory.SpecificGroups.Dihedral

/-!
# NoSubgroupOfThree
Warm-up for lesson 36-04. The square has eight symmetries, Mathlib's `DihedralGroup 4`. Can some
subgroup of it have exactly three elements? You do not get to list the subgroups: the statement
is about an arbitrary one.
-/
namespace NoSubgroupOfThree

/-- No subgroup of the square's symmetries has exactly three elements. -/
theorem no_subgroup_of_three (H : Subgroup (DihedralGroup 4)) : Nat.card H ≠ 3 := by
  -- >>> GAP g1 (warm-up): suppose the size is 3, and reach a contradiction with Lagrange.
  intro h3
  have h := Subgroup.card_subgroup_dvd_card H
  rw [h3, DihedralGroup.nat_card] at h
  omega
  -- <<< GAP g1

end NoSubgroupOfThree
