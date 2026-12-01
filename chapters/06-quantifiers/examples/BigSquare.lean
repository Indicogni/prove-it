-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BigSquare
The math half of lesson 06-04's two-handed pair, "a square above 100": a square number above
100, and divisibility, which on `Nat` is itself an `∃` (`a ∣ b` means "there is a `c` with
`b = a * c`"). The witness of a divisibility is the quotient. Core `Nat` only.
-/
namespace BigSquare

/-- Some square is above 100. Which number would you name? -/
theorem big_square : ∃ n : Nat, n * n > 100 := by
  exists 11 -- @at q1 -- @choice

#eval 11 * 11 -- @at sq11

/-- 3 divides 12. Read as an `∃`, what is the witness? -/
theorem three_divides_twelve : 3 ∣ 12 := ⟨4, by rfl⟩

/-- Every number divides each of its multiples. Here the witness is a variable. -/
theorem divides_multiple (a k : Nat) : a ∣ a * k := ⟨k, by rfl⟩

end BigSquare
