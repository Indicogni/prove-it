-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# UnitChains
Rep 04: `calc` chains. A conversion between units, and a size check, each written as a chain of
steps with one reason per link. `omega` is switched off for this rep, so every link needs its own
reason: a hypothesis, a rewrite, or `rfl`.
-/
namespace UnitChains

/-- A distance of `km` kilometres is `km * 100000` centimetres. -/
theorem cm_of_km (km m : Nat) (hm : m = km * 1000) : m * 100 = km * 100000 := by
  -- >>> GAP g1 (rep): a `calc` with three links: substitute `m`, regroup, multiply out.
  calc m * 100 = km * 1000 * 100 := by rw [hm]
    _ = km * (1000 * 100) := by rw [Nat.mul_assoc]
    _ = km * 100000 := by rfl
  -- <<< GAP g1

/-- A box no wider than the tray, on a tray narrower than the gap, fits a gap of at most 60. -/
theorem fits_on_shelf (box tray gap : Nat) (h1 : box ≤ tray) (h2 : tray < gap) (h3 : gap ≤ 60) :
    box < 60 := by
  -- >>> GAP g2 (rep): a `calc` that mixes `≤` and `<`, one hypothesis per link.
  calc box ≤ tray := h1
    _ < gap := h2
    _ ≤ 60 := h3
  -- <<< GAP g2

/-- `cm_of_km` applies to 3 km. -/
theorem cm_of_km_witness : 3000 * 100 = 3 * 100000 := cm_of_km 3 3000 rfl

/-- `fits_on_shelf` applies to a box of 20 on a tray of 30 under a gap of 40. -/
theorem fits_on_shelf_witness : 20 < 60 :=
  fits_on_shelf 20 30 40 (by decide) (by decide) (by decide)

end UnitChains
