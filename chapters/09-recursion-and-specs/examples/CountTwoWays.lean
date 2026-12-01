-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CountTwoWays
How many entries of a log pass a test, counted two ways: `countIf` reads off the meaning, one
element at a time, and `countLoop` keeps a running count in an accumulator `acc`. Both have an
`if` in their recursive case. After the induction hypothesis is used, how does the proof deal
with the two `if`s?
-/
namespace CountTwoWays

/-- The spec: how many elements of `xs` pass the test `p`. -/
def countIf (p : Nat → Bool) : List Nat → Nat
  | [] => 0
  | x :: xs => (if p x then 1 else 0) + countIf p xs

/-- The implementation: the same count with an accumulator `acc`, one element at a time. -/
def countLoop (p : Nat → Bool) : List Nat → Nat → Nat
  | [], acc => acc
  | x :: xs, acc => countLoop p xs (if p x then acc + 1 else acc)

/-- Status codes from a web server's log; a code of 500 or more is a server error. -/
def statusLog : List Nat := [200, 404, 500, 200, 503, 301, 502]

#eval countLoop (fun code => 500 ≤ code) statusLog 0 -- @at errors

#guard countLoop (fun code => 500 ≤ code) statusLog 0 == countIf (fun code => 500 ≤ code) statusLog

/-- The loop ends at its starting count plus the spec's count. In the step, both definitions
show an `if` on the same test `p x`: how many cases does that make? -/
theorem countLoop_eq (p : Nat → Bool) (xs : List Nat) (acc : Nat) :
    countLoop p xs acc = acc + countIf p xs := by
  induction xs generalizing acc -- @at c1
  next => rfl -- @at c2
  next x xs ih =>
    rw [countLoop, countIf, ih] -- @at c3
    split -- @at c4
    · omega -- @at c5
    · omega -- @at c6

end CountTwoWays
