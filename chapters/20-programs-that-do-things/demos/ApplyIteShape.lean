-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ApplyIteShape
The claim of `demos/LoopShapeFixed.lean`, taken in two steps: first `simp only` unfolds
`countErrors` and uses `apply_ite` from right to left, and nothing else; then `simp` finishes.
What does the loop body look like between the two steps, and which library lemma can match it?
-/
namespace ApplyIteShape

def countErrors (codes : Array Nat) : Nat := Id.run do
  let mut n := 0
  for c in codes do
    if c ≥ 500 then n := n + 1
  return n

theorem countErrors_eq_foldl (codes : Array Nat) :
    countErrors codes = codes.toList.foldl (fun n c => if c ≥ 500 then n + 1 else n) 0 := by
  simp only [countErrors, ← apply_ite] -- @at s1
  simp -- @at s2

end ApplyIteShape
