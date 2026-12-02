-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ImageInter.Hidden
open ImageInter

/-- The statement the docstring promises, with the same arguments in the same order: this check
fails unless the theorem states it. -/
-- @lesson 32-03
theorem image_inter_eq {α β : Type*} (f : α → β) (hf : Function.Injective f) (s t : Set α) :
    f '' (s ∩ t) = f '' s ∩ f '' t :=
  image_inter_of_injective f hf s t

end ImageInter.Hidden
