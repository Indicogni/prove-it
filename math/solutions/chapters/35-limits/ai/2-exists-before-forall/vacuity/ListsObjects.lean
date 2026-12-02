-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 35-ai2`): with `Conv a L` replaced by "a is the reference
-- object `recip`", the family `holds_const` is false at c = 1: the constant sequence 1 is not
-- `recip`, whose term with index 1 is 1/2.

theorem refute_holds_const : ¬ ∀ c : ℝ, SettleContract.Conv (fun _ => c) c := by
  intro h
  have h₁ := h 1
  unfold SettleContract.Conv at h₁
  have h₂ := congrFun h₁ 1
  rw [SettleContract.recip] at h₂
  norm_num at h₂
