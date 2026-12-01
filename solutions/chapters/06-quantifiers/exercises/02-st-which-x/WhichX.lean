-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WhichX
Read-the-state item for lesson 06-02. `demos/ShadowedName.lean` states `∀ x : Nat, x > 5` under a
parameter `x` with `h : x > 5`, and stops at `exact h`. Here is what its author meant, written
with `≥` and with the bound variable renamed to `y`: every number at least `x` is at least 5.
-/
namespace WhichX

/-- If `x` is at least 5, every number `y` at least `x` is at least 5. -/
theorem above_five_renamed (x : Nat) (h : x ≥ 5) : ∀ y : Nat, y ≥ x → y ≥ 5 := by
  -- >>> GAP g1 (read-state): introduce y and its hypothesis, then chain the two bounds.
  intro y hy
  exact Nat.le_trans h hy
  -- <<< GAP g1

/-- Witness: `above_five_renamed` at `x = 7`, with one `decide` for its hypothesis. -/
theorem above_five_renamed_witness : ∀ y : Nat, y ≥ 7 → y ≥ 5 :=
  above_five_renamed 7 (by decide)

end WhichX
