-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SuccAdd
Core exercise (math lens) 08-01-ex2m. `+` on `Nat` takes apart the number on its right, so a
successor on the right moves out by computation and a successor on the left does not. The
worked proof `zero_add'` is a model; prove the successor rule the same way, from the definition
of `+` alone.
-/
namespace SuccAdd

/-- Worked model: zero on the left, by induction on the number on the right. -/
theorem zero_add' (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    show 0 + k + 1 = k + 1
    rw [ih]

/-- A successor on the left of `+` moves outside, for every `m` and `n`. -/
theorem succ_add' (m n : Nat) : (m + 1) + n = (m + n) + 1 := by
  -- >>> GAP g1 (core): prove the rule by induction on `n`, the way `zero_add'` is proved.
  induction n with
  | zero => rfl
  | succ k ih =>
    show (m + 1 + k) + 1 = (m + k + 1) + 1
    rw [ih]
  -- <<< GAP g1

end SuccAdd
