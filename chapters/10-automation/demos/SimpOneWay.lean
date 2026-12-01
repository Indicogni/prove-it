-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpOneWay
The fix for lesson 10-01's loop (`SimpLoop.lean`): keep one direction only. With `double_eq` in
the simp set and its reverse left untagged, `simp` rewrites `double` away, stops, and `omega`
finishes the arithmetic it leaves. The reverse equation is still a theorem you can use by name.
-/
namespace SimpOneWay

/-- Twice `n`, written as an addition. -/
def double (n : Nat) : Nat := n + n

@[simp] theorem double_eq (n : Nat) : double n = 2 * n := by
  unfold double
  omega

theorem two_mul_eq (n : Nat) : 2 * n = double n := by
  unfold double
  omega

theorem double_add (a b : Nat) : double (a + b) = double a + double b := by
  simp -- @at s1
  omega -- @at s2

end SimpOneWay
