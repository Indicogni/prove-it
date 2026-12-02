-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# KernelClasses
Core exercise for lesson 32-05. Any function `f` gives a relation, "same value under `f`", and so a
quotient. Prove that two classes are equal exactly when `f` agrees on them, and that the value of
`f`, read off a class, tells different classes apart. Only the quotient's own rules are used; no
representative is ever chosen.
-/
namespace KernelClasses

/-- Two elements are related when `f` sends them to the same value. -/
def kerSetoid {α β : Type} (f : α → β) : Setoid α :=
  ⟨fun a b => f a = f b, ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩⟩

/-- The value of `f` on a class. Every element of the class gives the same value, so this is a
function on classes. -/
def classValue {α β : Type} (f : α → β) : Quotient (kerSetoid f) → β :=
  Quotient.lift f (fun _ _ h => h)

-- >>> GAP helpers (core): lemmas of your own, if you want any, go here.
-- <<< GAP helpers

/-- Two classes are equal exactly when `f` gives the same value on the two elements. -/
theorem mk_eq_iff {α β : Type} (f : α → β) (a b : α) :
    Quotient.mk (kerSetoid f) a = Quotient.mk (kerSetoid f) b ↔ f a = f b := by
  -- >>> GAP g1 (core): one direction for each of the two rules that link classes and the relation.
  constructor
  · intro h
    exact Quotient.exact h
  · intro h
    exact Quotient.sound h
  -- <<< GAP g1

/-- On the class of `a`, `classValue f` is `f a`. -/
theorem classValue_mk {α β : Type} (f : α → β) (a : α) :
    classValue f (Quotient.mk (kerSetoid f) a) = f a := by
  -- >>> GAP g2 (core): unfold what `Quotient.lift` does on a class.
  rfl
  -- <<< GAP g2

/-- Different classes have different values: `classValue f` is injective. -/
theorem classValue_injective {α β : Type} (f : α → β) : Function.Injective (classValue f) := by
  -- >>> GAP g3 (core): take two classes; write each as the class of an element first.
  intro x y h
  induction x using Quotient.ind
  induction y using Quotient.ind
  exact Quotient.sound h
  -- <<< GAP g3

end KernelClasses
