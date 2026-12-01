-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OddMultipleOfFour
A lemma about numbers that are multiples of 4 and leave remainder 1 when divided by 2. It builds.
Which numbers is it about?
-/
namespace OddMultipleOfFour

theorem odd_multiple_of_four (n : Nat) (h4 : 4 ∣ n) (hOdd : n % 2 = 1) : n = 7 := by
  omega

end OddMultipleOfFour
