-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EuclidLog
Two computations from number theory, each with an effect. Euclid's algorithm keeps a count of
its division steps in a `StateM`, with no variable that changes. A search for the first input
where n² + n + 41 is not prime can come back with nothing, so it returns an `Option`. How many
steps does Euclid take from (252, 105)? What does the search return below 40, and below 50?
-/
namespace EuclidLog

/-- Euclid's algorithm with a step budget `fuel`, counting the pairs it visits. The count is the
state: each step adds one to it. The budget makes the recursion structural: each call has one
less step left. -/
def gcdCount (fuel a b : Nat) : StateM Nat Nat :=
  match fuel with
  | 0 => pure a
  | k + 1 => do
    modify (fun n => n + 1)
    if b == 0 then return a else gcdCount k b (a % b)

#eval (gcdCount 20 252 105).run 0 -- @at count252
#eval (gcdCount 20 48 18).run 0 -- @at count48

-- Too little fuel: the budget runs out before `b` reaches 0.
#eval (gcdCount 2 252 105).run 0 -- @at shortFuel
#eval (gcdCount 1 105 42).run 0 -- @at shortFuelSecond

/-- `isPrime n` is `true` when `n` is at least 2 and no number from 2 to `n - 1` divides it. -/
def isPrime (n : Nat) : Bool :=
  2 ≤ n && ((List.range n).drop 2).all (fun d => n % d != 0)

/-- Euler's polynomial from chapter 00. -/
def euler (n : Nat) : Nat := n * n + n + 41

/-- The first `m` from `n` on, trying at most `fuel` inputs, where `euler m` is not prime;
`none` if every input tried gives a prime. -/
def searchFrom (fuel n : Nat) : Option Nat :=
  match fuel with
  | 0 => none
  | k + 1 => if isPrime (euler n) then searchFrom k (n + 1) else some n

/-- The first input below `bound` where `euler` is not prime, or `none`. -/
def firstComposite (bound : Nat) : Option Nat := searchFrom bound 0

/-- The smallest divisor of `n` from `d` on, trying at most `fuel` candidates. -/
def factorFrom (fuel d n : Nat) : Option Nat :=
  match fuel with
  | 0 => none
  | k + 1 => if n % d == 0 then some d else factorFrom k (d + 1) n

/-- The smallest divisor of `n` that is at least 2 (for `n` at least 2). -/
def smallestFactor (n : Nat) : Option Nat := factorFrom n 2 n

/-- The first failure below `bound`, with the smallest factor of its value: two searches that can
each come back empty, chained with `do`. -/
def failureWithFactor (bound : Nat) : Option (Nat × Nat) := do
  let n ← firstComposite bound
  let p ← smallestFactor (euler n)
  return (n, p)

#eval firstComposite 40 -- @at below40
#eval firstComposite 50 -- @at below50
#eval failureWithFactor 40 -- @at factor40
#eval failureWithFactor 50 -- @at factor50

end EuclidLog
