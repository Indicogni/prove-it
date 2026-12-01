-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SquareWithoutSwap
`examples/SquareOfSum.lean` with its third link removed: the link that turns `b * a` into
`a * b`. The chain goes straight from the multiplied-out sum to `omega`. Which atoms does `omega`
see, and why is that not enough?
-/
namespace SquareWithoutSwap

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  f ≥ 0
  e ≥ 0
  d ≥ 0
  d - f ≥ 1
  c ≥ 0
where
 c := ↑a * ↑a
 d := ↑a * ↑b
 e := ↑b * ↑b
 f := ↑b * ↑a
-/
#guard_msgs in
example (a b : Nat) :
    (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by
  calc (a + b) * (a + b)
      = a * (a + b) + b * (a + b) := by
        rw [Nat.add_mul]
    _ = (a * a + a * b) + (b * a + b * b) := by
        rw [Nat.mul_add, Nat.mul_add]
    _ = a * a + 2 * (a * b) + b * b := by
        omega

end SquareWithoutSwap
