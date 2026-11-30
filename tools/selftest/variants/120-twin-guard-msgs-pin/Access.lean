-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Access
Selftest twin gate: a supplied type with two constructors (Lean generates `Role.ctorIdx` with
`@[implemented_by]`, which the hidden-check guard accepts as course text), and a hidden fragment
that pins one theorem's axioms with `#guard_msgs` under a `-- @lesson` tag.
-/
namespace Access

/-- Two roles. -/
inductive Role where
  | admin
  | guest

/-- Who may edit: admins only. -/
def mayEdit : Role → Prop
  | Role.admin => True
  | Role.guest => False

-- >>> GAP g1 (core): a guest's edit right is `False`; use no classical step.
theorem guest_cannot (h : mayEdit Role.guest) : False := by
  exact Classical.byContradiction fun hn => hn h
-- <<< GAP g1

-- >>> GAP g2 (core): any proposition or its negation, a classical law.
theorem decide_any (p : Prop) : p ∨ ¬p := by
  exact Classical.em p
-- <<< GAP g2

end Access
