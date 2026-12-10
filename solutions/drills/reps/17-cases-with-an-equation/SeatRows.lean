-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SeatRows
Rep 17: `cases h : e` on dependent data. A hall has `n + 1` rows of seats, numbered from 0 at the
front, and a row is a `Fin (n + 1)`: a number together with its proof of being below `n + 1`. Each
proof splits on a row's number `r.val`, and needs to keep the link between that number and the
row, because the bound travels with the row, not with the number.
-/
namespace SeatRows

/-- The name of row `r`: the front row is "front", every other row is "behind". -/
def rowName {n : Nat} (r : Fin (n + 1)) : String :=
  match r.val with
  | 0 => "front"
  | _ + 1 => "behind"

/-- A row other than the front row has a row right in front of it. -/
theorem ahead_exists {n : Nat} (r : Fin (n + 1)) (h : r.val ≠ 0) :
    ∃ a : Fin (n + 1), a.val + 1 = r.val := by
  -- >>> GAP g1 (rep): split on `r.val` with `cases hr : …`, keeping the equation.
  cases hr : r.val with
  | zero => exact absurd hr h
  | succ k =>
    have hb := r.isLt
    exact ⟨⟨k, by omega⟩, rfl⟩
  -- <<< GAP g1

/-- A row named "behind" has a row right in front of it. -/
theorem behind_has_ahead {n : Nat} (r : Fin (n + 1)) (h : rowName r = "behind") :
    ∃ a : Fin (n + 1), a.val + 1 = r.val := by
  -- >>> GAP g2 (rep): split on `r.val` with `cases hr : …`; the equation also makes `rowName` compute.
  cases hr : r.val with
  | zero =>
    unfold rowName at h
    rw [hr] at h
    exact absurd h (by decide)
  | succ k =>
    have hb := r.isLt
    exact ⟨⟨k, by omega⟩, rfl⟩
  -- <<< GAP g2

/-- `ahead_exists` applies to row 2 of a hall of four rows. -/
theorem ahead_exists_witness : ∃ a : Fin 4, a.val + 1 = 2 :=
  ahead_exists (n := 3) ⟨2, by decide⟩ (by decide)

/-- `behind_has_ahead` applies to the back row of a hall of four rows. -/
theorem behind_has_ahead_witness : ∃ a : Fin 4, a.val + 1 = 3 :=
  behind_has_ahead (n := 3) ⟨3, by decide⟩ rfl

end SeatRows
