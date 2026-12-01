-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpLeavesIf
The goal of `countLoop_eq` in `examples/CountTwoWays.lean` after `rw [countLoop, countIf, ih]`:
arithmetic with two `if`s on the same test `p x = true`. Does `simp` take the `if`s apart?
-/
namespace SimpLeavesIf

def countIf (p : Nat → Bool) : List Nat → Nat
  | [] => 0
  | x :: xs => (if p x then 1 else 0) + countIf p xs

/-- error: `simp` made no progress -/
#guard_msgs in
example (p : Nat → Bool) (x : Nat) (xs : List Nat) (acc : Nat) :
    (if p x = true then acc + 1 else acc) + countIf p xs =
      acc + ((if p x = true then 1 else 0) + countIf p xs) := by
  simp

end SimpLeavesIf
