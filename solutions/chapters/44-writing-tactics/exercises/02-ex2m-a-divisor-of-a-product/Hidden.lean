-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace DvdMulElab.Hidden

-- @lesson 44-02
/-- Other variable names. -/
theorem dvd_mul_vars (m n : Nat) : m ∣ m * n :=
  dvd_mul% m n

-- @lesson 44-02
/-- Other numerals. -/
theorem five_dvd : 5 ∣ 5 * 12 :=
  dvd_mul% 5 12

-- @lesson 44-02
/-- Compound arguments: a sum divides its product with a successor. -/
theorem sum_dvd (a b : Nat) : (a + b) ∣ (a + b) * (b + 1) :=
  dvd_mul% (a + b) (b + 1)

-- @lesson 44-02
/-- The second factor is zero. -/
theorem dvd_mul_zero (k : Nat) : k ∣ k * 0 :=
  dvd_mul% k 0

end DvdMulElab.Hidden
