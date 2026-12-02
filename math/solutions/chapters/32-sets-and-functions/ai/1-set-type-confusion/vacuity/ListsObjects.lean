-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The vacuity guard's refutation for the definition that lists the reference objects
-- (`EvenComplete S := S = allNumbers ∨ S = evens`): the set of numbers other than 1 is neither,
-- so `holds_family` at `k = 0` is false for it.
theorem refute_family : ¬ ∀ k : ℕ, EvenSets.EvenComplete {n | n ≠ 2 * k + 1} := by
  intro h
  rcases h 0 with h1 | h1
  · have h2 : (1 : ℕ) ∈ ({n | n ≠ 2 * 0 + 1} : Set ℕ) := by
      rw [h1]
      trivial
    exact h2 rfl
  · have h3 : (3 : ℕ) ∈ ({n | n ≠ 2 * 0 + 1} : Set ℕ) := by
      change (3 : ℕ) ≠ 2 * 0 + 1
      omega
    rw [h1] at h3
    obtain ⟨r, hr⟩ := h3
    omega
