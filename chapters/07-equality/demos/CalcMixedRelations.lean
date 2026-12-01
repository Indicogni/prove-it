-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CalcMixedRelations
A `calc` chain whose links are not all equations: an `=` link, a `<` link and a `≤` link. What
does the whole chain prove?
-/
namespace CalcMixedRelations

example (a b c d : Nat) (h1 : a = b) (h2 : b < c) (h3 : c ≤ d) : a < d := by
  calc a = b := h1
    _ < c := h2
    _ ≤ d := h3

end CalcMixedRelations
