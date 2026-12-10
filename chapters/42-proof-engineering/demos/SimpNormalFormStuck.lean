-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpNormalFormStuck
Lesson 42-02's error: the client of `SimpNormalFormClash` expects `simp` to close its goal. Both
lemmas it needs are tagged `@[simp]`. What does Lean report, and which lemma never fired?
-/
namespace SimpNormalFormStuck

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

namespace Quota

/-- Units left before the limit (0 once the limit is passed). -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

/-- `charge` spelled out as a structure. -/
@[simp] theorem charge_def (n : Nat) (q : Quota) : q.charge n = ⟨q.used + n, q.limit⟩ := rfl

/-- What a charge does to what remains. -/
@[simp] theorem remaining_charge (n : Nat) (q : Quota) :
    (q.charge n).remaining = q.remaining - n := by
  simp only [remaining, charge]
  omega

/-- Two charges, closed by `simp` alone. -/
theorem two_charges (q : Quota) (n m : Nat) :
    ((q.charge n).charge m).remaining = q.remaining - n - m := by
  simp

end Quota

end SimpNormalFormStuck
