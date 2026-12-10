-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# QuotaKit (version 1)
The quota library as an ordinary Lean file, before it adopted the module system. Every
declaration is visible to its clients, including the helper `gapOf`, which the library's README
leaves out of its API. A quota here is two numbers; time windows and concurrency are left out.
-/
namespace QuotaKit

/-- Internal, not part of the API: the units between `used` and `limit`. -/
def gapOf (used limit : Nat) : Nat := limit - used

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

namespace Quota

/-- Units left before the limit; 0 once `used` passes `limit`. -/
def remaining (q : Quota) : Nat := gapOf q.used q.limit

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

/-- Start a new period: nothing used, same limit. -/
def reset (q : Quota) : Quota := ⟨0, q.limit⟩

/-- What `remaining` means. -/
theorem remaining_eq (q : Quota) : q.remaining = q.limit - q.used := rfl

/-- A charge adds to what is used. -/
@[simp] theorem used_charge (n : Nat) (q : Quota) : (q.charge n).used = q.used + n := rfl

/-- A charge leaves the limit alone. -/
@[simp] theorem limit_charge (n : Nat) (q : Quota) : (q.charge n).limit = q.limit := rfl

/-- A reset clears what is used. -/
@[simp] theorem used_reset (q : Quota) : q.reset.used = 0 := rfl

/-- A reset leaves the limit alone. -/
@[simp] theorem limit_reset (q : Quota) : q.reset.limit = q.limit := rfl

/-- What a charge does to what remains. -/
@[simp] theorem remaining_charge (n : Nat) (q : Quota) :
    (q.charge n).remaining = q.remaining - n := by
  simp only [remaining, charge, gapOf]
  omega

/-- After a reset, the whole limit remains. -/
@[simp] theorem remaining_reset (q : Quota) : q.reset.remaining = q.limit := by
  simp only [remaining, reset, gapOf]
  omega

end Quota

/-- One event in a quota's history. -/
inductive Event where
  | charge (n : Nat)
  | reset

/-- What one event does to a quota. -/
def Event.apply : Event → Quota → Quota
  | .charge n, q => q.charge n
  | .reset, q => q.reset

@[simp] theorem Event.apply_charge (n : Nat) (q : Quota) : (Event.charge n).apply q = q.charge n :=
  rfl

@[simp] theorem Event.apply_reset (q : Quota) : Event.reset.apply q = q.reset := rfl

/-- Apply a list of events to a quota, oldest first. -/
def replay : List Event → Quota → Quota
  | [], q => q
  | e :: es, q => replay es (e.apply q)

@[simp] theorem replay_nil (q : Quota) : replay [] q = q := rfl

@[simp] theorem replay_cons (e : Event) (es : List Event) (q : Quota) :
    replay (e :: es) q = replay es (e.apply q) := rfl

end QuotaKit
