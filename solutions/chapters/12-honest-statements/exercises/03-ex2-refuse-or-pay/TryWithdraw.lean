-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TryWithdraw
Core exercise (code lens) for lesson 12-03. `tryWithdraw` puts the guard into its result type: it
returns `some` of the new balance when there is enough money, and `none` otherwise, so it never
returns a junk balance. Lesson 12-01 proved the shape half, "whatever it returns is right". Here
you prove the content half: it pays when it should, and refuses when it should. The file says
nothing about concurrent withdrawals or about how the caller handles `none`.
-/
namespace TryWithdraw

/-- Take `amt` from `bal` if there is enough; otherwise refuse with `none`. -/
def tryWithdraw (bal amt : Nat) : Option Nat :=
  if amt ≤ bal then some (bal - amt) else none

-- >>> GAP g1 (core): with enough money, the withdrawal pays out the new balance.
theorem tryWithdraw_pays (bal amt : Nat) (h : amt ≤ bal) :
    tryWithdraw bal amt = some (bal - amt) := by
  simp [tryWithdraw, h]
-- <<< GAP g1

-- >>> GAP g2 (core): without enough money, the withdrawal refuses.
theorem tryWithdraw_refuses (bal amt : Nat) (h : bal < amt) : tryWithdraw bal amt = none := by
  unfold tryWithdraw
  by_cases hle : amt ≤ bal
  · omega
  · simp [hle]
-- <<< GAP g2

/-- Witness for `tryWithdraw_pays`: a balance of 20 and a withdrawal of 5, where `5 ≤ 20` holds. -/
theorem tryWithdraw_pays_witness : tryWithdraw 20 5 = some (20 - 5) :=
  tryWithdraw_pays 20 5 (by decide)

/-- Witness for `tryWithdraw_refuses`: a balance of 20 and a withdrawal of 100, where `20 < 100`
holds. -/
theorem tryWithdraw_refuses_witness : tryWithdraw 20 100 = none :=
  tryWithdraw_refuses 20 100 (by decide)

end TryWithdraw
