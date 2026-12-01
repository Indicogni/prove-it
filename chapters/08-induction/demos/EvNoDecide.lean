-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvNoDecide
Two ways to say "4 is even". `isEven` is a function that computes a `Bool`. `Ev` is a set of
rules that build proofs. `decide` settles the first. What does it say about the second?
-/
namespace EvNoDecide

/-- A test you can run: `true` for 0, `false` for 1, and the answer for `n` at `n + 2`. -/
def isEven : Nat → Bool
  | 0 => true
  | 1 => false
  | n + 2 => isEven n

/-- Evenness as rules: 0 is even, and if `n` is even then so is `n + 2`. -/
inductive Ev : Nat → Prop where
  | zero : Ev 0
  | add_two (n : Nat) (h : Ev n) : Ev (n + 2)

theorem four_test : isEven 4 = true := by
  decide

theorem four_ev : Ev 4 := by
  decide

end EvNoDecide
