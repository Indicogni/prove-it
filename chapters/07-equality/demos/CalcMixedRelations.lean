-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CalcMixedRelations
`calc` chains whose links are not all equations. The first joins an `=` link, a `<` link and a
`≤` link, with the hypotheses as reasons: the whole chain proves `<`. The second joins an `=` link
and a `≤` link whose reason is `omega`: the link is not the hypothesis `h`, but it is linear and
`h` is in the context.
-/
namespace CalcMixedRelations

example (a b c d : Nat) (h1 : a = b) (h2 : b < c) (h3 : c ≤ d) : a < d := by
  calc a = b := h1
    _ < c := h2
    _ ≤ d := h3

example (x y : Nat) (h : x ≤ y) : x + x ≤ 2 * y := by
  calc x + x
      = 2 * x := by omega
    _ ≤ 2 * y := by omega

end CalcMixedRelations
