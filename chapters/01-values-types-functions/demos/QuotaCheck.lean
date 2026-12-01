-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# QuotaCheck
Lesson 01-02, the code example. A gateway keeps each customer's remaining tokens. Before it serves a
request it computes `remaining - cost` and asks whether the result is at least 0, meaning to
refuse a request that costs more than the customer has left. Here a customer with 0 tokens asks for
500. Does the check refuse it when the numbers are `Nat`? When they are `Int`?
-/
namespace QuotaCheck

/-- info: 0 -/
#guard_msgs in
#eval (0 : Nat) - 500

/-- info: true -/
#guard_msgs in
#eval (0 : Nat) - 500 ≥ 0

/-- info: -500 -/
#guard_msgs in
#eval (0 : Int) - 500

/-- info: false -/
#guard_msgs in
#eval (0 : Int) - 500 ≥ 0

-- A comparison answers yes or no; `#eval` prints the answer as `true` or `false`.
/-- info: true -/
#guard_msgs in
#eval 7 ≥ 5

/-- info: false -/
#guard_msgs in
#eval 7 ≤ 5

end QuotaCheck
