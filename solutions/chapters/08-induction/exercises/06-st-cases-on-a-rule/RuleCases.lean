-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RuleCases
Read-the-state item for lesson 08-06. Three supplied proofs each start with `cases h` on a proof
of `Ev _`, with a different number inside. Read the state after each `cases` line (anchors `c1`,
`c2`, `c3`), answer in `ANSWERS.toml`, then prove `ev_minus_four`.
-/
namespace RuleCases

/-- Evenness as rules: 0 is even, and if `n` is even then so is `n + 2`. -/
inductive Ev : Nat → Prop where
  | zero : Ev 0
  | add_two (n : Nat) (h : Ev n) : Ev (n + 2)

/-- Nothing is known about `n`. -/
theorem ev_ne_one (n : Nat) (h : Ev n) : n ≠ 1 := by
  cases h -- @at c1
  case zero => omega
  case add_two m hm => omega

/-- The number is `n + 3`. -/
theorem ev_three_more (n : Nat) (h : Ev (n + 3)) : Ev (n + 1) := by
  cases h -- @at c2
  case add_two hm => exact hm

/-- The number is 1. -/
theorem one_not_ev : ¬ Ev 1 := by
  intro h
  cases h -- @at c3

/-- If `n + 4` is even, so is `n`. -/
theorem ev_minus_four (n : Nat) (h : Ev (n + 4)) : Ev n := by
  -- >>> GAP g1 (read-state): ask which rule built `h`, then ask again about the proof inside it.
  cases h with
  | add_two m hm =>
    cases hm with
    | add_two k hk => exact hk
  -- <<< GAP g1

/-- Witness: `ev_minus_four` applied to a derivation of `Ev 6`. -/
theorem ev_minus_four_witness : Ev 2 :=
  ev_minus_four 2 (Ev.add_two 4 (Ev.add_two 2 (Ev.add_two 0 Ev.zero)))

end RuleCases
