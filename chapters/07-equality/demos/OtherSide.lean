-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OtherSide
Addition on Peano's numbers, written the other way round: by recursion on the FIRST number.
Which of `zero + n = n` and `n + zero = n` does `rfl` prove now? The definition is the course's
own, for this question only; Lean's `+` on `Nat` recurses on the second number.
-/
namespace OtherSide

/-- A natural number as Peano wrote it: `zero`, or the successor `succ n` of a natural number `n`. -/
inductive MyNat where
  | zero
  | succ (n : MyNat)

/-- Addition by recursion on the first argument: `0 + n = n` and `succ k + n = succ (k + n)`. -/
def MyNat.addLeft (m n : MyNat) : MyNat :=
  match m with
  | MyNat.zero => n
  | MyNat.succ k => MyNat.succ (MyNat.addLeft k n)

example (n : MyNat) : MyNat.addLeft MyNat.zero n = n := by rfl

/--
error: Tactic `rfl` failed: The left-hand side
  n.addLeft MyNat.zero
is not definitionally equal to the right-hand side
  n

n : MyNat
⊢ n.addLeft MyNat.zero = n
-/
#guard_msgs in
example (n : MyNat) : MyNat.addLeft n MyNat.zero = n := by rfl

end OtherSide
