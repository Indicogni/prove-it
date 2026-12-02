-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# ContraposeCost
Lesson 32-04: the missing id, proved twice. Once with `contrapose!`, once by assuming that `n` is
in the range and reaching a clash, as in lesson 05-03. Which axioms does each proof rest on?
-/
namespace ContraposeCost

theorem by_contrapose {α : Type} (f : α → ℕ) (n : ℕ) (h : ∀ a, f a ≠ n) : n ∉ Set.range f := by
  contrapose! h
  exact h

/--
info: 'ContraposeCost.by_contrapose' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms by_contrapose

theorem by_intro {α : Type} (f : α → ℕ) (n : ℕ) (h : ∀ a, f a ≠ n) : n ∉ Set.range f := by
  rintro ⟨a, ha⟩
  exact h a ha

/-- info: 'ContraposeCost.by_intro' does not depend on any axioms -/
#guard_msgs in
#print axioms by_intro

end ContraposeCost
