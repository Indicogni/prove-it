-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PriceMap
Core item for lesson 07-04, code lens. A pricing step multiplies every price in a list by one,
on the left, and adds a zero discount in front: `0 + 1 * p`. Show that it leaves the list as it
was. The arithmetic sits inside the `fun` handed to `List.map`, so first prove an equation between
the two functions, then rewrite with it. Core `Nat` and `List Nat` only; the library facts are
those of 07-02.
-/
namespace PriceMap

/-- Multiplying every price by one, and adding a zero discount, changes no price. -/
theorem prices_unchanged (prices : List Nat) :
    prices.map (fun p => 0 + 1 * p) = prices.map (fun p => p) := by
  have hf : (fun p : Nat => 0 + 1 * p) = (fun p => p) := by
    -- >>> GAP g1 (core): prove the equation between the two functions.
    funext p
    rw [Nat.zero_add, Nat.one_mul]
    -- <<< GAP g1
  -- >>> GAP g2 (core): use hf on the goal.
  rw [hf]
  -- <<< GAP g2

end PriceMap
