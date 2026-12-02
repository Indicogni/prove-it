-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The vacuity guard's refutation for the definition that lists the reference objects
-- (`EventuallyPos s := s = refSeq`): a positive constant sequence is not `refSeq`.
theorem refute_family : ¬ ∀ c : ℝ, 0 < c → EvPos.EventuallyPos (fun _ => c) := by
  intro h
  have h1 : (fun _ : ℕ => (1 : ℝ)) = EvPos.refSeq := h 1 (by norm_num)
  have h2 := congrFun h1 0
  simp [EvPos.refSeq] at h2
