-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoWorlds
Lesson 03-01's worked file. Two definitions of "even": `isEven` computes a `Bool`, and `IsEven`
states a `Prop`. One HTTP check, `isSuccess`, computes a `Bool` too. Four claims about fixed values follow,
each proved in one step. Before each proof, read the claim aloud and decide: is it an equation
whose two sides compute to the same value, or another kind of claim? Nothing here relates
`isEven` and `IsEven` for every `n`.
-/
namespace TwoWorlds

/-- `isEven n` computes whether `n` is even: the answer is `true` or `false`. -/
def isEven : Nat → Bool
  | 0 => true
  | 1 => false
  | n + 2 => isEven n

/-- `IsEven n` states that `n` is even: a statement, which may or may not have a proof. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

/-- `isSuccess code` is `true` for the HTTP success codes, 200 to 299. -/
def isSuccess (code : Nat) : Bool := code / 100 == 2

/-- The Bool check: the computation `isEven 4` gives `true`. -/
theorem four_even_bool : isEven 4 = true := by
  rfl -- @at w1 -- @safe

/-- An inequality between two numbers: a claim about fixed values, but not an equation. -/
theorem two_le_ten : 2 ≤ 10 := by
  decide -- @at w2 -- @safe

/-- The claim `2 + 2 = 5` is false. Its Bool form says so, and that can be proved. -/
theorem sum_not_five : decide (2 + 2 = 5) = false := by
  decide -- @at w3 -- @safe

/-- 204 No Content is a success code. -/
theorem ok_204 : isSuccess 204 = true := by
  rfl -- @at w4 -- @safe

end TwoWorlds
