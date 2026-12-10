-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Attempts
Two proof attempts the worked example tells, kept so that the goals `software.md` quotes come from
a file: `./prove goals capstones/your-theorem/worked/software/stages/Attempts.lean@m4` and `@zero`.
Both are about `deal_sum` as `FirstPlan.lean` states it, without the condition `extra ≤ n`, and both
stop with `sorry` where the learner stopped. The namespace is the file's own, `SplitAttempts`.
-/
namespace SplitAttempts

def deal : (n q extra : Nat) → List Nat
  | 0, _, _ => []
  | n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra - 1)

/-- Milestone 4: induction on `n` without generalizing `extra`, looked at in the `succ` case after
unfolding `deal` once. -/
theorem deal_sum_m4 (n q extra : Nat) : (deal n q extra).sum = n * q + extra := by
  induction n with
  | zero => sorry
  | succ k ih =>
    simp only [deal, List.sum_cons]
    sorry -- @at m4

/-- The capstone, stage 1 being proved: generalizing settles the `succ` case; the `zero` case is
left. -/
theorem deal_sum_first (n q extra : Nat) : (deal n q extra).sum = n * q + extra := by
  induction n generalizing extra with
  | zero =>
    simp only [deal, List.sum_nil, Nat.zero_mul, Nat.zero_add]
    sorry -- @at zero
  | succ k ih =>
    have hk := ih (extra - 1)
    simp only [deal, List.sum_cons, Nat.succ_mul]
    sorry

end SplitAttempts
