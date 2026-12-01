-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoWorldsSteps
Lesson 03-01's LAB. Unfold `isEven 4`, `IsEven 4` and `IsEven 3` one equation of the definition
at a time. Each `example` says that one line unfolds to the next, and Lean checks it with `rfl`.
Where does each chain stop, and is the last line a value or a statement?
-/
namespace TwoWorldsSteps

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

-- The Bool check: isEven 4
example : isEven 4 = isEven 2 := rfl
example : isEven 2 = isEven 0 := rfl
example : isEven 0 = true := rfl

-- The parity statement: IsEven 4
example : IsEven 4 = IsEven 2 := rfl
example : IsEven 2 = IsEven 0 := rfl
example : IsEven 0 = True := rfl

-- The parity statement: IsEven 3
example : IsEven 3 = IsEven 1 := rfl
example : IsEven 1 = False := rfl

end TwoWorldsSteps
