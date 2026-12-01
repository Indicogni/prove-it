-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EuclidRefused
Euclid's algorithm: replace `(a, b)` by `(b, a % b)` until `b` is 0. The remainder `a % b` is
smaller than `b` at every call, so the walk ends. The definition has no `termination_by` and no
`decreasing_by`. Does Lean see that it ends?
-/
namespace EuclidRefused

/-- The greatest common divisor of `a` and `b`, by Euclid's algorithm. -/
def euclid (a b : Nat) : Nat :=
  if b = 0 then a else euclid b (a % b)

end EuclidRefused
