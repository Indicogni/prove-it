-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WithinAfterCharge
Lesson 42-05, Warm-up `42-05-ex1`: a file of the size a real question starts from. One proof near
the end fails. Which of the lines above it does that failure need, and which can go?
-/
namespace WithinAfterCharge

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

/-- Units left before the limit (0 once the limit is passed). -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

/-- Start a new period: nothing used, same limit. -/
def reset (q : Quota) : Quota := ⟨0, q.limit⟩

/-- The quota has not been overdrawn. -/
def Within (q : Quota) : Prop := q.used ≤ q.limit

/-- What a client can do to its quota. -/
inductive Event where
  | charge (n : Nat)
  | reset

/-- One event, applied to a quota. -/
def apply : Event → Quota → Quota
  | Event.charge n, q => charge n q
  | Event.reset, q => reset q

/-- A log of events, applied in order. -/
def replay : List Event → Quota → Quota
  | [], q => q
  | e :: es, q => replay es (apply e q)

theorem limit_apply (e : Event) (q : Quota) : (apply e q).limit = q.limit := by
  cases e <;> rfl

theorem limit_replay (es : List Event) (q : Quota) : (replay es q).limit = q.limit := by
  induction es generalizing q with
  | nil => rfl
  | cons e es ih =>
    simp only [replay]
    rw [ih, limit_apply]

theorem within_reset (q : Quota) : Within (reset q) := by
  show 0 ≤ q.limit
  omega

/-- A charge that fits in what remains keeps the quota within its limit. -/
theorem charge_within (q : Quota) (n : Nat) (h : n ≤ remaining q) (hq : q.used ≤ q.limit) :
    (replay [Event.charge n] q).used ≤ q.limit := by
  simp only [replay, apply]
  omega

end WithinAfterCharge
