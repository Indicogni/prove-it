-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GcdTrace
Euclid's algorithm, writing down every pair it visits, and a search for the first input where
n² + n + 41 is not prime. One records a log as it goes; the other can come back empty-handed.
Which steps does Euclid take from (252, 105), and what does the search return below 40 and below 50?
-/
namespace GcdTrace

/-- Euclid's algorithm with a step budget `fuel`, logging each pair `(a, b)` it visits. The budget
makes the recursion structural: each call has one less step left. -/
def gcdSteps : Nat → Nat → Nat → StateM (List (Nat × Nat)) Nat
  | 0, a, _ => pure a
  | fuel + 1, a, b => do
    modify (fun log => log ++ [(a, b)])
    if b == 0 then return a else gcdSteps fuel b (a % b)

/-- info: (21, [(252, 105), (105, 42), (42, 21), (21, 0)]) -/
#guard_msgs in
#eval (gcdSteps 20 252 105).run []

/-- `isPrime n` is `true` when `n` is at least 2 and no number from 2 to `n - 1` divides it. -/
def isPrime (n : Nat) : Bool :=
  2 ≤ n && ((List.range n).drop 2).all (fun d => n % d != 0)

/-- The first `n` below `bound` where n² + n + 41 is not prime, or `none` if there is none. -/
def firstComposite (bound : Nat) : Option Nat :=
  (List.range bound).find? (fun n => !isPrime (n * n + n + 41))

/-- info: none -/
#guard_msgs in
#eval firstComposite 40

/-- info: some 40 -/
#guard_msgs in
#eval firstComposite 50

#eval Nat.gcd 252 105 -- @at gcdCheck

end GcdTrace
