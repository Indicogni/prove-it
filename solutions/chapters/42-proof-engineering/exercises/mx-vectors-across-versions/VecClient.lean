-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import VecLib
/-!
# VecClient
Two client facts about the vector library `VecLib`. `./prove check 42-mx` runs this file against
version 1 and version 2 of the library; the proofs must pass against both. The file says nothing
about any vector operation other than `map`.
-/
namespace VecClient

open VecLib

-- >>> GAP helpers (optional): your own lemmas.
/-- The length fact, proved from the definition of `toList`, which both versions share. -/
theorem length_of_toList {α : Type} {n : Nat} (xs : Vec α n) : xs.toList.length = n := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp only [Vec.toList, List.length_cons, ih]
-- <<< GAP helpers

/-- Mapping keeps the length of the list. -/
theorem map_toList_length {α β : Type} {n : Nat} (f : α → β) (xs : Vec α n) :
    (xs.map f).toList.length = n := by
  -- >>> GAP g1 (mixed): a proof that passes against both versions of `VecLib`.
  exact length_of_toList (xs.map f)
  -- <<< GAP g1

/-- Two maps, read as a list. -/
theorem toList_map_map {α β γ : Type} {n : Nat} (f : α → β) (g : β → γ) (xs : Vec α n) :
    ((xs.map f).map g).toList = (xs.toList.map f).map g := by
  -- >>> GAP g2 (mixed): a proof that passes against both versions of `VecLib`.
  rw [Vec.toList_map, Vec.toList_map]
  -- <<< GAP g2

end VecClient
