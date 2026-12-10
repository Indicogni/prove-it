-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AddMod7
Core 41-00-ex2m (math lens). The natural numbers up to "same remainder on division by 7" form a
quotient type, the numbers modulo 7. You write `add7`, the sum of two classes, and prove that
"quotient on division by 7" cannot be read off a class. Everything is core `Nat`; Mathlib's `ZMod`
is not used.
-/
namespace AddMod7

/-- Two natural numbers are related when they leave the same remainder on division by 7. -/
def sameRem7 (a b : Nat) : Prop := a % 7 = b % 7

/-- The remainders mod 7: the relation together with its three laws. -/
def mod7Setoid : Setoid Nat :=
  ⟨sameRem7, ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩⟩

/-- The numbers modulo 7: one value per class. -/
def Mod7 : Type := Quotient mod7Setoid

/-- The class of `a`. The theorems below are stated with it. -/
def cls (a : Nat) : Mod7 := Quotient.mk mod7Setoid a

/-- The sum of two classes: add one member of each, and take the class of the sum. -/
-- >>> GAP s1 (core): addition of two classes.
def add7 : Mod7 → Mod7 → Mod7 :=
  Quotient.lift₂ (fun a b => Quotient.mk mod7Setoid (a + b)) (by
    intro a₁ b₁ a₂ b₂ ha hb
    apply Quotient.sound
    have ha' : a₁ % 7 = a₂ % 7 := ha
    have hb' : b₁ % 7 = b₂ % 7 := hb
    show (a₁ + b₁) % 7 = (a₂ + b₂) % 7
    omega)
-- <<< GAP s1

/-- On the classes of `a` and `b`, `add7` gives the class of `a + b`. -/
theorem add7_cls (a b : Nat) : add7 (cls a) (cls b) = cls (a + b) := by
  -- >>> GAP g1 (core): `add7` on the classes of two numbers.
  rfl
  -- <<< GAP g1

/-- Modulo 7, four plus five is two: the sum wraps past 7. -/
theorem four_plus_five : add7 (cls 4) (cls 5) = cls 2 := by
  -- >>> GAP g2 (core): modulo 7, four plus five is two.
  rw [add7_cls]
  apply Quotient.sound
  show (4 + 5) % 7 = 2 % 7
  rfl
  -- <<< GAP g2

/-- The quotient on division by 7 cannot be read off a class: two numbers with the same remainder
can have different quotients. -/
theorem div_not_respected : ¬ ∀ a b : Nat, a % 7 = b % 7 → a / 7 = b / 7 := by
  -- >>> GAP g3 (core): the quotient on division by 7 is not a function of the class.
  intro h
  have h' := h 0 7 rfl
  contradiction
  -- <<< GAP g3

end AddMod7
