-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Linter.Lint
/-!
# SimpNFClash
Lesson 42-02, math lens: the clashing quota library of `demos/SimpNormalFormClash.lean`, checked by
the `simpNF` linter, which looks for tagged lemmas whose left side another tagged lemma rewrites.
Which lemma does it report, and which lemma does it name as the cause?
-/
namespace SimpNFClash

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

end Quota

-- The linter's report, from the lemma it names on; the lines above it name the module, which
-- depends on how the file is run, so the pin matches this part of the report only.
/--
#check Quota.remaining_charge /- Left-hand side simplifies from
  (Quota.charge n q).remaining
to
  { used := q.used + n, limit := q.limit }.remaining
using
  simp only [*, Quota.charge_def]
Try to change the left-hand side to the simplified term! -/
-/
#guard_msgs (substring := true) in
#lint only simpNF in SimpNFClash

end SimpNFClash
