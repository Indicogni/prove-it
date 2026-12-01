-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MulOneComputes
Multiplication on `Nat` also looks at its second number: `n * 0 = 0` and `n * (m + 1) = n * m + n`.
So what does `n * 1` compute to, for a variable `n`, and does `d * 0` compute to `0`? The `change`
below is accepted only if the two statements compute to the same thing.
-/
namespace MulOneComputes

/--
info: Nat.mul.eq_def (x✝ x✝¹ : Nat) :
  x✝.mul x✝¹ =
    match x✝, x✝¹ with
    | x, 0 => 0
    | a, b.succ => (a.mul b).add a
-/
#guard_msgs in
#check Nat.mul.eq_def

example (n : Nat) : n * 1 = 0 + n := by rfl

/-! `trivial`, which `exists` runs after placing a witness (lesson 06-04), computes too: `d * 0`
computes to `0`, so this goal closes although it mentions the variable `d`. -/

example (d : Nat) : 0 = d * 0 := by trivial

example (d : Nat) (h : d = 0 + d) : d = d * 1 := by
  change d = 0 + d
  exact h

end MulOneComputes
