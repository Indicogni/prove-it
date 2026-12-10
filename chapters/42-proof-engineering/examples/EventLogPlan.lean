-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EventLogPlan
Lesson 42-05: the event-log blueprint, first stage. Every statement is written and every proof
is `sorry`. The file builds: Lean has checked that each statement makes sense. Which node would
you prove first?
-/
namespace EventLogPlan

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
  sorry

/-- Leaf: what remains is at most the limit, for any quota. -/
theorem remaining_le_limit (q : Quota) : remaining q ≤ q.limit := by
  sorry

/-- Middle: no log changes the limit. Its proof will use `limit_apply`. -/
theorem limit_replay (es : List Event) (q : Quota) : (replay es q).limit = q.limit := by
  sorry

/-- Main: after any log, what remains is at most the limit. Its proof will use the other two. -/
theorem remaining_replay_le (es : List Event) (q : Quota) :
    remaining (replay es q) ≤ q.limit := by
  sorry

end EventLogPlan
