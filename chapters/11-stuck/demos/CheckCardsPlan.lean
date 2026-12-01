-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CheckCardsPlan
The `#check` card for the one library fact lesson 11-04 adds: a product of two multiples is a
multiple of the product. Read the type aloud before you use the fact. Which two hypotheses does
it take, and what does it conclude?
-/
namespace CheckCardsPlan

/-- info: Nat.mul_dvd_mul {a b c d : Nat} : a ∣ b → c ∣ d → a * c ∣ b * d -/
#guard_msgs in
#check Nat.mul_dvd_mul

end CheckCardsPlan
