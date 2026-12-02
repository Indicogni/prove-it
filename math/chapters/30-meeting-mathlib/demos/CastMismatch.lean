-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# CastMismatch
Lesson 30-05: the chapter's inequality for two natural numbers, read as real numbers. The lemma
is the one from 30-02, given the two numbers as reals. The statement and the lemma print almost
alike. Does Lean accept the proof?
-/
namespace CastMismatch

theorem two_mul_le_cast (m n : ℕ) : ((2 * m * n : ℕ) : ℝ) ≤ (m : ℝ) ^ 2 + (n : ℝ) ^ 2 := by
  exact two_mul_le_add_sq (m : ℝ) n

end CastMismatch
