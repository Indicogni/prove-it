-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvenCount
How many even numbers lie between 0 and `n`, both ends included? `evensUpTo` counts them one
number at a time, so its recursive case has an `if`; `n / 2 + 1` is a closed form. Is the closed
form right for every `n`, and what does the proof do with the `if`?
-/
namespace EvenCount

/-- The spec: count the even numbers among `0, 1, …, n`, one number at a time. -/
def evensUpTo : Nat → Nat
  | 0 => 1
  | n + 1 => (if (n + 1) % 2 = 0 then 1 else 0) + evensUpTo n

#eval evensUpTo 10 -- @at ten

#guard (List.range 50).all (fun n => evensUpTo n == n / 2 + 1)

/-- The count against the closed form, for every `n`. In the step, the `if` asks whether `n + 1`
is even: what does each case know? -/
theorem evensUpTo_eq (n : Nat) : evensUpTo n = n / 2 + 1 := by
  induction n -- @at e1
  next => rfl -- @at e2
  next n ih =>
    rw [evensUpTo, ih] -- @at e3
    split -- @at e4
    · omega -- @at e5
    · omega -- @at e6

end EvenCount
