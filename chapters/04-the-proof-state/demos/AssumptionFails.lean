-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AssumptionFails
Lesson 04-03. `assumption` looks through the context for a hypothesis whose type is the goal. What
does it say when there is none? The message is pinned below with `#guard_msgs`.
-/
namespace AssumptionFails

theorem may_view (member canView : Prop) (viewRule : member → canView) (hMember : member) :
    canView := by
  apply viewRule
  assumption

/--
error: Tactic `assumption` failed

member canView : Prop
viewRule : member → canView
hMember : member
⊢ canView
-/
#guard_msgs in
theorem may_view_too_soon (member canView : Prop) (viewRule : member → canView)
    (hMember : member) : canView := by
  assumption

end AssumptionFails
