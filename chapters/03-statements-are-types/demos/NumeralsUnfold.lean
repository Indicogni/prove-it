-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NumeralsUnfold
Lesson 03-03, for a fold. On a numeral, `IsEven` unfolds all the way to `True` or `False`. Does
`even_add_two` then still check which number you give it? And what changes when a file tells Lean
not to unfold `IsEven` any more? Each comment above a command is what Lean printed, locked in by
`#guard_msgs`.
-/
namespace NumeralsUnfold

/-- `IsEven n` states that `n` is even: a statement, which may or may not have a proof. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

theorem even_add_two (n : Nat) : IsEven n → IsEven (n + 2) := fun h => h

theorem even_ten : IsEven 10 := trivial

/-- The "wrong" number 4, and still accepted: `IsEven 4` and `IsEven 10` both unfold to `True`. -/
theorem twelve_with_four : IsEven 12 := even_add_two 4 even_ten

/-- No step at all: `IsEven 10` and `IsEven 12` both unfold to `True`. -/
theorem twelve_from_ten : IsEven 12 := even_ten

-- From here on Lean may not unfold `IsEven`, so only the facts above prove it.
attribute [irreducible] IsEven

/-- With the right number, the step still checks: no unfolding is needed. -/
theorem twelve_by_step : IsEven 12 := even_add_two _ even_ten

/--
error: Type mismatch
  even_ten
has type
  IsEven 10
but is expected to have type
  IsEven 12
-/
#guard_msgs in
theorem twelve_no_step : IsEven 12 := even_ten

end NumeralsUnfold
