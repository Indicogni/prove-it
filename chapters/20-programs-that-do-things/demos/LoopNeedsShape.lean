-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LoopNeedsShape
`countErrors` counts the server errors (status 500 and above) in a batch of response codes, with
a `for` loop whose body is an `if`. The claim: the loop computes the same number as a left fold
with the same step. `simp [sumArr]` turned the hook's loop into a fold. Does `simp [countErrors]`
do the same here? If not, what is left?
-/
namespace LoopNeedsShape

def countErrors (codes : Array Nat) : Nat := Id.run do
  let mut n := 0
  for c in codes do
    if c ≥ 500 then n := n + 1
  return n

theorem countErrors_eq_foldl (codes : Array Nat) :
    countErrors codes = codes.toList.foldl (fun n c => if c ≥ 500 then n + 1 else n) 0 := by
  simp [countErrors]

end LoopNeedsShape
