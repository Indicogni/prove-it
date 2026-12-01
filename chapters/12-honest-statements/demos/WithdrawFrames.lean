-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WithdrawFrames
Lesson 12-03: two calls rewritten one step at a time until each is a number. First an overdraft,
`withdraw 20 100`, with the 100 added back; then the average of no scores, `averageOf []`. Each
`example … := rfl` line asks Lean to confirm that two neighbouring frames are the same value.
At which frame does a junk value enter? The file leaves out how compiled code runs.
-/
namespace WithdrawFrames

/-- Take `amt` from `bal`. -/
def withdraw (bal amt : Nat) : Nat := bal - amt

/-- The sum of the scores divided by how many there are. -/
def averageOf (xs : List Nat) : Nat := xs.sum / xs.length

-- withdraw 20 100 + 100: put 20 for bal and 100 for amt in the body, then compute.
example : withdraw 20 100 + 100 = 20 - 100 + 100 := rfl
example : 20 - 100 + 100 = 0 + 100 := rfl
example : 0 + 100 = 100 := rfl

-- averageOf []: put [] for xs in the body, then compute the sum and the length.
example : averageOf [] = ([] : List Nat).sum / ([] : List Nat).length := rfl
example : ([] : List Nat).sum / ([] : List Nat).length = 0 / 0 := rfl
example : (0 : Nat) / 0 = 0 := rfl

/-- info: 100 -/
#guard_msgs in
#eval withdraw 20 100 + 100

/-- info: 0 -/
#guard_msgs in
#eval averageOf []

#eval withdraw 20 100 + 100 -- @at overdraftBack

#eval averageOf [] -- @at emptyAverage

end WithdrawFrames
