-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EventLog
Lesson 42-05: the event-log blueprint, finished. However long a log of charges and resets is,
what remains afterwards is at most the limit. Four nodes: two leaves, one lemma in the middle and
the main theorem. Which node uses which?
-/
namespace EventLog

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

/-- Leaf: no single event changes the limit. -/
theorem limit_apply (e : Event) (q : Quota) : (apply e q).limit = q.limit := by
  cases e <;> rfl -- @at e1

/-- Leaf: what remains is at most the limit, for any quota. -/
theorem remaining_le_limit (q : Quota) : remaining q ≤ q.limit := by
  unfold remaining -- @at e2
  omega -- @at e3

/-- Middle: no log changes the limit. Uses `limit_apply`. -/
theorem limit_replay (es : List Event) (q : Quota) : (replay es q).limit = q.limit := by
  induction es generalizing q with
  | nil => rfl -- @at e4
  | cons e es ih =>
    simp only [replay] -- @at e5
    rw [ih, limit_apply] -- @at e6

/-- Main: after any log, what remains is at most the limit. Uses the other two. -/
theorem remaining_replay_le (es : List Event) (q : Quota) :
    remaining (replay es q) ≤ q.limit := by
  have h1 := remaining_le_limit (replay es q) -- @at e7
  rw [limit_replay] at h1 -- @at e8
  exact h1 -- @at e9

end EventLog
