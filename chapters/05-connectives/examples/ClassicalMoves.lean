-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClassicalMoves
Four moves that look alike. `cases_on_p` splits on whether a proposition `p` holds
(`by_cases`). `not_not_elim` proves `p` by contradiction: assume `¬p`, reach `False`.
`modus_tollens` goes from `p → q` and `¬q` to `¬p`. `of_contrapositive` proves `p → q` from
`¬q → ¬p`. As you step through each one, ask: does the proof ever need to know which side of a
proposition holds, with no way to compute it? Then check your answer with `./prove axioms`.
-/
namespace ClassicalMoves

/-- Proof by cases on `p`: if `q` follows from `p` and also from `¬p`, then `q` holds. -/
theorem cases_on_p (p q : Prop) (hpq : p → q) (hnpq : ¬p → q) : q := by
  by_cases hp : p -- @at s1 -- @safe
  · exact hpq hp -- @at s2 -- @safe
  · exact hnpq hp -- @at s3 -- @safe

/-- Proof by contradiction: to prove `p`, assume `¬p` and reach `False`. -/
theorem not_not_elim (p : Prop) (h : ¬¬p) : p := by
  apply Classical.byContradiction -- @at s4 -- @safe
  intro hnp -- @at s5 -- @safe
  exact h hnp -- @at s6 -- @safe

/-- Modus tollens: from `p → q` and `¬q`, conclude `¬p`. -/
theorem modus_tollens (p q : Prop) (hpq : p → q) (hnq : ¬q) : ¬p := by
  intro hp -- @at s7 -- @safe
  exact hnq (hpq hp) -- @at s7b -- @safe

/-- Proof by contraposition: to prove `p → q`, it is enough to have `¬q → ¬p`. -/
theorem of_contrapositive (p q : Prop) (h : ¬q → ¬p) : p → q := by
  intro hp -- @at s8 -- @safe
  apply Classical.byContradiction -- @at s9 -- @safe
  intro hnq -- @at s10 -- @safe
  exact h hnq hp -- @at s11 -- @safe

end ClassicalMoves
