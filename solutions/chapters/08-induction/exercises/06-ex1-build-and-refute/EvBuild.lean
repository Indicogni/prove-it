-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvBuild
Warm-up for lesson 08-06: build a proof of `Ev 10` from the rules, and refute `Ev 3` by asking
which rule could have built it. The first step of each proof is supplied.
-/
namespace EvBuild

/-- Evenness as rules: 0 is even, and if `n` is even then so is `n + 2`. -/
inductive Ev : Nat → Prop where
  | zero : Ev 0
  | add_two (n : Nat) (h : Ev n) : Ev (n + 2)

/-- 10 is even, built from the rules. -/
theorem ev_ten : Ev 10 := by
  apply Ev.add_two
  -- >>> GAP g1 (warm-up): keep applying rules until the goal is `Ev 0`, then close it.
  apply Ev.add_two
  apply Ev.add_two
  apply Ev.add_two
  apply Ev.add_two
  exact Ev.zero
  -- <<< GAP g1

/-- 3 is not even: no way of applying the rules ends at 3. -/
theorem not_ev_three : ¬ Ev 3 := by
  intro h
  -- >>> GAP g2 (warm-up): ask which rule built `h`, then ask the same about the proof inside it.
  cases h with
  | add_two m hm => cases hm
  -- <<< GAP g2

end EvBuild
