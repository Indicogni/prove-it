-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
import Mathlib.Tactic.Ring
/-!
# SetsAndFunctions
Gate 32: five laws about maps, and one relation you define from prose. Three laws are about maps
only, with no set in sight: composing two one-to-one maps, Cantor's diagonal argument for maps
into `α → Bool`, and a left inverse of an onto map. Two are equations of sets: the image of a
union, and the image of a set cut down by a preimage. The relation is "equal up to sign" on the
integers; you write its definition, and the theorems below it test that definition on numbers
whose answer you know.
-/
namespace SetsAndFunctions

/-- Two integers are equal up to sign when one is the other or its negative. -/
-- >>> GAP s1 (gate): define "a and b are equal up to sign" for two integers.
def UpToSign (a b : Int) : Prop :=
  a = b ∨ a = -b
-- <<< GAP s1

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
axiom comp_inj {α β γ : Type*} (f : α → β) (g : β → γ) :
    Function.Injective f → Function.Injective g → Function.Injective (g ∘ f)
-- <<< GAP helpers

/-! ## Five laws about maps and sets -/

/-- Law 1. Composing two one-to-one maps gives a one-to-one map. -/
theorem comp_injective {α β γ : Type*} (f : α → β) (g : β → γ) (hf : Function.Injective f)
    (hg : Function.Injective g) : Function.Injective (g ∘ f) := by
  -- >>> GAP g1 (gate): two inputs with the same value under g ∘ f are equal.
  exact comp_inj f g hf hg
  -- <<< GAP g1

/-- Law 2. The image of a union is the union of the images. -/
theorem image_union {α β : Type*} (f : α → β) (s t : Set α) :
    f '' (s ∪ t) = f '' s ∪ f '' t := by
  -- >>> GAP g2 (gate): the two sets have the same elements.
  ext y
  constructor
  · rintro ⟨x, hx | hx, rfl⟩
    · exact Or.inl ⟨x, hx, rfl⟩
    · exact Or.inr ⟨x, hx, rfl⟩
  · rintro (⟨x, hx, rfl⟩ | ⟨x, hx, rfl⟩)
    · exact ⟨x, Or.inl hx, rfl⟩
    · exact ⟨x, Or.inr hx, rfl⟩
  -- <<< GAP g2

/-- Law 3. Cut `s` down to the points that `f` sends into `t`, then take the image: you get the
image of `s` cut down to `t`. -/
theorem image_inter_preimage {α β : Type*} (f : α → β) (s : Set α) (t : Set β) :
    f '' (s ∩ f ⁻¹' t) = f '' s ∩ t := by
  -- >>> GAP g3 (gate): the two sets have the same elements.
  ext y
  constructor
  · rintro ⟨x, ⟨hs, ht⟩, rfl⟩
    exact ⟨⟨x, hs, rfl⟩, ht⟩
  · rintro ⟨⟨x, hs, rfl⟩, ht⟩
    exact ⟨x, ⟨hs, ht⟩, rfl⟩
  -- <<< GAP g3

/-- Law 4. No map from `α` to the Boolean-valued functions on `α` reaches all of them. -/
theorem cantor_bool {α : Type*} (f : α → α → Bool) : ¬ Function.Surjective f := by
  -- >>> GAP g4 (gate): build a function that f misses.
  intro hf
  obtain ⟨a, ha⟩ := hf (fun x => !(f x x))
  have h : f a a = !(f a a) := congrArg (fun g => g a) ha
  revert h
  cases f a a
  · decide
  · decide
  -- <<< GAP g4

/-- Law 5. If `g` undoes `f` at every point and `f` is onto, then `f` undoes `g` too. -/
theorem rightInverse_of_leftInverse {α β : Type*} (f : α → β) (g : β → α)
    (h : ∀ x, g (f x) = x) (hf : Function.Surjective f) : ∀ y, f (g y) = y := by
  -- >>> GAP g5 (gate): every y is f of something; follow it through g and back.
  intro y
  obtain ⟨x, rfl⟩ := hf y
  rw [h x]
  -- <<< GAP g5

/-! ## Your relation, tested -/

/-- 3 and -3 are equal up to sign. -/
theorem holds_ref : UpToSign 3 (-3) := by
  -- >>> GAP g6 (gate): 3 and -3 are equal up to sign.
  unfold UpToSign
  omega
  -- <<< GAP g6

/-- 3 and 4 are not. -/
theorem kills_m1 : ¬ UpToSign 3 4 := by
  -- >>> GAP g7 (gate): 3 and 4 are not equal up to sign.
  unfold UpToSign
  omega
  -- <<< GAP g7

/-- 4 and 4 are. -/
theorem holds_same : UpToSign 4 4 := by
  -- >>> GAP g8 (gate): 4 and 4 are equal up to sign.
  unfold UpToSign
  omega
  -- <<< GAP g8

/-- 3 and 5 are not, although both are odd. -/
theorem kills_m2 : ¬ UpToSign 3 5 := by
  -- >>> GAP g9 (gate): 3 and 5 are not equal up to sign.
  unfold UpToSign
  omega
  -- <<< GAP g9

/-- 2 and -6 are not, although one divides the other. -/
theorem kills_m3 : ¬ UpToSign 2 (-6) := by
  -- >>> GAP g10 (gate): 2 and -6 are not equal up to sign.
  unfold UpToSign
  omega
  -- <<< GAP g10

/-- Every integer and its negative are equal up to sign. -/
theorem holds_family (n : ℤ) : UpToSign n (-n) := by
  -- >>> GAP g11 (gate): n and -n are equal up to sign.
  unfold UpToSign
  omega
  -- <<< GAP g11

/-- No integer and the next one are. -/
theorem kills_family (n : ℤ) : ¬ UpToSign n (n + 1) := by
  -- >>> GAP g12 (gate): n and n + 1 are not equal up to sign.
  unfold UpToSign
  omega
  -- <<< GAP g12

/-- Equal up to sign is an equivalence relation: reflexive, symmetric and transitive. -/
theorem equiv : Equivalence UpToSign := by
  -- >>> GAP g13 (gate): prove the three properties.
  constructor
  · intro x
    unfold UpToSign
    omega
  · intro x y h
    unfold UpToSign at *
    omega
  · intro x y z hxy hyz
    unfold UpToSign at *
    omega
  -- <<< GAP g13

/-- Two integers that are equal up to sign have the same square. -/
theorem sound (a b : Int) (h : UpToSign a b) : a * a = b * b := by
  -- >>> GAP g14 (gate): integers equal up to sign have equal squares.
  unfold UpToSign at h
  rcases h with h | h
  · rw [h]
  · rw [h]
    ring
  -- <<< GAP g14

end SetsAndFunctions
