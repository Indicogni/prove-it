-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# ImageInter
Warm-up for lesson 32-03: chase one element through an image, and one through a preimage. Two
worked proofs show the moves; each GAP asks for the same moves on a changed statement. Nothing here
says whether either inclusion can be reversed.
-/
namespace ImageInter

/-- Worked: an image grows when the set grows. Take a point `f x` of the image of `s`; the same
`x` lies in `s ∪ t`. -/
theorem image_sub_image_union {α β : Type*} (f : α → β) (s t : Set α) :
    f '' s ⊆ f '' (s ∪ t) := by
  rintro y ⟨x, hx, rfl⟩
  exact ⟨x, Or.inl hx, rfl⟩

/-- The image of an intersection lies in the intersection of the images. -/
theorem image_inter_sub {α β : Type*} (f : α → β) (s t : Set α) :
    f '' (s ∩ t) ⊆ f '' s ∩ f '' t := by
  -- >>> GAP g1 (warm-up): a point f x with x in s ∩ t is in both images.
  rintro y ⟨x, ⟨hs, ht⟩, rfl⟩
  exact ⟨⟨x, hs, rfl⟩, ⟨x, ht, rfl⟩⟩
  -- <<< GAP g1

/-- Worked: the preimage of a union is the union of the preimages. Both sides of each membership
are the same statement, so each direction is `fun h => h`. -/
theorem preimage_union_eq {α β : Type*} (f : α → β) (u v : Set β) :
    f ⁻¹' (u ∪ v) = f ⁻¹' u ∪ f ⁻¹' v := by
  ext x
  exact ⟨fun h => h, fun h => h⟩

/-- Every point of `s` is sent into the image of `s`: `s` lies in the preimage of its image. -/
theorem sub_preimage_image {α β : Type*} (f : α → β) (s : Set α) :
    s ⊆ f ⁻¹' (f '' s) := by
  -- >>> GAP g2 (warm-up): take a point x of s; its value f x is in the image of s.
  intro x hx
  exact ⟨x, hx, rfl⟩
  -- <<< GAP g2

end ImageInter
