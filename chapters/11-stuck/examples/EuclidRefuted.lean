-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EuclidRefuted
Lesson 11-02: "if `a` divides a product, it divides a factor", stated for every `a`, `b` and
`c`, and refuted with one triple. Which hypothesis would make the claim true?
-/
namespace EuclidRefuted

/-- Not every divisor of a product divides one of its factors. -/
theorem not_dvd_mul_split :
    ¬ ∀ a b c : Nat, a ∣ b * c → a ∣ b ∨ a ∣ c := by
  intro h -- @at s1
  have hBad := h 4 2 2 (by decide) -- @at s2
  exact absurd hBad (by decide) -- @at s3

end EuclidRefuted
