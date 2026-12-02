-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# AesopScript
Lesson 32-02, for a `:::deeper` fold only: `aesop?` closes a law of set algebra and prints the
script it found. Read-only, because the `?` form is not part of the course's tactic list. Compare
the script with the steps you would take by hand.
-/
namespace AesopScript

variable {α : Type*} (s t u : Set α)

/--
info: Try this:

  [apply]     ext x : 1
    simp_all only [Set.mem_inter_iff, Set.mem_union]
    apply Iff.intro
    · intro a
      simp_all only [true_and]
    · intro a
      cases a with
      | inl h => simp_all only [true_or, and_self]
      | inr h_1 => simp_all only [or_true, and_self]
-/
#guard_msgs in
example : s ∩ (t ∪ u) = (s ∩ t) ∪ (s ∩ u) := by
  aesop?

end AesopScript
