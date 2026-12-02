-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.Group.Nat.Defs
import Mathlib.Algebra.Group.Int.Defs

/-!
# StructuresGate
Gate 36. Part A: a multiplication that is associative, with an identity that works on the left
and an inverse on the left of every element. Do the identity and the inverses then also work on
the right? Part B: what does it mean for a map between monoids to respect their structure, and
which facts about such maps can you state and prove from that meaning alone?
-/
namespace StructuresGate

/-! ## Part A: laws on one side -/

/-- A multiplication with three laws: it is associative, `1` is an identity on the left, and every
element has an inverse on the left. Nothing is said about the right-hand side. -/
class LeftGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

/-! ## Part B: maps that respect a monoid's structure -/

/-- `IsMonoidHom f`, read "f is a monoid homomorphism": the map `f` between two monoids respects
their structure, as the README's requirement says in prose. -/
-- >>> GAP s1 (gate): define "f is a monoid homomorphism" from the prose in the README.
def IsMonoidHom {M N : Type} [Monoid M] [Monoid N] (f : M → N) : Prop :=
  f 1 = 1 ∧ ∀ a b : M, f (a * b) = f a * f b
-- <<< GAP s1

-- >>> GAP helpers (gate): your lemmas, and the three statements the README names.
/-- An element that squares to itself is the identity. -/
theorem idem_eq_one {G : Type} [LeftGroup G] (x : G) (h : x * x = x) : x = 1 := by
  calc x = 1 * x := by rw [LeftGroup.one_mul]
    _ = x⁻¹ * x * x := by rw [LeftGroup.inv_mul_cancel]
    _ = x⁻¹ * (x * x) := by rw [LeftGroup.mul_assoc]
    _ = x⁻¹ * x := by rw [h]
    _ = 1 := by rw [LeftGroup.inv_mul_cancel]

/-- The identity map of every monoid is a homomorphism. -/
theorem isMonoidHom_id {M : Type} [Monoid M] : IsMonoidHom (fun x : M => x) := by
  constructor
  · rfl
  · intro a b
    rfl

/-- Two homomorphisms, one after the other, make a homomorphism. -/
theorem isMonoidHom_comp {A B C : Type} [Monoid A] [Monoid B] [Monoid C] {f : A → B}
    {g : B → C} (hf : IsMonoidHom f) (hg : IsMonoidHom g) : IsMonoidHom (fun x => g (f x)) := by
  obtain ⟨hf1, hfm⟩ := hf
  obtain ⟨hg1, hgm⟩ := hg
  constructor
  · simp only [hf1, hg1]
  · intro a b
    simp only [hfm, hgm]

/-- A homomorphism sends every power to the same power of the image. -/
theorem map_pow_of_isMonoidHom {M N : Type} [Monoid M] [Monoid N] {f : M → N}
    (hf : IsMonoidHom f) (a : M) (n : ℕ) : f (a ^ n) = f a ^ n := by
  obtain ⟨h1, hm⟩ := hf
  induction n with
  | zero => rw [pow_zero, pow_zero, h1]
  | succ k ih => rw [pow_succ, pow_succ, hm, ih]
/-- The size of an integer respects multiplication. -/
theorem isMonoidHom_natAbs : IsMonoidHom (fun z : ℤ => z.natAbs) := by
  constructor
  · rfl
  · intro a b
    exact Int.natAbs_mul a b
/-- Mathlib already builds a group from the left-hand laws. -/
instance leftGroupGroup {G : Type} [LeftGroup G] : Group G :=
  Group.ofLeftAxioms LeftGroup.mul_assoc LeftGroup.one_mul LeftGroup.inv_mul_cancel
-- <<< GAP helpers

/-! ## Part A: the right-hand laws -/

/-- The inverse also cancels on the right. -/
theorem LeftGroup.mul_inv_cancel {G : Type} [LeftGroup G] (a : G) : a * a⁻¹ = 1 := by
  -- >>> GAP g1 (gate): prove that a⁻¹ also cancels a on the right.
  apply idem_eq_one
  calc a * a⁻¹ * (a * a⁻¹) = a * (a⁻¹ * a * a⁻¹) := by
        rw [LeftGroup.mul_assoc, LeftGroup.mul_assoc]
    _ = a * a⁻¹ := by rw [LeftGroup.inv_mul_cancel, LeftGroup.one_mul]
  -- <<< GAP g1

/-- The identity also works on the right. -/
theorem LeftGroup.mul_one {G : Type} [LeftGroup G] (a : G) : a * 1 = a := by
  -- >>> GAP g2 (gate): prove that 1 is also an identity on the right.
  rw [← LeftGroup.inv_mul_cancel a, ← LeftGroup.mul_assoc, LeftGroup.mul_inv_cancel,
    LeftGroup.one_mul]
  -- <<< GAP g2

/-! ## Part B: your definition, tested on maps whose answer you know -/

/-- The identity map of `ℕ` is a homomorphism for multiplication. -/
theorem holds_id : IsMonoidHom (fun n : ℕ => n) := by
  -- >>> GAP g3 (gate): n ↦ n respects the structure.
  constructor
  · rfl
  · intro a b
    rfl
  -- <<< GAP g3

/-- Squaring is a homomorphism of `ℕ` under multiplication. -/
theorem holds_square : IsMonoidHom (fun n : ℕ => n ^ 2) := by
  -- >>> GAP g4 (gate): n ↦ n ^ 2 respects the structure.
  constructor
  · rfl
  · intro a b
    exact Nat.mul_pow a b 2
  -- <<< GAP g4

/-- Every fixed power is a homomorphism of `ℕ` under multiplication. -/
theorem holds_family (k : ℕ) : IsMonoidHom (fun n : ℕ => n ^ k) := by
  -- >>> GAP g5 (gate): n ↦ n ^ k respects the structure, for every k.
  constructor
  · exact Nat.one_pow k
  · intro a b
    exact Nat.mul_pow a b k
  -- <<< GAP g5

/-- The map that sends everything to `0` is not a homomorphism. -/
theorem kills_zero : ¬ IsMonoidHom (fun _ : ℕ => (0 : ℕ)) := by
  -- >>> GAP g6 (gate): n ↦ 0 does not respect the structure.
  intro h
  obtain ⟨h1, _⟩ := h
  exact absurd h1 (by decide)
  -- <<< GAP g6

/-- The map that moves `2` to `3` and fixes every other number is not a homomorphism. -/
theorem kills_two : ¬ IsMonoidHom (fun n : ℕ => if n = 2 then 3 else n) := by
  -- >>> GAP g7 (gate): this map does not respect the structure.
  intro h
  obtain ⟨_, hm⟩ := h
  have h2 := hm 2 2
  exact absurd h2 (by decide)
  -- <<< GAP g7

/-- Adding one is not a homomorphism of `ℕ` under multiplication. -/
theorem kills_succ : ¬ IsMonoidHom (fun n : ℕ => n + 1) := by
  -- >>> GAP g8 (gate): n ↦ n + 1 does not respect the structure.
  intro h
  obtain ⟨h1, _⟩ := h
  exact absurd h1 (by decide)
  -- <<< GAP g8

/-- A constant map is a homomorphism only if its value is `1`. -/
theorem kills_family (c : ℕ) (hc : c ≠ 1) : ¬ IsMonoidHom (fun _ : ℕ => c) := by
  -- >>> GAP g9 (gate): n ↦ c does not respect the structure when c is not 1.
  intro h
  obtain ⟨h1, _⟩ := h
  exact hc h1
  -- <<< GAP g9

/-- A homomorphism sends a product to the product of the images. -/
theorem respects_mul {M N : Type} [Monoid M] [Monoid N] {f : M → N} (hf : IsMonoidHom f)
    (a b : M) : f (a * b) = f a * f b := by
  -- >>> GAP g10 (gate): read the product rule off your definition.
  obtain ⟨_, hm⟩ := hf
  exact hm a b
  -- <<< GAP g10

/-! ## Part B: your three statements, used -/

/-- The identity map of `ℤ` is a homomorphism for multiplication. -/
theorem id_on_int : IsMonoidHom (fun z : ℤ => z) := by
  -- >>> GAP g11 (gate): use your statement about the identity map.
  exact isMonoidHom_id
  -- <<< GAP g11

/-- Cubing, then squaring, is a homomorphism of `ℕ` under multiplication. -/
theorem cube_then_square : IsMonoidHom (fun n : ℕ => (n ^ 3) ^ 2) := by
  -- >>> GAP g12 (gate): use your statement about composition.
  have h := isMonoidHom_comp (holds_family 3) (holds_family 2)
  exact h
  -- <<< GAP g12

/-- The size of an integer, then its square: a homomorphism from `ℤ` to `ℕ`. -/
theorem natAbs_then_square : IsMonoidHom (fun z : ℤ => z.natAbs ^ 2) := by
  -- >>> GAP g13 (gate): use your statement about composition.
  have h := isMonoidHom_comp isMonoidHom_natAbs (holds_family 2)
  exact h
  -- <<< GAP g13

/-- Squaring a power of a natural number: the order of the two exponents does not matter. -/
theorem square_of_pow (a n : ℕ) : (a ^ n) ^ 2 = (a ^ 2) ^ n := by
  -- >>> GAP g14 (gate): use your statement about powers.
  have h := map_pow_of_isMonoidHom (holds_family 2) a n
  exact h
  -- <<< GAP g14

/-- The size of a power of an integer is the power of its size. -/
theorem natAbs_of_pow (a : ℤ) (n : ℕ) : (a ^ n).natAbs = a.natAbs ^ n := by
  -- >>> GAP g15 (gate): use your statement about powers.
  have h := map_pow_of_isMonoidHom isMonoidHom_natAbs a n
  exact h
  -- <<< GAP g15

end StructuresGate
