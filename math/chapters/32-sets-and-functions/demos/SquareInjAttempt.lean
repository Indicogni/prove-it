-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# SquareInjAttempt
Lesson 32-03, read the proof state. A teammate wants to show that squaring is injective on the
integers: equal squares, equal numbers. They opened the definition, tidied the hypothesis, and got
stuck. Read the state after each line. Is there a next line that finishes this proof?
-/
namespace SquareInjAttempt

theorem square_injective : Function.Injective (fun n : ℤ => n * n) := by
  intro a b h -- @at q1
  simp only at h -- @at q2
  sorry

end SquareInjAttempt
