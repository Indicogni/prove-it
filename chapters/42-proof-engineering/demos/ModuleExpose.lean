-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
module
/-!
# ModuleExpose
Lesson 42-03: a `module` file with a `public section`. What does Lean do with each lemma about
`remaining` below?
-/
public section
namespace ModuleExpose

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

/-- Units left before the limit (0 once the limit is passed). -/
def remaining (q : Quota) : Nat := q.limit - q.used

/--
error: Not a definitional equality: the left-hand side
  remaining q
is not definitionally equal to the right-hand side
  q.limit - q.used

Note: This theorem is exported from the current module. This requires that all definitions that need to be unfolded to prove this theorem must be exposed.
-/
#guard_msgs in
theorem remaining_eq (q : Quota) : remaining q = q.limit - q.used := rfl

/-- The same statement, proved by the tactic `rfl` instead of the term `rfl`. -/
theorem remaining_eq_by (q : Quota) : remaining q = q.limit - q.used := by rfl

/-- The same statement, proved by unfolding `remaining` by name. -/
theorem remaining_eq_unfold (q : Quota) : remaining q = q.limit - q.used := by
  unfold remaining
  rfl

/-- The same definition, with its body exported. -/
@[expose] def remaining' (q : Quota) : Nat := q.limit - q.used

/-- With the body exported, the term `rfl` is accepted. -/
theorem remaining'_eq (q : Quota) : remaining' q = q.limit - q.used := rfl

end ModuleExpose
end
