-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RewriteBehindFence
Read-the-state item for lesson 07-04. A fee function of two inputs, a base price and a fee,
returns `base + (0 + fee)`. A teammate named the first input and then tried `rw [Nat.zero_add]`,
and Lean refused (`demos/OneFenceLeft.lean`). Here you prove that the function is the plain sum.
-/
namespace RewriteBehindFence

/-- A zero added in front of the fee changes no total. -/
theorem fee_zero_add :
    (fun base : Nat => fun fee : Nat => base + (0 + fee)) = (fun base fee => base + fee) := by
  -- >>> GAP g1 (read-state): name what needs a name, then rewrite.
  funext base fee
  rw [Nat.zero_add]
  -- <<< GAP g1

end RewriteBehindFence
