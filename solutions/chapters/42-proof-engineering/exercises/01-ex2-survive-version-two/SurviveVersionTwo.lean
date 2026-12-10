-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import QuotaLib
/-!
# SurviveVersionTwo
Three client theorems about the quota library. `./prove check` runs this file against version 1
and against version 2 of `QuotaLib`; the proofs must pass against both. The file says nothing
about a version 3.
-/
namespace SurviveVersionTwo

open QuotaLib

/-- After a reset, two charges leave at least the limit minus their sum. -/
theorem charges_after_reset_bound (q : Quota) (a b : Nat) :
    q.limit ≤ ((q.reset.charge a).charge b).remaining + a + b := by
  -- >>> GAP g1 (core): a proof that does not depend on which lemmas are tagged `@[simp]`.
  simp only [Quota.charge_charge, Quota.remaining_charge, Quota.remaining_reset]
  omega
  -- <<< GAP g1

/-- No event changes the limit. -/
theorem limit_apply (e : Event) (q : Quota) : (apply e q).limit = q.limit := by
  -- >>> GAP g2 (core): one proof for every kind of event the library has, now or later.
  cases e <;> rfl
  -- <<< GAP g2

/-- No list of events changes the limit. -/
theorem limit_replay (es : List Event) (q : Quota) : (replay es q).limit = q.limit := by
  -- >>> GAP g3 (core): no list of events changes the limit, for every starting quota.
  induction es generalizing q with
  | nil => rfl
  | cons e es ih =>
    show (replay es (apply e q)).limit = q.limit
    rw [ih, limit_apply]
  -- <<< GAP g3

end SurviveVersionTwo
