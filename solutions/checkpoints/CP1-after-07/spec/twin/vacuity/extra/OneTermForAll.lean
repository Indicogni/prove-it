-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "One term is bounded by every number": no term of `seven` is bounded by 0, so the reference
-- object `bounded_seven` is false.
∃ n : Nat, ∀ b : Nat, Bounds b (u n)
theorem refute_bounded_seven : ¬ Sequences.Bounded Sequences.seven := by
  intro ⟨n, hn⟩
  have h0 := hn 0
  simp [Sequences.Bounds, Sequences.seven] at h0
