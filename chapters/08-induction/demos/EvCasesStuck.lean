-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvCasesStuck
`cases` on a proof of `Ev (n + 2)` keeps one rule and hands back a proof of `Ev n`. Here the
number inside `Ev` is `2 * n + 1`, which is odd for every `n`. Does `cases` see that no rule fits?
-/
namespace EvCasesStuck

/-- Even numbers, by two rules: 0 is even, and two more than an even number is even. -/
inductive Ev : Nat → Prop where
  | zero : Ev 0
  | add_two (n : Nat) (h : Ev n) : Ev (n + 2)

/--
error: Dependent elimination failed: Failed to solve equation
  Nat.mul 2 n = (n✝.add 0).succ
-/
#guard_msgs in
theorem not_ev_odd (n : Nat) (h : Ev (2 * n + 1)) : False := by
  cases h

/-- Every number the rules reach is twice some number (rule induction, as in lesson 08-06). -/
theorem ev_double (m : Nat) (h : Ev m) : ∃ k, m = 2 * k := by
  induction h with
  | zero => exact ⟨0, by rfl⟩
  | add_two m hm ih =>
    obtain ⟨j, hj⟩ := ih
    exact ⟨j + 1, by omega⟩

/-- The odd number is out of reach: take the witness out of `ev_double` and let `omega` compare. -/
theorem not_ev_odd' (n : Nat) (h : Ev (2 * n + 1)) : False := by
  obtain ⟨k, hk⟩ := ev_double (2 * n + 1) h
  omega

end EvCasesStuck
