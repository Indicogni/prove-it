-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaProducts
`omega` proves facts about `+`, `-`, comparisons, and multiplication by a fixed number. Here it
is asked whether `x * y = y * x`, a product of two variables. What does it see in this goal?
-/
namespace OmegaProducts

example (x y : Nat) : x * y = y * x := by
  omega

end OmegaProducts
