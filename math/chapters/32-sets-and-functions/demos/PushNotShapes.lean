-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# PushNotShapes
Lesson 32-04: `push Not` on six negated hypotheses at once, one of each shape: an "and", an "or",
an arrow, a strict order, a "not equal", and a `∀` with an `∃` inside. Compare the context before
and after the step. Where does each `¬` end up, and which ones disappear?
-/
namespace PushNotShapes

theorem six_shapes (P Q : Prop) (a b : ℕ) (h1 : ¬(P ∧ Q)) (h2 : ¬(P ∨ Q)) (h3 : ¬(P → Q))
    (h4 : ¬a < b) (h5 : ¬a ≠ b) (h6 : ¬∀ m : ℕ, ∃ k, m < k) : True := by
  push Not at h1 h2 h3 h4 h5 h6 -- @at p1
  trivial

end PushNotShapes
