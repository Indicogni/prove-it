-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# ClassicalDecidable
Lesson 03-01, for a fold. `open Classical` (lesson 05-06) makes an instance of `Decidable P`
available for every statement `P`. Does `decide` then prove `IsEven 4`? Each comment above a
command is what Lean printed, locked in by `#guard_msgs`.
-/
namespace ClassicalDecidable

/-- `IsEven n` states that `n` is even: a statement, which may or may not have a proof. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

open Classical in
/-- info: propDecidable (IsEven 4) -/
#guard_msgs in
#synth Decidable (IsEven 4)

open Classical in
/--
error: Tactic `decide` failed to reduce
  @decide (IsEven 4) (propDecidable (IsEven 4))
to `true` or `false`.

After unfolding the instance `propDecidable`, reduction got stuck at
  choice ⋯

Hint: Reduction got stuck on `choice`, which indicates that a `Decidable` instance is defined using classical reasoning, proving an instance exists rather than giving a concrete construction. The `decide` tactic works by evaluating a decision procedure via reduction, and it cannot make progress with such instances. This can occur due to the `open scoped Classical` command, which enables the instance `propDecidable`.
-/
#guard_msgs in
example : IsEven 4 := by
  decide

end ClassicalDecidable
