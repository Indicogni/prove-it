-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The constant-only reading "every term is the same": `residue` is 2, then 3, so the reference
-- object `bounded_residue` is false.
∃ b : Nat, ∀ n : Nat, u n = b
theorem refute_bounded_residue : ¬ Sequences.Bounded Sequences.residue := by
  intro ⟨b, hb⟩
  have h0 := hb 0
  have h1 := hb 1
  simp [Sequences.residue] at h0 h1
  omega
