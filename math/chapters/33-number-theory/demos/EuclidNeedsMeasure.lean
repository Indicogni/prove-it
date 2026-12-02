-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# EuclidNeedsMeasure
Euclid's algorithm: replace the pair `(a, b)` by `(b, a % b)` until `b` is `0`. The remainder
`a % b` is smaller than `b` at every call, so the walk ends. The definition says nothing more
than that. Does Lean accept it?
-/
namespace EuclidNeedsMeasure

/-- The greatest common divisor of `a` and `b`, by Euclid's algorithm. -/
def euclid (a b : ℕ) : ℕ :=
  if b = 0 then a else euclid b (a % b)

end EuclidNeedsMeasure
