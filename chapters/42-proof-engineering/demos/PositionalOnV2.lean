-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PositionalOnV2
Lesson 42-01: a proof that handles the cases of `Event` by position, written against version 1
(two kinds of event) and run against version 2, which adds `refund` between them. Where does Lean
report the change, and which case does it name?
-/
namespace PositionalOnV2

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

-- Version 1 of the library: two kinds of event.
namespace V1

/-- What can happen to a quota. -/
inductive Event where
  | charge (n : Nat)
  | reset

/-- The quota after an event. -/
def apply : Event → Quota → Quota
  | .charge n, q => ⟨q.used + n, q.limit⟩
  | .reset, q => ⟨0, q.limit⟩

/-- No event changes the limit; one bullet per case, in order. -/
theorem limit_apply (e : Event) (q : Quota) : (apply e q).limit = q.limit := by
  cases e
  · rfl
  · rfl

end V1

-- Version 2 of the library: `refund` is new, between the two.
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

/-- The same proof text, against version 2. -/
theorem limit_apply (e : Event) (q : Quota) : (apply e q).limit = q.limit := by
  cases e -- @at p1
  · rfl -- @at p2
  · rfl -- @at p3

end V2

end PositionalOnV2
