-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SomeLacks
Read-the-state item 06-06-st. `P` is any property of natural numbers. If not every number has
`P`, then some number lacks it. `demos/ExfalsoOnNotForall.lean` starts this proof with
`exfalso` and gets stuck; here you prove the same statement.
-/
namespace SomeLacks

/-- Not every number has `P`, so some number lacks `P`. -/
theorem some_lacks (P : Nat → Prop) (h : ¬ ∀ n, P n) : ∃ n, ¬ P n := by
  -- >>> GAP g1 (read-state): get a number that lacks P out of h; no exfalso, and keep the negated goal if you switch to False.
  apply Classical.byContradiction
  intro hne
  apply h
  intro n
  apply Classical.byContradiction
  intro hpn
  exact hne ⟨n, hpn⟩
  -- <<< GAP g1

/-- Witness: `some_lacks` at the property "below 5". Not every number is below 5, because 5 is
not; the hypothesis is proved from `Nat.lt_irrefl 5`. -/
theorem some_lacks_witness : ∃ n : Nat, ¬ n < 5 :=
  some_lacks (fun n => n < 5) (fun hall => Nat.lt_irrefl 5 (hall 5))

end SomeLacks
