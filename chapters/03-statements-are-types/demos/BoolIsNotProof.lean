-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BoolIsNotProof
Lesson 03-02. `fourIsEven` computes `true`. Can a `Bool` that is `true` serve as the proof that
4 is even? Check the file and read the message: it names two different kinds of type.
-/
namespace BoolIsNotProof

/-- `isEven n` computes whether `n` is even. -/
def isEven : Nat → Bool
  | 0 => true
  | 1 => false
  | n + 2 => isEven n

/-- `IsEven n` states that `n` is even. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

/-- The check behind the claim: `#eval fourIsEven` prints `true`. -/
def fourIsEven : Bool := isEven 4

theorem even_four : IsEven 4 := fourIsEven

end BoolIsNotProof
