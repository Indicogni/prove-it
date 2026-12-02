-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# ForAllInNat
Lesson 32-01, read the error. On paper you may write "for every n ∈ ℕ, n + 0 = n". Written the same
way in Lean, the statement does not elaborate. Where does Lean stop, and what is it looking for?
-/
namespace ForAllInNat

theorem add_zero_all : ∀ n ∈ ℕ, n + 0 = n := by
  sorry

end ForAllInNat
