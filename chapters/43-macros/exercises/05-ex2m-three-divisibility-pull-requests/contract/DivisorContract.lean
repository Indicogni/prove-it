-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorContract
The contract of 43-05-ex2m's first pull request: the three entries of the factor table for 91,
stated with the library's own `∣` on `Nat`. The proofs are left as `sorry` on purpose: a contract
fixes statements, not proofs. One entry is deliberately wrong: find it.
-/
namespace DivisorContract

/-- 7 divides 91. -/
theorem seven_dvd : 7 ∣ 91 := by
  sorry

/-- 13 divides 91. -/
theorem thirteen_dvd : 13 ∣ 91 := by
  sorry

/-- 11 divides 91. -/
theorem eleven_dvd : 11 ∣ 91 := by
  sorry

end DivisorContract
