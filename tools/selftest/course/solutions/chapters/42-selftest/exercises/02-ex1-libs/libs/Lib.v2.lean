-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Lib (variant 2)
Selftest course library for check 19: `double_eq` is no longer a `simp` lemma, and `double_le`
is renamed `le_double` with a deprecated alias.
-/
namespace Lib

def double (n : Nat) : Nat := n + n

theorem double_eq (n : Nat) : double n = n + n := rfl

theorem le_double (n : Nat) : n ≤ double n := by
  unfold double
  omega

@[deprecated le_double (since := "2026-12-01")]
theorem double_le (n : Nat) : n ≤ double n := le_double n

end Lib
