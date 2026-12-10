-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GcdSimproc
Lean ships simprocs of its own. `Nat.reduceGcd` computes the greatest common divisor of two
numerals. Does `simp only` close `Nat.gcd 12 18 = 6` without it, and with it? Which axioms does
the theorem rest on?
-/
namespace GcdSimproc

-- No lemmas and no simprocs named.
/-- error: `simp` made no progress -/
#guard_msgs in
example : Nat.gcd 12 18 = 6 := by
  simp only []

-- The same goal, with Lean's gcd simproc named.
theorem gcd_12_18 : Nat.gcd 12 18 = 6 := by
  simp only [Nat.reduceGcd]

/-- info: 'GcdSimproc.gcd_12_18' depends on axioms: [propext] -/
#guard_msgs in
#print axioms gcd_12_18

end GcdSimproc
