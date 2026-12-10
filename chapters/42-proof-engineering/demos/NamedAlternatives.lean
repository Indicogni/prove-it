-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NamedAlternatives
Lesson 42-01: the quota library's `Event` type gains a constructor in version 2. A proof that
handles the cases by position and a proof that names them are both run against version 2.
Where does each one report the change?
-/
namespace NamedAlternatives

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

open V1 in
/-- No event changes the limit; the cases handled by position. -/
theorem limit_apply (e : Event) (q : Quota) : (apply e q).limit = q.limit := by
  cases e
  · rfl
  · rfl

open V1 in
/-- The same, with the cases named. -/
theorem limit_apply' (e : Event) (q : Quota) : (apply e q).limit = q.limit := by
  cases e with
  | charge n => rfl
  | reset => rfl

-- The positional proof against version 2.
/--
error: unsolved goals
case reset
q : Quota
⊢ (apply Event.reset q).limit = q.limit
-/
#guard_msgs in
open V2 in
example (e : Event) (q : Quota) : (apply e q).limit = q.limit := by
  cases e
  · rfl
  · rfl

-- The named proof against version 2.
/--
error: Alternative `refund` has not been provided
-/
#guard_msgs in
open V2 in
example (e : Event) (q : Quota) : (apply e q).limit = q.limit := by
  cases e with
  | charge n => rfl
  | reset => rfl

end NamedAlternatives
