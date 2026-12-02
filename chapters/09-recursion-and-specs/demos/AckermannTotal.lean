-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AckermannTotal
Ackermann's function. Lean accepts it: every call ends. How long does a call take? `ackCalls`
computes the same value and also counts the calls it made on the way. Predict the counts before
you read them.
-/
namespace AckermannTotal

/-- Ackermann's function (the two-argument form of Péter and Robinson). -/
def ack : Nat → Nat → Nat
  | 0, n => n + 1
  | m + 1, 0 => ack m 1
  | m + 1, n + 1 => ack m (ack (m + 1) n)

/-- info: 61 -/
#guard_msgs in
#eval ack 3 3

/-- info: 'AckermannTotal.ack' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms ack

/-- `ackCalls m n` is the pair (`ack m n`, the number of calls made to compute it). -/
def ackCalls : Nat → Nat → Nat × Nat
  | 0, n => (n + 1, 1)
  | m + 1, 0 =>
    match ackCalls m 1 with
    | (v, c) => (v, c + 1)
  | m + 1, n + 1 =>
    match ackCalls (m + 1) n with
    | (v1, c1) =>
      match ackCalls m v1 with
      | (v2, c2) => (v2, c1 + c2 + 1)

/-- info: (9, 44) -/
#guard_msgs in
#eval ackCalls 2 3

/-- info: (61, 2432) -/
#guard_msgs in
#eval ackCalls 3 3

/-- info: (509, 172233) -/
#guard_msgs in
#eval ackCalls 3 6

/-- info: (2045, 2785999) -/
#guard_msgs in
#eval ackCalls 3 8

-- The call counts alone, as single numbers, for predictions (facts `#calls23`, `#calls33`,
-- `#calls38`).
#eval (ackCalls 2 3).2 -- @at calls23
#eval (ackCalls 3 3).2 -- @at calls33
#eval (ackCalls 3 8).2 -- @at calls38

end AckermannTotal
