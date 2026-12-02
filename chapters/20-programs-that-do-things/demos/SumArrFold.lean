-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumArrFold
The hook's loop, and a claim about it: `sumArr a` is a left fold of `+` over the array's list,
starting from 0. Can `simp` prove it once it may unfold `sumArr`? Which library lemma about
`forIn` would it need, and what shape of loop body does that lemma ask for?
-/
namespace SumArrFold

def sumArr (a : Array Nat) : Nat := Id.run do
  let mut s := 0
  for x in a do s := s + x
  return s

theorem sumArr_fold (a : Array Nat) : sumArr a = a.toList.foldl (· + ·) 0 := by
  simp [sumArr]

/--
info: Array.forIn_pure_yield_eq_foldl.{u_1, u_2, u_3} {m : Type u_1 → Type u_2} {α : Type u_3}
  {β : Type u_1} [Monad m] [LawfulMonad m] {xs : Array α} (f : α → β → β) (init : β) :
  (forIn xs init fun a b => pure (ForInStep.yield (f a b))) =
    pure (Array.foldl (fun b a => f a b) init xs)
-/
#guard_msgs (whitespace := lax) in
#check Array.forIn_pure_yield_eq_foldl

end SumArrFold
