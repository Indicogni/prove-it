-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GcdModMeasure
Euclid's algorithm with the divisor on the left, as `gcdMod` in the read-the-state item 09-03-st,
naming its measure `a` and giving no `decreasing_by`. Which goal does Lean print for the recursive
call, and which hypothesis comes with it?
-/
namespace GcdModMeasure

/--
error: failed to prove termination, possible solutions:
  - Use `have`-expressions to prove the remaining goals
  - Use `termination_by` to specify a different well-founded relation
  - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
a b : Nat
h✝ : ¬a = 0
⊢ b % a < a
-/
#guard_msgs in
def gcdModMeasureOnly (a b : Nat) : Nat :=
  if a = 0 then b else gcdModMeasureOnly (b % a) a
termination_by a

end GcdModMeasure
