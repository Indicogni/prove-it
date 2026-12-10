-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SorryDownstream
Lesson 42-05: a teammate's lemma `log_bound` still ends in `sorry`. Your theorem `main_bound` is
proved from it, with no `sorry` of its own. Does Lean accept `main_bound`? Is it proved?
-/
namespace SorryDownstream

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

/-- The teammate's lemma: after any log, what remains is at most the limit. Not proved yet. -/
theorem log_bound (es : List Event) (q : Quota) : remaining (replay es q) ≤ q.limit := by
  sorry

/-- Your theorem: a charge followed by a reset leaves at most the limit. It uses `log_bound`. -/
theorem main_bound (n : Nat) (q : Quota) :
    remaining (replay [Event.charge n, Event.reset] q) ≤ q.limit :=
  log_bound [Event.charge n, Event.reset] q

/-- info: 'SorryDownstream.main_bound' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms main_bound

end SorryDownstream
