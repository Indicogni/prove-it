-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IffGoals
Two Lean behaviours lesson 05-04 relies on. First, `constructor` on a goal `p ↔ q` leaves two
goals with the case tags `mp` and `mpr` (anchor `a1`), which `case` can target by name.
Second (misconception M25, revisited): a tactic on its own acts on the first goal only, so after
`constructor` an `intro` touches `mp` and leaves `mpr` alone (anchor `b2`), while
`constructor <;> intro h` runs `intro h` on every goal `constructor` produced (anchor `c1`).
Third: `<;>` runs the same step on every goal, so a step that fits only one of them fails;
`constructor <;> exact needRule` is refused on the `mpr` goal (pinned with `#guard_msgs`; the
sidecar expects the synthetic `sorry` that error recovery leaves).
-/
namespace IffGoals

theorem named_goals (p q : Prop) (hpq : p → q) (hqp : q → p) : p ↔ q := by
  constructor -- @at a1 -- @safe
  case mp => exact hpq -- @at a2 -- @safe
  case mpr => exact hqp -- @at a3 -- @safe

theorem first_goal_only (p q : Prop) (hpq : p → q) (hqp : q → p) : p ↔ q := by
  constructor -- @at b1 -- @safe
  intro hp -- @at b2 -- @safe
  exact hpq hp -- @at b3 -- @safe
  intro hq -- @at b4 -- @safe
  exact hqp hq -- @at b5 -- @safe

theorem every_goal (p q : Prop) (hpq : p → q) (hqp : q → p) : p ↔ q := by
  constructor <;> intro h -- @at c1 -- @safe
  · exact hpq h -- @at c2 -- @safe
  · exact hqp h -- @at c3 -- @safe

/--
error: Type mismatch
  needRule
has type
  canEdit → owner ∨ editor
but is expected to have type
  owner ∨ editor → canEdit
-/
#guard_msgs in
theorem same_step_both (owner editor canEdit : Prop) (grantRule : owner ∨ editor → canEdit)
    (needRule : canEdit → owner ∨ editor) : canEdit ↔ owner ∨ editor := by
  constructor <;> exact needRule

end IffGoals
