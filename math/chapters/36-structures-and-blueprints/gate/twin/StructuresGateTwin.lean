-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.Ring.Defs
import Mathlib.Algebra.Ring.Int.Defs
import Mathlib.Algebra.Ring.Prod

/-!
# StructuresGateTwin
Gate 36, twin. Part A: a multiplication that is associative, with an identity that works on the
right and an inverse on the right of every element. Do the identity and the inverses then also
work on the left? Part B: what does it mean for a map between rings to respect their structure,
and which facts about such maps can you state and prove from that meaning alone?
-/
namespace StructuresGateTwin

/-! ## Part A: laws on one side -/

/-- A multiplication with three laws: it is associative, `1` is an identity on the right, and
every element has an inverse on the right. Nothing is said about the left-hand side. -/
class RightGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  mul_one : ∀ a : G, a * 1 = a
  mul_inv_cancel : ∀ a : G, a * a⁻¹ = 1

/-! ## Part B: maps that respect a ring's structure -/

/-- `IsRingHom f`, read "f is a ring homomorphism": the map `f` between two rings respects their
structure, as the README's requirement says in prose. -/
-- >>> GAP s1 (gate): define "f is a ring homomorphism" from the prose in the README.
def IsRingHom {R S : Type} [Ring R] [Ring S] (f : R → S) : Prop :=
  sorry -- GAP
-- <<< GAP s1

-- >>> GAP helpers (gate): your lemmas, and the three statements the README names.
-- <<< GAP helpers

/-! ## Part A: the left-hand laws -/

/-- The inverse also cancels on the left. -/
theorem RightGroup.inv_mul_cancel {G : Type} [RightGroup G] (a : G) : a⁻¹ * a = 1 := by
  -- >>> GAP g1 (gate): prove that a⁻¹ also cancels a on the left.
  sorry -- GAP
  -- <<< GAP g1

/-- The identity also works on the left. -/
theorem RightGroup.one_mul {G : Type} [RightGroup G] (a : G) : 1 * a = a := by
  -- >>> GAP g2 (gate): prove that 1 is also an identity on the left.
  sorry -- GAP
  -- <<< GAP g2

/-! ## Part B: your definition, tested on maps whose answer you know -/

/-- The identity map of `ℤ` is a ring homomorphism. -/
theorem holds_id : IsRingHom (fun z : ℤ => z) := by
  -- >>> GAP g3 (gate): z ↦ z respects the structure.
  sorry -- GAP
  -- <<< GAP g3

/-- Sending `z` to the pair `(z, z)` is a ring homomorphism into `ℤ × ℤ`. -/
theorem holds_diag : IsRingHom (fun z : ℤ => (z, z)) := by
  -- >>> GAP g4 (gate): z ↦ (z, z) respects the structure.
  sorry -- GAP
  -- <<< GAP g4

/-- Reading an integer in any ring is a ring homomorphism. -/
theorem holds_family (R : Type) [Ring R] : IsRingHom (fun z : ℤ => (z : R)) := by
  -- >>> GAP g5 (gate): z ↦ (z : R) respects the structure, for every ring R.
  sorry -- GAP
  -- <<< GAP g5

/-- Doubling is not a ring homomorphism of `ℤ`. -/
theorem kills_double : ¬ IsRingHom (fun z : ℤ => 2 * z) := by
  -- >>> GAP g6 (gate): z ↦ 2 * z does not respect the structure.
  sorry -- GAP
  -- <<< GAP g6

/-- Squaring is not a ring homomorphism of `ℤ`. -/
theorem kills_square : ¬ IsRingHom (fun z : ℤ => z ^ 2) := by
  -- >>> GAP g7 (gate): z ↦ z ^ 2 does not respect the structure.
  sorry -- GAP
  -- <<< GAP g7

/-- The map that sends everything to `0` is not a ring homomorphism. -/
theorem kills_zero : ¬ IsRingHom (fun _ : ℤ => (0 : ℤ)) := by
  -- >>> GAP g8 (gate): z ↦ 0 does not respect the structure.
  sorry -- GAP
  -- <<< GAP g8

/-- The map `(a, b) ↦ (2 * a - b, b)` of `ℤ × ℤ` is not a ring homomorphism. -/
theorem kills_shear : ¬ IsRingHom (fun p : ℤ × ℤ => (2 * p.1 - p.2, p.2)) := by
  -- >>> GAP g16 (gate): this map does not respect the structure.
  sorry -- GAP
  -- <<< GAP g16

/-- Multiplying by a fixed integer is a ring homomorphism only if the integer is `1`. -/
theorem kills_family (c : ℤ) (hc : c ≠ 1) : ¬ IsRingHom (fun z : ℤ => c * z) := by
  -- >>> GAP g9 (gate): z ↦ c * z does not respect the structure when c is not 1.
  sorry -- GAP
  -- <<< GAP g9

/-- A ring homomorphism sends a sum to the sum of the images. -/
theorem respects_add {R S : Type} [Ring R] [Ring S] {f : R → S} (hf : IsRingHom f) (a b : R) :
    f (a + b) = f a + f b := by
  -- >>> GAP g10 (gate): read the sum rule off your definition.
  sorry -- GAP
  -- <<< GAP g10

/-! ## Part B: your three statements, used -/

/-- The identity map of `ℤ × ℤ` is a ring homomorphism. -/
theorem id_on_prod : IsRingHom (fun p : ℤ × ℤ => p) := by
  -- >>> GAP g11 (gate): use your statement about the identity map.
  sorry -- GAP
  -- <<< GAP g11

/-- Make the pair `(z, z)`, then take its first coordinate. -/
theorem fst_of_diag : IsRingHom (fun z : ℤ => (z, z).1) := by
  -- >>> GAP g12 (gate): use your statement about composition.
  sorry -- GAP
  -- <<< GAP g12

/-- Take the first coordinate, then read it in any ring. -/
theorem cast_of_fst (R : Type) [Ring R] : IsRingHom (fun p : ℤ × ℤ => ((p.1 : ℤ) : R)) := by
  -- >>> GAP g13 (gate): use your statement about composition.
  sorry -- GAP
  -- <<< GAP g13

/-- Reading `-a` in a ring gives the negative of reading `a`. -/
theorem cast_of_neg (R : Type) [Ring R] (a : ℤ) : ((-a : ℤ) : R) = -((a : ℤ) : R) := by
  -- >>> GAP g14 (gate): use your statement about negatives.
  sorry -- GAP
  -- <<< GAP g14

/-- The pair of `-a` is the negative of the pair of `a`. -/
theorem diag_of_neg (a : ℤ) : ((-a, -a) : ℤ × ℤ) = -((a, a) : ℤ × ℤ) := by
  -- >>> GAP g15 (gate): use your statement about negatives.
  sorry -- GAP
  -- <<< GAP g15

end StructuresGateTwin
