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
  f 1 = 1 ∧ (∀ a b : R, f (a + b) = f a + f b) ∧ ∀ a b : R, f (a * b) = f a * f b
-- <<< GAP s1

-- >>> GAP helpers (gate): your lemmas, and the three statements the README names.
/-- An element that squares to itself is the identity. -/
theorem idem_eq_one {G : Type} [RightGroup G] (x : G) (h : x * x = x) : x = 1 := by
  calc x = x * 1 := by rw [RightGroup.mul_one]
    _ = x * (x * x⁻¹) := by rw [RightGroup.mul_inv_cancel]
    _ = x * x * x⁻¹ := by rw [RightGroup.mul_assoc]
    _ = x * x⁻¹ := by rw [h]
    _ = 1 := by rw [RightGroup.mul_inv_cancel]

/-- The identity map of every ring is a homomorphism. -/
theorem isRingHom_id {R : Type} [Ring R] : IsRingHom (fun x : R => x) := by
  refine ⟨rfl, ?_, ?_⟩
  · intro a b
    rfl
  · intro a b
    rfl

/-- Two homomorphisms, one after the other, make a homomorphism. -/
theorem isRingHom_comp {A B C : Type} [Ring A] [Ring B] [Ring C] {f : A → B} {g : B → C}
    (hf : IsRingHom f) (hg : IsRingHom g) : IsRingHom (fun x => g (f x)) := by
  obtain ⟨hf1, hfa, hfm⟩ := hf
  obtain ⟨hg1, hga, hgm⟩ := hg
  refine ⟨?_, ?_, ?_⟩
  · simp only [hf1, hg1]
  · intro a b
    simp only [hfa, hga]
  · intro a b
    simp only [hfm, hgm]

/-- A homomorphism sends `0` to `0`. -/
theorem map_zero_of_isRingHom {R S : Type} [Ring R] [Ring S] {f : R → S} (hf : IsRingHom f) :
    f 0 = 0 := by
  obtain ⟨_, ha, _⟩ := hf
  have h := ha 0 0
  rw [add_zero] at h
  have h2 : f 0 + 0 = f 0 + f 0 := by
    rw [add_zero]
    exact h
  exact (add_left_cancel h2).symm

/-- A homomorphism sends the negative of an element to the negative of its image. -/
theorem map_neg_of_isRingHom {R S : Type} [Ring R] [Ring S] {f : R → S} (hf : IsRingHom f)
    (a : R) : f (-a) = -f a := by
  have h0 := map_zero_of_isRingHom hf
  obtain ⟨_, ha, _⟩ := hf
  have h := ha (-a) a
  rw [neg_add_cancel, h0] at h
  exact eq_neg_of_add_eq_zero_left h.symm

/-- The first coordinate of a pair respects the structure of `ℤ × ℤ`. -/
theorem isRingHom_fst : IsRingHom (fun p : ℤ × ℤ => p.1) := by
  refine ⟨rfl, ?_, ?_⟩
  · intro a b
    rfl
  · intro a b
    rfl
/-- Mathlib already builds a group from the right-hand laws. -/
instance rightGroupGroup {G : Type} [RightGroup G] : Group G :=
  Group.ofRightAxioms RightGroup.mul_assoc RightGroup.mul_one RightGroup.mul_inv_cancel
-- <<< GAP helpers

/-! ## Part A: the left-hand laws -/

/-- The inverse also cancels on the left. -/
theorem RightGroup.inv_mul_cancel {G : Type} [RightGroup G] (a : G) : a⁻¹ * a = 1 := by
  -- >>> GAP g1 (gate): prove that a⁻¹ also cancels a on the left.
  apply idem_eq_one
  calc a⁻¹ * a * (a⁻¹ * a) = a⁻¹ * (a * a⁻¹) * a := by
        rw [RightGroup.mul_assoc, RightGroup.mul_assoc, RightGroup.mul_assoc]
    _ = a⁻¹ * a := by rw [RightGroup.mul_inv_cancel, RightGroup.mul_one]
  -- <<< GAP g1

/-- The identity also works on the left. -/
theorem RightGroup.one_mul {G : Type} [RightGroup G] (a : G) : 1 * a = a := by
  -- >>> GAP g2 (gate): prove that 1 is also an identity on the left.
  rw [← RightGroup.mul_inv_cancel a, RightGroup.mul_assoc, RightGroup.inv_mul_cancel,
    RightGroup.mul_one]
  -- <<< GAP g2

/-! ## Part B: your definition, tested on maps whose answer you know -/

/-- The identity map of `ℤ` is a ring homomorphism. -/
theorem holds_id : IsRingHom (fun z : ℤ => z) := by
  -- >>> GAP g3 (gate): z ↦ z respects the structure.
  refine ⟨rfl, ?_, ?_⟩
  · intro a b
    rfl
  · intro a b
    rfl
  -- <<< GAP g3

/-- Sending `z` to the pair `(z, z)` is a ring homomorphism into `ℤ × ℤ`. -/
theorem holds_diag : IsRingHom (fun z : ℤ => (z, z)) := by
  -- >>> GAP g4 (gate): z ↦ (z, z) respects the structure.
  refine ⟨rfl, ?_, ?_⟩
  · intro a b
    rfl
  · intro a b
    rfl
  -- <<< GAP g4

/-- Reading an integer in any ring is a ring homomorphism. -/
theorem holds_family (R : Type) [Ring R] : IsRingHom (fun z : ℤ => (z : R)) := by
  -- >>> GAP g5 (gate): z ↦ (z : R) respects the structure, for every ring R.
  refine ⟨Int.cast_one, ?_, ?_⟩
  · intro a b
    exact Int.cast_add a b
  · intro a b
    exact Int.cast_mul a b
  -- <<< GAP g5

/-- Doubling is not a ring homomorphism of `ℤ`. -/
theorem kills_double : ¬ IsRingHom (fun z : ℤ => 2 * z) := by
  -- >>> GAP g6 (gate): z ↦ 2 * z does not respect the structure.
  intro h
  obtain ⟨h1, _, _⟩ := h
  exact absurd h1 (by decide)
  -- <<< GAP g6

/-- Squaring is not a ring homomorphism of `ℤ`. -/
theorem kills_square : ¬ IsRingHom (fun z : ℤ => z ^ 2) := by
  -- >>> GAP g7 (gate): z ↦ z ^ 2 does not respect the structure.
  intro h
  obtain ⟨_, ha, _⟩ := h
  have h2 := ha 1 1
  exact absurd h2 (by decide)
  -- <<< GAP g7

/-- The map that sends everything to `0` is not a ring homomorphism. -/
theorem kills_zero : ¬ IsRingHom (fun _ : ℤ => (0 : ℤ)) := by
  -- >>> GAP g8 (gate): z ↦ 0 does not respect the structure.
  intro h
  obtain ⟨h1, _, _⟩ := h
  exact absurd h1 (by decide)
  -- <<< GAP g8

/-- The map `(a, b) ↦ (2 * a - b, b)` of `ℤ × ℤ` is not a ring homomorphism. -/
theorem kills_shear : ¬ IsRingHom (fun p : ℤ × ℤ => (2 * p.1 - p.2, p.2)) := by
  -- >>> GAP g16 (gate): this map does not respect the structure.
  intro h
  obtain ⟨_, _, hm⟩ := h
  have h2 := hm (Prod.mk 1 0) (Prod.mk 1 0)
  exact absurd h2 (by decide)
  -- <<< GAP g16

/-- Multiplying by a fixed integer is a ring homomorphism only if the integer is `1`. -/
theorem kills_family (c : ℤ) (hc : c ≠ 1) : ¬ IsRingHom (fun z : ℤ => c * z) := by
  -- >>> GAP g9 (gate): z ↦ c * z does not respect the structure when c is not 1.
  intro h
  obtain ⟨h1, _, _⟩ := h
  apply hc
  have h1' : c * 1 = 1 := h1
  rw [Int.mul_one] at h1'
  exact h1'
  -- <<< GAP g9

/-- A ring homomorphism sends a sum to the sum of the images. -/
theorem respects_add {R S : Type} [Ring R] [Ring S] {f : R → S} (hf : IsRingHom f) (a b : R) :
    f (a + b) = f a + f b := by
  -- >>> GAP g10 (gate): read the sum rule off your definition.
  obtain ⟨_, ha, _⟩ := hf
  exact ha a b
  -- <<< GAP g10

/-! ## Part B: your three statements, used -/

/-- The identity map of `ℤ × ℤ` is a ring homomorphism. -/
theorem id_on_prod : IsRingHom (fun p : ℤ × ℤ => p) := by
  -- >>> GAP g11 (gate): use your statement about the identity map.
  exact isRingHom_id
  -- <<< GAP g11

/-- Make the pair `(z, z)`, then take its first coordinate. -/
theorem fst_of_diag : IsRingHom (fun z : ℤ => (z, z).1) := by
  -- >>> GAP g12 (gate): use your statement about composition.
  have h := isRingHom_comp holds_diag isRingHom_fst
  exact h
  -- <<< GAP g12

/-- Take the first coordinate, then read it in any ring. -/
theorem cast_of_fst (R : Type) [Ring R] : IsRingHom (fun p : ℤ × ℤ => ((p.1 : ℤ) : R)) := by
  -- >>> GAP g13 (gate): use your statement about composition.
  have h := isRingHom_comp isRingHom_fst (holds_family R)
  exact h
  -- <<< GAP g13

/-- Reading `-a` in a ring gives the negative of reading `a`. -/
theorem cast_of_neg (R : Type) [Ring R] (a : ℤ) : ((-a : ℤ) : R) = -((a : ℤ) : R) := by
  -- >>> GAP g14 (gate): use your statement about negatives.
  have h := map_neg_of_isRingHom (holds_family R) a
  exact h
  -- <<< GAP g14

/-- The pair of `-a` is the negative of the pair of `a`. -/
theorem diag_of_neg (a : ℤ) : ((-a, -a) : ℤ × ℤ) = -((a, a) : ℤ × ℤ) := by
  -- >>> GAP g15 (gate): use your statement about negatives.
  have h := map_neg_of_isRingHom holds_diag a
  exact h
  -- <<< GAP g15

end StructuresGateTwin
