-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Lists the reference object together with its limit. The constant functions are a family the
-- definition cannot list, so `holds_const` fails, at c = 1.
f = OwnLimitAtInfinity.decay ∧ L = 0

theorem refute_holds_const : ¬ ∀ c : ℝ, OwnLimitAtInfinity.ConvergesAtTop (fun _ => c) c := by
  intro h
  have h₁ := h 1
  unfold OwnLimitAtInfinity.ConvergesAtTop at h₁
  obtain ⟨_, h₂⟩ := h₁
  norm_num at h₂
