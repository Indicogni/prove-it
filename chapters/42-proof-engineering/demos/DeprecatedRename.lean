-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DeprecatedRename
Lesson 42-04: version 2 of the quota library renames `remaining_le` to `remaining_le_limit` and
keeps the old name as a deprecated alias. A client written against version 1 still uses the old
name. Does it still build, and what does Lean tell it?
-/
namespace DeprecatedRename

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

/-- Units left before the limit (0 once the limit is passed). -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- The new name, in version 2. -/
theorem remaining_le_limit (q : Quota) : remaining q ≤ q.limit := by
  simp only [remaining]
  omega

/-- The old name, kept for one release so that clients have time to move. -/
@[deprecated remaining_le_limit (since := "2026-12-01")]
theorem remaining_le (q : Quota) : remaining q ≤ q.limit := remaining_le_limit q

/--
warning: `DeprecatedRename.remaining_le` has been deprecated: Use `DeprecatedRename.remaining_le_limit` instead

Hint: Replace the deprecated name:
  remaining_le_̲l̲i̲m̲i̲t̲
-/
#guard_msgs in
/-- A client written against version 1. -/
theorem client_bound (q : Quota) : remaining q ≤ q.limit + 1 := by
  have h := remaining_le q
  omega

/-- The client after the migration: no message. -/
theorem client_bound' (q : Quota) : remaining q ≤ q.limit + 1 := by
  have h := remaining_le_limit q
  omega

end DeprecatedRename
