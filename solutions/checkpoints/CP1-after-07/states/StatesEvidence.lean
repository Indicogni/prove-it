-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StatesEvidence
Maintainer evidence for the two states tasks' `EXPLAIN.md` and protected `ANSWERS.toml` (not a
learner file). Every claim they make about the two attempts is a theorem here: the context after
the losing step is satisfiable while its goal is false, the goal after the losing witness is false
at `n = 2`, where the window allows 1 request, and the repaired proofs build.
Checked by `./prove check` with `StatesEvidence.check.toml` (`expect = "pass"`).
-/
namespace StatesEvidence

/-! ## Task 1: after `specialize h t` -/

/-- After `specialize h t`, `obtain` and `exists j`, the context is `hj : t < s j` and the goal
is `∃ k, t < s j ∧ s j < s k`. With the schedule that always waits 1 second, `t = 0` and
`j = 0`, the hypothesis holds and the goal is false: no wait is longer than 1 second. -/
theorem task1_context_holds : 0 < (fun _ : Nat => 1) 0 :=
  by decide

theorem task1_goal_false : ¬ ∃ k : Nat, 0 < (fun _ : Nat => 1) 0 ∧ (fun _ : Nat => 1) 0 < (fun _ : Nat => 1) k := by
  rintro ⟨k, _, hk⟩
  exact Nat.lt_irrefl 1 hk

/-- The repaired proof: keep `h` general and use it twice, at `t` and at `s j`. -/
theorem two_longer_waits (s : Nat → Nat) :
    (∀ d : Nat, ∃ k : Nat, d < s k) → ∀ t : Nat, ∃ j k : Nat, t < s j ∧ s j < s k := by
  intro h t
  obtain ⟨j, hj⟩ := h t
  obtain ⟨k, hk⟩ := h (s j)
  exact ⟨j, k, hj, hk⟩

/-! ## Task 2: after `exists n / 4` -/

def quota (w : Nat) : Nat := 4 * w + 1

/-- The goal after `exists n / 4` is false at `n = 2`: window `2 / 4 = 0` allows 1 request. -/
theorem task2_goal_false_at_two : ¬ (2 ≤ quota (2 / 4)) := by decide

/-- At `n = 2` the window the attempt picks allows exactly 1 request. -/
theorem task2_window_allows_one : quota (2 / 4) = 1 := by decide

/-- It holds at `n = 0` and `n = 1`, so 2 is the smallest counterexample. -/
theorem task2_goal_true_below_two : 0 ≤ quota (0 / 4) ∧ 1 ≤ quota (1 / 4) := by decide

/-- The repaired witness: window `n` allows `4 * n + 1` requests, at least `n`. -/
theorem some_window_allows (n : Nat) : ∃ w : Nat, n ≤ quota w := by
  exists n
  unfold quota
  omega

end StatesEvidence
