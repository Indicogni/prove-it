-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HornerLoop
Horner's rule as a loop. A polynomial is given by its coefficients, the highest power first, so
`[1, 2, 3]` stands for x² + 2x + 3. Each pass multiplies the running value by `x` and adds the
next coefficient. Which term of which sequence does `acc` name after each pass?
-/
namespace HornerLoop

/-- The value at `x` of the polynomial with coefficients `coeffs`, the highest power first. -/
def evalPoly (coeffs : List Nat) (x : Nat) : Nat := Id.run do
  let mut acc := 0
  for c in coeffs do
    acc := acc * x + c
  return acc

#eval evalPoly [1] 10 -- @at acc1
#eval evalPoly [1, 2] 10 -- @at acc2
#eval evalPoly [1, 2, 3] 10 -- @at tens
#eval evalPoly [2, 0, 1] 3 -- @at three

#guard evalPoly [1, 2, 3] 10 == 1 * 10 ^ 2 + 2 * 10 + 3
#guard evalPoly [2, 0, 1] 3 == 2 * 3 ^ 2 + 0 * 3 + 1
#guard evalPoly [] 7 == 0

end HornerLoop
