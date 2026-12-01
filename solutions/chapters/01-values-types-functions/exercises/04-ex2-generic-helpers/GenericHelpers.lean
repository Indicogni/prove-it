-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GenericHelpers
Two small helpers that work for values of any type, the kind a library keeps for everyone. Each
signature is supplied; you write the body after `:=`. The hidden checks call each helper at two
different types.
-/
namespace GenericHelpers

/-- `pickIf b x y` is `x` when `b` is `true` and `y` when `b` is `false`, for values of any type
`α`. -/
def pickIf {α : Type} (b : Bool) (x y : α) : α :=
  -- >>> GAP g1 (core): x when b is true, y when b is false
  if b then x else y
  -- <<< GAP g1

/-- `flipArgs f` is the function `f` with its two arguments taken in the other order:
`flipArgs f b a` is `f a b`. `β` is read "beta" and `γ` "gamma"; with `α` they are three types
that may differ. -/
def flipArgs {α β γ : Type} (f : α → β → γ) : β → α → γ :=
  -- >>> GAP g2 (core): a function of b and a that returns f a b
  fun b a => f a b
  -- <<< GAP g2

end GenericHelpers
