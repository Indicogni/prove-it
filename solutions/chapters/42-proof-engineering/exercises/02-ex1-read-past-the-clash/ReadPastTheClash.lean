-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ReadPastTheClash
Warm-up 42-02-ex1. The quota library below tags two kinds of lemma `@[simp]`: lemmas that spell
`charge` and `reset` out as structures, and lemmas that say what `remaining` does after them. The
client theorems are locked. What does a bare `simp` leave, and how do you get the second kind of
lemma to do the work?
-/
namespace ReadPastTheClash

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

namespace Quota

/-- Units left before the limit (0 once the limit is passed). -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

/-- Start a new period: nothing used, same limit. -/
def reset (q : Quota) : Quota := ⟨0, q.limit⟩

/-- `charge` spelled out as a structure. -/
@[simp] theorem charge_def (n : Nat) (q : Quota) : q.charge n = ⟨q.used + n, q.limit⟩ := rfl

/-- `reset` spelled out as a structure. -/
@[simp] theorem reset_def (q : Quota) : q.reset = ⟨0, q.limit⟩ := rfl

/-- What a charge does to what remains. -/
@[simp] theorem remaining_charge (n : Nat) (q : Quota) :
    (q.charge n).remaining = q.remaining - n := by
  simp only [remaining, charge]
  omega

/-- After a reset, the whole limit remains. -/
@[simp] theorem remaining_reset (q : Quota) : q.reset.remaining = q.limit := by
  simp only [remaining, reset]
  omega

/-- Three charges in a row take each amount off what remains. -/
theorem remaining_three_charges (q : Quota) (a b c : Nat) :
    (((q.charge a).charge b).charge c).remaining = q.remaining - a - b - c := by
  -- >>> GAP g1 (warm-up): let the push lemma for `charge` do the work.
  simp only [remaining_charge]
  -- <<< GAP g1

/-- A charge right after a reset takes its amount off the whole limit. -/
theorem remaining_charge_after_reset (q : Quota) (n : Nat) :
    (q.reset.charge n).remaining = q.limit - n := by
  -- >>> GAP g2 (warm-up): push through the charge first, then the reset.
  simp only [remaining_charge, remaining_reset]
  -- <<< GAP g2

/-- A charge never leaves more than was there before it. -/
theorem remaining_charge_le_self (q : Quota) (n : Nat) :
    (q.charge n).remaining ≤ q.remaining := by
  -- >>> GAP g3 (warm-up): push, then finish with arithmetic.
  simp only [remaining_charge]
  omega
  -- <<< GAP g3

end Quota

end ReadPastTheClash
