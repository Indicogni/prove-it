-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
module
/-!
# QuotaKit (version 2)
The quota library as a module. The API is version 1's, plus an event `refund n`. Behind the API,
`remaining` now goes through a helper private to this module, `replay` is a fold, and `gapOf` is
gone. A quota here is two numbers; time windows and concurrency are left out.
-/
namespace QuotaKit

/-- Private to this module: the units left, with the comparison made first. -/
def gap (used limit : Nat) : Nat := if limit ≤ used then 0 else limit - used

public section

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

namespace Quota

/-- Units left before the limit; 0 once `used` passes `limit`. -/
def remaining (q : Quota) : Nat := gap q.used q.limit

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

/-- Give back up to `n` units of use. -/
def refund (n : Nat) (q : Quota) : Quota := ⟨q.used - n, q.limit⟩

/-- Start a new period: nothing used, same limit. -/
def reset (q : Quota) : Quota := ⟨0, q.limit⟩

/-- What `remaining` means. -/
theorem remaining_eq (q : Quota) : q.remaining = q.limit - q.used := by
  unfold remaining gap
  split <;> omega

/-- A charge adds to what is used. -/
@[simp] theorem used_charge (n : Nat) (q : Quota) : (q.charge n).used = q.used + n := by
  unfold charge
  rfl

/-- A charge leaves the limit alone. -/
@[simp] theorem limit_charge (n : Nat) (q : Quota) : (q.charge n).limit = q.limit := by
  unfold charge
  rfl

/-- A refund leaves the limit alone. -/
@[simp] theorem limit_refund (n : Nat) (q : Quota) : (q.refund n).limit = q.limit := by
  unfold refund
  rfl

/-- A reset clears what is used. -/
@[simp] theorem used_reset (q : Quota) : q.reset.used = 0 := by
  unfold reset
  rfl

/-- A reset leaves the limit alone. -/
@[simp] theorem limit_reset (q : Quota) : q.reset.limit = q.limit := by
  unfold reset
  rfl

/-- What a charge does to what remains. -/
@[simp] theorem remaining_charge (n : Nat) (q : Quota) :
    (q.charge n).remaining = q.remaining - n := by
  simp only [remaining_eq, used_charge, limit_charge]
  omega

/-- After a reset, the whole limit remains. -/
@[simp] theorem remaining_reset (q : Quota) : q.reset.remaining = q.limit := by
  rw [remaining_eq]
  unfold reset
  simp only [Nat.sub_zero]

end Quota

/-- One event in a quota's history. -/
inductive Event where
  | charge (n : Nat)
  | refund (n : Nat)
  | reset

/-- What one event does to a quota. -/
def Event.apply : Event → Quota → Quota
  | .charge n, q => q.charge n
  | .refund n, q => q.refund n
  | .reset, q => q.reset

@[simp] theorem Event.apply_charge (n : Nat) (q : Quota) :
    (Event.charge n).apply q = q.charge n := by
  unfold Event.apply
  rfl

@[simp] theorem Event.apply_refund (n : Nat) (q : Quota) :
    (Event.refund n).apply q = q.refund n := by
  unfold Event.apply
  rfl

@[simp] theorem Event.apply_reset (q : Quota) : Event.reset.apply q = q.reset := by
  unfold Event.apply
  rfl

/-- Apply a list of events to a quota, oldest first. -/
def replay (es : List Event) (q : Quota) : Quota := es.foldl (fun q e => e.apply q) q

@[simp] theorem replay_nil (q : Quota) : replay [] q = q := by
  unfold replay
  rfl

@[simp] theorem replay_cons (e : Event) (es : List Event) (q : Quota) :
    replay (e :: es) q = replay es (e.apply q) := by
  unfold replay
  rfl

end

end QuotaKit
