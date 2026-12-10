-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BlueprintFirst
Core exercise (code) for lesson 42-05. A log of charges and resets never pushes `used` past the
limit, as long as the log's total cost fits. You write the blueprint's two lemmas, first with
`sorry`, then with proofs. It says nothing about logs that hold other kinds of event.
-/
namespace BlueprintFirst

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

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

/-- What one event costs: a charge costs its amount, a reset nothing. -/
def Event.cost : Event → Nat
  | Event.charge n => n
  | Event.reset => 0

/-- What a log costs: the sum of its events' costs. -/
def cost : List Event → Nat
  | [] => 0
  | e :: es => e.cost + cost es

-- >>> GAP helpers (helpers): the blueprint's leaf (one event) and middle node (a whole log).
-- <<< GAP helpers

/-- The main theorem: if what is used plus what the log costs fits in the limit, then after the
log `used` is still within the limit. -/
theorem used_after_log (es : List Event) (q : Quota) (h : q.used + cost es ≤ q.limit) :
    (replay es q).used ≤ q.limit := by
  -- >>> GAP g1 (core): prove it from the middle node.
  sorry -- GAP
  -- <<< GAP g1

/-- The hypothesis can hold: a log of three events on a quota with room for them. -/
theorem used_after_log_witness :
    (replay [Event.charge 3, Event.reset, Event.charge 5] ⟨2, 10⟩).used ≤ 10 :=
  used_after_log [Event.charge 3, Event.reset, Event.charge 5] ⟨2, 10⟩ (by decide)

end BlueprintFirst
