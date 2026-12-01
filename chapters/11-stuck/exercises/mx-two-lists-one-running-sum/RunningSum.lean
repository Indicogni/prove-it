-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RunningSum
Mixed item for chapter 11. The billing job adds up a day's charges with a running sum `acc`, the
way a loop would: `sumAcc`. The report adds them up the plain way: `total`. When the job reads two
batches of charges back to back, does its running sum, started at zero, agree with the report's
two totals added together? The model is a list of numbers; it says nothing about how the batches
arrive.
-/
namespace RunningSum

/-- The plain total of a list of charges: the first plus the total of the rest. -/
def total : List Nat → Nat
  | [] => 0
  | x :: rest => x + total rest

/-- The billing job's sum: walk the list once and add each charge to the running sum `acc`. -/
def sumAcc : List Nat → Nat → Nat
  | [], acc => acc
  | x :: rest, acc => sumAcc rest (acc + x)

-- >>> GAP helpers (optional): your own lemmas
-- <<< GAP helpers

/-- Two batches read back to back, summed by the job from zero, give the two reported totals. -/
theorem sumAcc_append (xs ys : List Nat) : sumAcc (xs ++ ys) 0 = total xs + total ys := by
  -- >>> GAP g1 (mixed): prove it for every two batches xs and ys
  sorry -- GAP
  -- <<< GAP g1

end RunningSum
