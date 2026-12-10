-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WhichLemmaFired
Read-the-state item for lesson 42-02. The library below is the one in
`demos/SimpNormalFormClash.lean`: it tags `charge_def` and `remaining_charge` with `@[simp]`. Read
that demo's proof states first, then prove the client goal here so that the push lemma does the
work.
-/
namespace WhichLemmaFired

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

/-- Two charges take both amounts off what remains, in either order. -/
theorem remaining_charge_swap (q : Quota) (n m : Nat) :
    ((q.charge n).charge m).remaining = ((q.charge m).charge n).remaining := by
  -- >>> GAP g1 (read-state): make the push lemma fire on both sides.
  simp only [remaining_charge]
  omega
  -- <<< GAP g1

end Quota

end WhichLemmaFired
