-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import QuotaLib
/-!
# QuotaUpgrade
AI item 42-ai1: two client theorems of the team, about the quota library `QuotaLib`. The team has
moved to version 2 of the library; `./prove check 42-ai1` runs this file against it. The
statements are the team's. The file models a quota as two numbers and a list of event kinds: it
says nothing about time windows or concurrent clients.
-/
namespace QuotaUpgrade

open QuotaLib

/-- Units an event adds to what is used: a charge adds its amount; every other event adds
nothing. -/
def added : Event → Nat
  | .charge n => n
  | _ => 0

/-- Charging `a` and then taking `b` more off what remains is the same as charging `a + b`. -/
-- >>> GAP g1 (ai): paste the agent's version over this region, run the check, then fix.
theorem remaining_charge_split (q : Quota) (a b : Nat) :
    (q.charge a).remaining - b = (q.charge (a + b)).remaining := by
  rw [Quota.remaining_charge, Quota.remaining_charge]
  omega
-- <<< GAP g1

/-- An event that fits in what remains keeps a quota within its limit. -/
-- >>> GAP g2 (ai): paste the agent's version over this region, run the check, then fix.
theorem within_apply (e : Event) (q : Quota) (hq : q.Within) (hc : added e ≤ q.remaining) :
    (apply e q).Within := by
  cases e <;>
    simp only [apply, added, Quota.Within, Quota.remaining, Quota.charge, Quota.reset]
      at hq hc ⊢ <;>
    omega
-- <<< GAP g2

end QuotaUpgrade
