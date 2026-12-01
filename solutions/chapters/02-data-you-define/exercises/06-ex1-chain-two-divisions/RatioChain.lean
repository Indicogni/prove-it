-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RatioChain
Two divisions, then a third that divides their results. Any division by zero has no result, so
the whole chain has none. You write the chain; you write no proof.
-/
namespace RatioChain

/-- Divide, or give `none` when the divisor is zero. Division of natural numbers rounds down. -/
def safeDiv (a b : Nat) : Option Nat := if b == 0 then none else some (a / b)

-- To try your answer, add a line such as
--   #eval ratioOfRatios 100 5 10 2
-- in the playground or in a scratch copy of this file, and read Lean's answer beside it. Delete every
-- line you added outside the GAPs before you run `./prove check`: it refuses edits outside them.

/-- `(a / b) / (c / d)`, or `none` if any of the three divisions has a zero divisor. -/
def ratioOfRatios (a b c d : Nat) : Option Nat :=
  -- >>> GAP g1 (warm-up): a do block: divide a by b, then c by d, then the first result by the second
  do
    let x ← safeDiv a b
    let y ← safeDiv c d
    safeDiv x y
  -- <<< GAP g1

end RatioChain
