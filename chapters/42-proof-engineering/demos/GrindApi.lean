-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindApi
Lesson 42-02's error: `grind` on a client goal about a sealed `remaining`, with no library lemma
tagged for `grind`. What does `grind` know about `remaining` and `charge` here?
-/
namespace GrindApi

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

namespace Quota

/-- Units left before the limit (0 once the limit is passed). Sealed: clients use `remaining_eq`. -/
@[irreducible] def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

/-- The characterizing lemma: what `remaining` means, stated once by the library. -/
theorem remaining_eq (q : Quota) : q.remaining = q.limit - q.used := by
  unfold remaining
  rfl

/-- A client fact: a charge never increases what remains. -/
theorem charge_remaining_le (q : Quota) (n : Nat) : (q.charge n).remaining ≤ q.remaining := by
  grind

end Quota

end GrindApi
