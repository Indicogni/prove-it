-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EuclidBoxed
Lesson 11-02: a claim about divisibility, checked by `decide` for every `a`, `b` and `c` below
5. If `a` divides a product, must it divide one of the factors?
-/
namespace EuclidBoxed

/-- If `a` divides `b * c`, then `a` divides `b` or `a` divides `c`: checked below 5. -/
theorem dvd_mul_split_below :
    ∀ a < 5, ∀ b < 5, ∀ c < 5, a ∣ b * c → a ∣ b ∨ a ∣ c := by
  decide

end EuclidBoxed
