-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LoopShapeFixed
The same claim as `demos/LoopNeedsShape.lean`, with one more fact for `simp`: the library lemma
`apply_ite`, used from right to left. What does `apply_ite` say, and why does reading it
backwards help the loop lemma match?
-/
namespace LoopShapeFixed

def countErrors (codes : Array Nat) : Nat := Id.run do
  let mut n := 0
  for c in codes do
    if c ≥ 500 then n := n + 1
  return n

/--
info: apply_ite.{u_1, u_2} {α : Sort u_1} {β : Sort u_2} (f : α → β) (P : Prop) [Decidable P]
  (x y : α) : f (if P then x else y) = if P then f x else f y
-/
#guard_msgs (whitespace := lax) in
#check apply_ite

theorem countErrors_eq_foldl (codes : Array Nat) :
    countErrors codes = codes.toList.foldl (fun n c => if c ≥ 500 then n + 1 else n) 0 := by
  simp [countErrors, ← apply_ite]

end LoopShapeFixed
