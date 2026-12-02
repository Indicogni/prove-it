-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib

/-!
# RealEqualityIsAProp
Lesson 03-01, `:::from-math` live link (optional, ungraded). An equation between real numbers is
a statement, of type `Prop`, as `2 + 2 = 4` on `Nat` is. Mathlib proves this one with `norm_num`,
a tactic that reasons about numerals. `decide` does not prove it: Mathlib's `Decidable` instance
for `=` on `ℝ` is classical, so reduction stops at `Classical.choice` and there is no procedure
to run. Each comment above a command is what Lean printed, locked in by `#guard_msgs`.
-/
namespace RealEqualityIsAProp

/-- info: 2 + 2 = 4 : Prop -/
#guard_msgs in
#check ((2 : ℝ) + 2 = 4)

theorem two_add_two : (2 : ℝ) + 2 = 4 := by
  -- Replace `norm_num` with `decide` and read the message.
  norm_num

/--
error: Tactic `decide` failed to reduce
  @decide (2 + 2 = 4) ((2 + 2).decidableEq 4)
to `true` or `false`.

After unfolding the instances `Classical.propDecidable`, `LinearOrder.toDecidableEq`, and `Real.decidableEq`, reduction got stuck at
  Classical.choice ⋯

Hint: Reduction got stuck on `Classical.choice`, which indicates that a `Decidable` instance is defined using classical reasoning, proving an instance exists rather than giving a concrete construction. The `decide` tactic works by evaluating a decision procedure via reduction, and it cannot make progress with such instances. This can occur due to the `open scoped Classical` command, which enables the instance `Classical.propDecidable`.
-/
#guard_msgs in
example : (2 : ℝ) + 2 = 4 := by
  decide

end RealEqualityIsAProp
