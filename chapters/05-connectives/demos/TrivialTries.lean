-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TrivialTries
Lesson 05-03 :::deeper note on `trivial` (lesson 03-02): it tries a short list of closing moves,
`contradiction` among them, so it closes a goal whenever the clash already sits in the context.
None of its moves applies a hypothesis to an argument, so when the clash is only the end of a
rule, every move fails, and the message is the failure of the last move it tried, `assumption`.
Outputs pinned with `#guard_msgs`; `TrivialOrder.lean` shows the order of the moves.
-/
namespace TrivialTries

-- The clash `hp` beside `hnp` is in the context, so `trivial` closes any goal, with no message.
#guard_msgs in
theorem clash_closes (p q : Prop) (hp : p) (hnp : ¬p) : q := by
  trivial

/--
error: Tactic `assumption` failed

suspended canEdit : Prop
hSuspended : suspended
hEdit : canEdit
suspendRule : suspended → ¬canEdit
⊢ False
-/
#guard_msgs in
theorem rule_not_applied (suspended canEdit : Prop) (hSuspended : suspended) (hEdit : canEdit)
    (suspendRule : suspended → ¬canEdit) : False := by
  trivial

end TrivialTries
