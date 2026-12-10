-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SealedRfl
Lesson 42-02's error: a client proves a closed fact about a sealed `remaining` with `rfl`, the way
it did before the library sealed the definition. What does Lean say, and what should the client
write instead?
-/
namespace SealedRfl

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

namespace Quota

/-- Units left before the limit (0 once the limit is passed). Sealed: clients use `remaining_eq`. -/
@[irreducible] def remaining (q : Quota) : Nat := q.limit - q.used

/-- The characterizing lemma: what `remaining` means, stated once by the library. -/
theorem remaining_eq (q : Quota) : q.remaining = q.limit - q.used := by
  unfold remaining
  rfl

/-- A client's closed fact, proved by computation. -/
theorem remaining_small : (Quota.mk 2 5).remaining = 3 := by
  rfl

end Quota

end SealedRfl
