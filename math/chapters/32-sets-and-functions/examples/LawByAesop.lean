-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# LawByAesop
Lesson 32-02: the distributive law once more, closed by `aesop` in one word. The proof is found by
search, so the file shows that the law holds, not which steps the search took.
-/
namespace LawByAesop

/-- The distributive law, by `aesop`. -/
theorem inter_union_by_aesop {α : Type*} (s t u : Set α) :
    s ∩ (t ∪ u) = (s ∩ t) ∪ (s ∩ u) := by
  aesop

end LawByAesop
