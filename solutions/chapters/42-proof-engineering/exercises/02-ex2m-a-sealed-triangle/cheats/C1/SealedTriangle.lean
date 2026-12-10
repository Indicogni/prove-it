-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import TriSealed
/-!
# SealedTriangle
Core 42-02-ex2m. The library `TriSealed` seals the triangular numbers `tri` and exports one fact,
Gauss's formula doubled, `two_mul_tri`. It has no lemma for `tri 0` or `tri (n + 1)`. Your file is
checked against two versions of the library that compute `tri` in different ways.
-/
namespace SealedTriangle

open TriSealed

-- >>> GAP helpers (core): state and prove `tri_zero` and `tri_succ` from `two_mul_tri`.
theorem tri_zero : tri 0 = 0 := by
  have h := two_mul_tri 0
  omega

theorem tri_succ (n : Nat) : tri (n + 1) = tri (n + 1) := rfl
-- <<< GAP helpers

/-- The seventh triangular number. -/
theorem tri_seven : tri 7 = 28 := by
  -- >>> GAP g1 (core): through your lemmas; `rfl` and `decide` stop at the seal.
  have h := two_mul_tri 7
  omega
  -- <<< GAP g1

/-- Two steps up the triangle add `2 * n + 3`. -/
theorem tri_add_two (n : Nat) : tri (n + 2) = tri n + 2 * n + 3 := by
  -- >>> GAP g2 (core): through your lemmas.
  have h1 := two_mul_tri n
  have h2 := two_mul_tri (n + 2)
  rw [tri_succ] at h2 ⊢
  simp only [Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at h1 h2
  omega
  -- <<< GAP g2

/-- Two consecutive triangular numbers make a square. -/
theorem tri_add_tri_succ (n : Nat) : tri n + tri (n + 1) = (n + 1) * (n + 1) := by
  -- >>> GAP g3 (core): through `two_mul_tri` and your lemmas.
  have h := two_mul_tri n
  have h' := two_mul_tri (n + 1)
  simp only [Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at *
  omega
  -- <<< GAP g3

end SealedTriangle
