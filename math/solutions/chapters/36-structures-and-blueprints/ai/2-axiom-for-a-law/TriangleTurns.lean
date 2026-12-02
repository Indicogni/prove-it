-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# TriangleTurns
AI item 36-ai2. An assistant made the three rotations of an equilateral triangle a Mathlib
`Group`. Its definitions, its instance and its check are copied here unchanged from
`output/TriangleTurns.lean.txt`, outside your regions. What does the instance rest on? Below
them, you prove the law it assumed, and you look at what the same assumption would do for a
table with one wrong entry.
-/
namespace TriangleTurns

/-! ## The assistant's code, as delivered -/

/-- The rotations of an equilateral triangle by 0, 1 or 2 thirds of a turn. -/
inductive Tri where
  | t0 | t1 | t2
  deriving DecidableEq

namespace Tri

/-- Rotate by `b`, then by `a`: the thirds of a turn add up. -/
def mul : Tri → Tri → Tri
  | t0, b => b
  | t1, t0 => t1
  | t1, t1 => t2
  | t1, t2 => t0
  | t2, t0 => t2
  | t2, t1 => t0
  | t2, t2 => t1

/-- The rotation that undoes `a`. -/
def inv : Tri → Tri
  | t0 => t0
  | t1 => t2
  | t2 => t1

end Tri

/-- Associativity of the rotation table. -/
axiom Tri.mul_assoc_law : ∀ a b c : Tri, Tri.mul (Tri.mul a b) c = Tri.mul a (Tri.mul b c)

/-- The rotations of a triangle form a group. -/
instance : Group Tri where
  mul := Tri.mul
  one := Tri.t0
  inv := Tri.inv
  mul_assoc := Tri.mul_assoc_law
  one_mul := by
    intro a
    cases a <;> rfl
  mul_one := by
    intro a
    cases a <;> rfl
  inv_mul_cancel := by
    intro a
    cases a <;> rfl

/-- The inverse of a product of two rotations, from Mathlib's `mul_inv_rev`. -/
theorem inv_of_turns : (Tri.t1 * Tri.t2)⁻¹ = Tri.t2⁻¹ * Tri.t1⁻¹ :=
  mul_inv_rev Tri.t1 Tri.t2

/-! ## Your evidence and your fix -/

/-- The table of a teammate's first draft, with one wrong entry: a third of a turn after two
thirds of a turn should be a full turn, `t0`, and the draft says `t1`. -/
def Tri.mulDraft : Tri → Tri → Tri
  | Tri.t0, b => b
  | Tri.t1, Tri.t0 => Tri.t1
  | Tri.t1, Tri.t1 => Tri.t2
  | Tri.t1, Tri.t2 => Tri.t1
  | Tri.t2, Tri.t0 => Tri.t2
  | Tri.t2, Tri.t1 => Tri.t0
  | Tri.t2, Tri.t2 => Tri.t1

/-- The draft's table is not associative: the same axiom, stated for it, would be false. -/
theorem draft_not_assoc :
    ¬ ∀ a b c : Tri, Tri.mulDraft (Tri.mulDraft a b) c = Tri.mulDraft a (Tri.mulDraft b c) := by
  -- >>> GAP g1 (ai): find three rotations where the draft's table is not associative.
  intro h
  have h1 := h Tri.t1 Tri.t1 Tri.t1
  exact absurd h1 (by decide)
  -- <<< GAP g1

/-- Associativity of the real table, proved. -/
theorem mul_assoc_proved (a b c : Tri) : Tri.mul (Tri.mul a b) c = Tri.mul a (Tri.mul b c) := by
  -- >>> GAP g2 (ai): prove the law the assistant assumed, by cases.
  cases a <;> cases b <;> cases c <;> rfl
  -- <<< GAP g2

end TriangleTurns
