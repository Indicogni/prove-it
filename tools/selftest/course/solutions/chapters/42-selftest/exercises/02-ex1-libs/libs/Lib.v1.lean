-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Lib (variant 1)
Selftest course library for check 19: `double_eq` is a `simp` lemma.
-/
namespace Lib

def double (n : Nat) : Nat := n + n

@[simp] theorem double_eq (n : Nat) : double n = n + n := rfl

theorem double_le (n : Nat) : n ≤ double n := by
  unfold double
  omega

end Lib
