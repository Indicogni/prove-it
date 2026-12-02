-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Order.Setoid.Basic
/-!
# StepQuot
Lesson 32-05, the axiom table: one step of the chapter, an equation of classes (lesson 32-05).
Related elements have equal classes. The theorem only applies `Quotient.sound`. Which axioms does
it rest on?
-/
namespace StepQuot

/-- Two related elements have the same class. -/
theorem same_class {α : Type} (s : Setoid α) (a b : α) (h : s a b) :
    Quotient.mk s a = Quotient.mk s b :=
  Quotient.sound h

end StepQuot
