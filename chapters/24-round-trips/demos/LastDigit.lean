-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LastDigit
Lesson 24-02's math example. Put a digit `d` in the ones place in front of a number `q`, then
read the ones digit back off: do you get `d` and `q` again? And when two decimal numerals are
written next to each other with nothing between them, can you still tell where one ends?
-/
namespace LastDigit

/-- Put the digit `d` in the ones place, after the digits of `q`. -/
def pushDigit (d q : Nat) : Nat := 10 * q + d

/-- Read the ones digit, and the number the other digits make. -/
def popDigit (n : Nat) : Nat × Nat := (n % 10, n / 10)

theorem popDigit_pushDigit (d q : Nat) (h : d < 10) : popDigit (pushDigit d q) = (d, q) := by
  unfold popDigit pushDigit
  have h1 : (10 * q + d) % 10 = d := by omega
  have h2 : (10 * q + d) / 10 = q := by omega
  rw [h1, h2]

#eval popDigit (pushDigit 7 25) -- @at pop257

#eval popDigit (pushDigit 12 25) -- @at popTwelve

#eval toString 12 ++ toString 3 -- @at concatTwelveThree

#eval toString 1 ++ toString 23 -- @at concatOneTwentyThree

end LastDigit
