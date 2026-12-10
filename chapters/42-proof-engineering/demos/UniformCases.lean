-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# UniformCases
Lesson 42-01: one proof text, `cases e <;> exact Nat.le_refl q.limit`, run against version 1
of `Event` (two kinds of event) and version 2 (three). `<;>` runs the `exact` step on every goal
`cases` made, however many there are. Does the same text pass against both?
-/
namespace UniformCases

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

-- Version 1: two kinds of event.
namespace V1

/-- What can happen to a quota. -/
inductive Event where
  | charge (n : Nat)
  | reset

/-- The quota after an event. -/
def apply : Event → Quota → Quota
  | .charge n, q => ⟨q.used + n, q.limit⟩
  | .reset, q => ⟨0, q.limit⟩

end V1

-- Version 2: a refund event, added between the two.
namespace V2

/-- What can happen to a quota. -/
inductive Event where
  | charge (n : Nat)
  | refund (n : Nat)
  | reset

/-- The quota after an event. -/
def apply : Event → Quota → Quota
  | .charge n, q => ⟨q.used + n, q.limit⟩
  | .refund n, q => ⟨q.used - n, q.limit⟩
  | .reset, q => ⟨0, q.limit⟩

end V2

-- The same proof text against version 1: no message.
#guard_msgs in
open V1 in
theorem limit_le_apply_v1 (e : Event) (q : Quota) : q.limit ≤ (apply e q).limit := by
  cases e <;> exact Nat.le_refl q.limit

-- The same proof text against version 2: no message.
#guard_msgs in
open V2 in
theorem limit_le_apply_v2 (e : Event) (q : Quota) : q.limit ≤ (apply e q).limit := by
  cases e <;> exact Nat.le_refl q.limit

end UniformCases
