-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import QuotaSealed
/-!
# SealAndSurvive
Core 42-02-ex2. The library `QuotaSealed` seals `remaining` and states what it means once, in
`remaining_eq`. It has no lemma for what a charge does to what remains. Your file is checked
against two versions of the library whose bodies for `remaining` differ. Which of your proofs
depend on that body?
-/
namespace SealAndSurvive

open QuotaSealed Quota

-- >>> GAP helpers (core): state and prove what a charge does to what remains.
theorem remaining_charge (n : Nat) (q : Quota) :
    (q.charge n).remaining = (q.charge n).remaining := rfl
-- <<< GAP helpers

/-- A quota with 2 of 5 units used, charged 1 more, has 2 units left. -/
theorem remaining_charge_example : (Quota.charge 1 ⟨2, 5⟩).remaining = 2 := by
  -- >>> GAP g1 (core): through your lemma and `remaining_eq`; `rfl` and `decide` stop at the seal.
  rw [remaining_eq]
  decide
  -- <<< GAP g1

/-- Two charges take the same off what remains as one charge of their sum. -/
theorem remaining_charge_charge (q : Quota) (a b : Nat) :
    ((q.charge a).charge b).remaining = (q.charge (a + b)).remaining := by
  -- >>> GAP g2 (core): through your lemma.
  rw [remaining_charge, remaining_eq, remaining_eq]
  simp only [used_charge, limit_charge]
  omega
  -- <<< GAP g2

/-- A charge at least as large as what remains leaves nothing. -/
theorem remaining_charge_of_le (q : Quota) (n : Nat) (h : q.remaining ≤ n) :
    (q.charge n).remaining = 0 := by
  -- >>> GAP g3 (core): through your lemma, then use `h`.
  rw [remaining_eq] at h
  rw [remaining_eq, used_charge, limit_charge]
  omega
  -- <<< GAP g3

/-- The quota with 2 of 5 units used has 3 left; a charge of 3 takes all of it. -/
theorem witness_charge_of_le : (Quota.charge 3 ⟨2, 5⟩).remaining = 0 :=
  remaining_charge_of_le ⟨2, 5⟩ 3 (by rw [remaining_eq]; decide)

end SealAndSurvive
