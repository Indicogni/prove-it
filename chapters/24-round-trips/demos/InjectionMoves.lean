-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InjectionMoves
Lesson 24-03: `injection` on equations between constructor applications. A decoder's answer is
wrapped in `some`, a pair and a list cell. When two such values are equal, what can you conclude
about the parts? And what if the two sides start with different constructors? `cases` (08-06)
also takes such an equation apart: what does it leave?
-/
namespace InjectionMoves

theorem parts_of_some_pair (a c : List UInt8) (b d : List UInt8)
    (h : some (a, b) = some (c, d)) : a = c ∧ b = d := by
  injection h with hpair -- @at peelSome
  injection hpair with hac hbd -- @at peelPair
  exact ⟨hac, hbd⟩ -- @at done1

theorem tail_of_cons (x y : UInt8) (xs ys : List UInt8) (h : x :: xs = y :: ys) :
    xs.length = ys.length := by
  injection h with hxy hxs -- @at peelCons
  rw [hxs] -- @at done2

theorem some_ne_none (p : List UInt8) (h : some p = none) : 1 = 2 := by
  injection h -- @at clash

theorem cases_on_some (a b : List UInt8) (h : some a = some b) : a = b := by
  cases h -- @at casesSome
  rfl -- @at done3

end InjectionMoves
