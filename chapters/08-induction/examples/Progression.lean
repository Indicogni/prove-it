-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Progression
The progression that starts at `a` and goes up by 2, defined term by term: from term 1 on, it is
the progression that starts at `a + 2`. Started at 1, it lists the odd numbers. The claim about
the start 1 is proved through a claim about every start. Every step carries its SAFE or CHOICE
label for Proof Theater (lesson 08-04).
-/
namespace Progression

/-- Term `n` of the progression that starts at `a` and goes up by 2: term 0 is `a`, and term
`n + 1` is term `n` of the progression that starts at `a + 2`. -/
def prog : Nat → Nat → Nat
  | a, 0 => a
  | a, n + 1 => prog (a + 2) n

/-- Term `n` of the progression from any start `a` is `a + 2 * n`. Which argument does the
recursive call change? -/
theorem prog_eq (a n : Nat) : prog a n = a + 2 * n := by
  induction n generalizing a with -- @at q1 -- @safe
  | zero =>
    rw [prog] -- @at q2 -- @safe
    omega -- @at q3 -- @safe
  | succ k ih =>
    rw [prog] -- @at q4 -- @safe
    rw [ih] -- @at q5 -- @safe
    omega -- @at q6 -- @safe

/-- Started at 1, term `n` is the odd number `2 * n + 1`: the case of `prog_eq` at `a = 1`. -/
theorem prog_odd (n : Nat) : prog 1 n = 2 * n + 1 := by
  rw [prog_eq] -- @at o1 -- @safe
  omega -- @at o2 -- @safe

end Progression
