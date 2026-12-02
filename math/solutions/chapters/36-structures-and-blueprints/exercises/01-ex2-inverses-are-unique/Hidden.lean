-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace InversesAreUnique.Hidden
open InversesAreUnique

/-- Your `inv_unique`, applied to two elements the file does not name. -/
-- @lesson 36-01
theorem inv_unique_check {G : Type} [MyGroup G] (a b : G) (h : a * b = 1) : b = a⁻¹ := by
  first
    | exact (inv_unique a b h).symm
    | exact inv_unique a b h
    | exact (inv_unique h).symm
    | exact inv_unique h

end InversesAreUnique.Hidden
