-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace KernelDecide.Hidden

-- @lesson 10-02
/-- Another greatest common divisor. -/
theorem gcd_other : Nat.gcd 35 21 = 7 := by
  kdecide

-- @lesson 10-02
/-- Membership further down a list. -/
theorem mem_later : 7 ∈ [2, 3, 5, 7, 11] := by
  kdecide

-- @lesson 41-04
/-- A definition of the file, applied twice. -/
theorem double_twice : double (double 5) = 20 := by
  kdecide

-- @lesson 41-04
/-- A second definition of the file. -/
theorem size_three : size [4, 5, 6] = 3 := by
  kdecide

-- @lesson 10-02
/-- A conjunction of two decidable statements. -/
theorem both : 2 ≤ 3 ∧ Nat.gcd 8 12 = 4 := by
  kdecide

end KernelDecide.Hidden
