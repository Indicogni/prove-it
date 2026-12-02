-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Lists the reference object together with its limit. The constant sequences are a family the
-- definition cannot list, so `holds_const` fails, at c = 1.
a = OwnLimit.threeOver ∧ L = 0

theorem refute_holds_const : ¬ ∀ c : ℝ, OwnLimit.ConvergesTo (fun _ => c) c := by
  intro h
  have h₁ := h 1
  unfold OwnLimit.ConvergesTo at h₁
  obtain ⟨_, h₂⟩ := h₁
  norm_num at h₂
