-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvDerivations
Evenness as rules. `Ev` has two rules, and a proof of `Ev 4` is built by applying them. Then the
proofs are used: `cases` asks which rule built a proof, and `induction` follows the rules back to
the start. Watch the number in `Ev _` at each step. The file says nothing about `isEven` or about
division by 2 until a theorem links them.
-/
namespace EvDerivations

/-- Evenness as rules: 0 is even, and if `n` is even then so is `n + 2`. -/
inductive Ev : Nat → Prop where
  | zero : Ev 0
  | add_two (n : Nat) (h : Ev n) : Ev (n + 2)

/-- 4 is even. Which rule can conclude `Ev 4`, and what does it ask for in return? -/
theorem ev_four : Ev 4 := by
  apply Ev.add_two -- @at b1 -- @choice
  apply Ev.add_two -- @at b2 -- @choice
  exact Ev.zero -- @at b3 -- @safe

/-- The same proof written as a term: one rule applied to the result of another. -/
theorem ev_four_term : Ev 4 := Ev.add_two 2 (Ev.add_two 0 Ev.zero)

/-- Nothing is known about `n`. Which rules could have built `h`, and what does each one say
about `n`? -/
theorem ev_zero_or_ge_two (n : Nat) (h : Ev n) : n = 0 ∨ 2 ≤ n := by
  cases h -- @at z1 -- @safe
  case zero => omega -- @at z2 -- @safe
  case add_two m hm => omega -- @at z3 -- @safe

/-- If `n + 2` is even, so is `n`. Which rules could have built `h`? -/
theorem ev_minus_two (n : Nat) (h : Ev (n + 2)) : Ev n := by
  cases h with -- @at m1 -- @safe
  | add_two m hm => exact hm -- @at m2 -- @safe

/-- 1 is not even. Which rules could have built a proof of `Ev 1`? -/
theorem not_ev_one : ¬ Ev 1 := by
  intro h -- @at n1 -- @safe
  cases h -- @at n2 -- @safe

/-- Every number the rules can reach is twice some number. -/
theorem ev_double (n : Nat) (h : Ev n) : ∃ k, n = 2 * k := by
  induction h with -- @at d1 -- @safe
  | zero => exact ⟨0, by rfl⟩ -- @at d2 -- @safe
  | add_two m hm ih =>
    obtain ⟨j, hj⟩ := ih -- @at d3 -- @safe
    exact ⟨j + 1, by omega⟩ -- @at d4 -- @safe

end EvDerivations
