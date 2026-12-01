-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ZeroAdd
`0 + n = n` for every natural number `n`, the equation `rfl` refused in lesson 07-01, proved by
induction on `n` from the definition of `+` alone. Every step carries its SAFE or CHOICE label for
Proof Theater (lesson 08-01). The library proves the same fact as `Nat.zero_add`.
-/
namespace ZeroAdd

/-- Zero on the left of `+`. `+` looks at the number on its right, so the proof takes that number
apart: `0`, then `k + 1`. -/
theorem zero_add' (n : Nat) : 0 + n = n := by
  induction n with -- @at z1 -- @safe
  | zero => rfl -- @at z2 -- @safe
  | succ k ih =>
    show 0 + k + 1 = k + 1 -- @at z3 -- @safe
    rw [ih] -- @at z4 -- @safe

end ZeroAdd
