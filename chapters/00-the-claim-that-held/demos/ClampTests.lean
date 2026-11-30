-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# ClampTests
The chapter 00 hook, code half: `clamp lo hi x` passes 1,000 random tests of the claim
`clamp lo hi x ≤ hi`, and every branch of `clamp` runs during them. The generator puts the
smaller bound first, so every test has `lo ≤ hi`. The tests are a fixed pseudo-random sequence,
so the counts below are the same on every run. Read-only: everything here is taught from
chapter 01 on.
-/
namespace ClampTests

/-- Force `x` into the range from `lo` to `hi`: below `lo` gives `lo`, above `hi` gives `hi`,
anything else is returned unchanged. Nothing stops a caller from passing `lo` greater than `hi`. -/
def clamp (lo hi x : Int) : Int :=
  if x < lo then lo else if hi < x then hi else x

/-- One step of a fixed pseudo-random sequence (a linear congruential generator). -/
def nextSeed (s : Nat) : Nat := (s * 1103515245 + 12345) % 2147483648

/-- An integer from -50 to 49, read off a seed. -/
def small (s : Nat) : Int := Int.ofNat (s / 65536 % 100) - 50

/-- `n` random test inputs `(lo, hi, x)`. Like most test generators for a range, it puts the
smaller bound first, so every input it makes has `lo ≤ hi`. -/
def randomInputs : Nat → Nat → List (Int × Int × Int)
  | 0, _ => []
  | n + 1, s =>
    let s1 := nextSeed s
    let s2 := nextSeed s1
    let s3 := nextSeed s2
    (min (small s1) (small s2), max (small s1) (small s2), small s3) :: randomInputs n s3

/-- The test suite: 1,000 inputs from a fixed seed. -/
def tests : List (Int × Int × Int) := randomInputs 1000 2026

/-- info: 1000 -/
#guard_msgs in
#eval tests.length

-- Every test passes: the result is never above `hi`.
/-- info: true -/
#guard_msgs in
#eval tests.all (fun (lo, hi, x) => clamp lo hi x ≤ hi)

-- Every test input has `lo ≤ hi`: the generator's assumption.
/-- info: true -/
#guard_msgs in
#eval tests.all (fun (lo, hi, _) => lo ≤ hi)

-- How many tests take the first branch (`x < lo`), the second (`hi < x`), and the last.
#eval (tests.filter (fun (lo, _, x) => x < lo)).length -- @at below
#eval (tests.filter (fun (lo, hi, x) => ¬ x < lo ∧ hi < x)).length -- @at above
#eval (tests.filter (fun (lo, hi, x) => ¬ x < lo ∧ ¬ hi < x)).length -- @at inside

-- One input from outside the region the generator draws from.
#eval clamp 10 5 3 -- @at untested
#eval decide (clamp 10 5 3 ≤ 5) -- @at untestedHolds

end ClampTests
