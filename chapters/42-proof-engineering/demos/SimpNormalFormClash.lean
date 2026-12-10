-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpNormalFormClash
Lesson 42-02: a quota library that tags two lemmas `@[simp]`. One unfolds `charge`; the other says
how `remaining` behaves after a `charge`. A client goal mentions both. Which lemma does `simp`
use, and what is left?
-/
namespace SimpNormalFormClash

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

/--
info: Try this:
  [apply] simp only [charge_def]
-/
#guard_msgs in
example (q : Quota) (n m : Nat) :
    ((q.charge n).charge m).remaining = q.remaining - n - m := by
  simp?
  simp only [remaining]
  omega

/-- The same client goal, step by step: the state after the `simp` step is the one to read. -/
theorem two_charges (q : Quota) (n m : Nat) :
    ((q.charge n).charge m).remaining = q.remaining - n - m := by
  simp -- @at c1
  simp only [remaining] -- @at c2
  omega -- @at c3

end Quota

end SimpNormalFormClash
