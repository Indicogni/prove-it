-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Int.Notation
import Mathlib.Tactic.Common
/-!
# SumsOfClasses
Stretch 41-03-ex4m (math lens). The integers modulo 3, as a quotient: two integers are related when
they leave the same remainder on division by 3. You write addition of classes, a function of two
classes at once, and prove that it computes and that it is associative. No representative of a
class is ever chosen.
-/
namespace SumsOfClasses

/-- Two integers are related when they leave the same remainder on division by 3. -/
def sameRem3 (a b : ℤ) : Prop := a % 3 = b % 3

/-- The remainders mod 3: the relation together with its three laws. -/
def rem3Setoid : Setoid ℤ :=
  ⟨sameRem3, ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩⟩

/-- The integers modulo 3: one value per class. `Quotient.mk rem3Setoid a` is the class of `a`. -/
def Mod3 : Type := Quotient rem3Setoid

/-- The sum of two classes: add one member of each, and take the class of the sum. -/
-- >>> GAP s1 (stretch): addition of two classes, with `Quotient.lift₂`.
def add3 : Mod3 → Mod3 → Mod3 :=
  sorry -- GAP
-- <<< GAP s1

-- >>> GAP helpers (stretch): lemmas of your own, if you want any, go here.
-- <<< GAP helpers

/-- On the classes of `a` and `b`, `add3` gives the class of `a + b`. -/
theorem add3_mk (a b : ℤ) :
    add3 (Quotient.mk rem3Setoid a) (Quotient.mk rem3Setoid b) = Quotient.mk rem3Setoid (a + b) := by
  -- >>> GAP g1 (stretch): `add3` on the classes of two integers.
  sorry -- GAP
  -- <<< GAP g1

/-- Modulo 3, two plus two is one, and minus one plus one is zero. -/
theorem two_add_two :
    add3 (Quotient.mk rem3Setoid 2) (Quotient.mk rem3Setoid 2) = Quotient.mk rem3Setoid 1 ∧
      add3 (Quotient.mk rem3Setoid (-1)) (Quotient.mk rem3Setoid 1) = Quotient.mk rem3Setoid 0 := by
  -- >>> GAP g2 (stretch): two sums, one that wraps past 3 and one through a negative member.
  sorry -- GAP
  -- <<< GAP g2

/-- Addition of classes is associative: no class is the class of a named integer yet. -/
theorem add3_assoc (x y z : Mod3) : add3 (add3 x y) z = add3 x (add3 y z) := by
  -- >>> GAP g3 (stretch): associativity, for every three classes.
  sorry -- GAP
  -- <<< GAP g3

end SumsOfClasses
