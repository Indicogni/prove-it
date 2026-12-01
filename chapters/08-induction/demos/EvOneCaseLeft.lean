-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvOneCaseLeft
`cases` once on a proof of `Ev 3`. Which rule does it keep, and what does that rule hand you?
Lean prints the state it could not finish.
-/
namespace EvOneCaseLeft

/-- Evenness as rules: 0 is even, and if `n` is even then so is `n + 2`. -/
inductive Ev : Nat → Prop where
  | zero : Ev 0
  | add_two (n : Nat) (h : Ev n) : Ev (n + 2)

theorem three_once : ¬ Ev 3 := by
  intro h
  cases h

end EvOneCaseLeft
