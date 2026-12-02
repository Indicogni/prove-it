-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# ImagePreimage
Stretch exercise for lesson 32-03: go back along `f` with the preimage, then forward with the
image. For a surjective `f` you land on `t` again. The witness at the end applies the theorem to one
surjective map, so its hypothesis can hold.
-/
namespace ImagePreimage

-- >>> GAP helpers (stretch): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- For a surjective `f`, the image of the preimage of `t` is `t` itself. -/
theorem image_preimage_of_surjective {α β : Type*} (f : α → β) (hf : Function.Surjective f)
    (t : Set β) : f '' (f ⁻¹' t) = t := by
  -- >>> GAP g1 (stretch): compare the two sides at one point y; both directions are needed.
  ext y
  constructor
  · rintro ⟨x, hx, rfl⟩
    exact hx
  · intro hy
    obtain ⟨x, rfl⟩ := hf y
    exact ⟨x, hy, rfl⟩
  -- <<< GAP g1

/-- Witness: the identity map on `ℕ` is surjective, and the theorem applies to it. -/
theorem image_preimage_witness :
    (fun n : ℕ => n) '' ((fun n : ℕ => n) ⁻¹' {3}) = {3} :=
  image_preimage_of_surjective (fun n : ℕ => n) (fun b => ⟨b, rfl⟩) {3}

end ImagePreimage
