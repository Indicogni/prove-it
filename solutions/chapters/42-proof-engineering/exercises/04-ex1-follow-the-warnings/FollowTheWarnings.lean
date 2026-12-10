-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import QuotaLib
/-!
# FollowTheWarnings
Warm-up for lesson 42-04. Two client facts about the quota library. `./prove check` runs this file
against version 2 of `QuotaLib`, which renamed two lemmas and kept the old names as deprecated
aliases, and against version 3, which deleted the aliases. The proofs must pass against both.
-/
namespace FollowTheWarnings

open QuotaLib Quota

/-- Three charges in a row are one charge of the total. -/
theorem charge_three (q : Quota) (a b c : Nat) :
    ((q.charge a).charge b).charge c = q.charge (a + b + c) := by
  -- >>> GAP g1 (warm-up): merge the charges with the library lemma, then regroup the sum.
  rw [charge_add, charge_add, Nat.add_assoc]
  -- <<< GAP g1

/-- After any charge, what remains is still at most the limit. -/
theorem charged_remaining_le (q : Quota) (n : Nat) : (q.charge n).remaining ≤ q.limit := by
  -- >>> GAP g2 (warm-up): use the library's bound on what remains.
  exact remaining_le_limit (q.charge n)
  -- <<< GAP g2

end FollowTheWarnings
