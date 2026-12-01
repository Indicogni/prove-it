-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GcdTool
The program `gcdtool`: read lines such as `12 18` from standard input, and for each line that
holds two numbers, print their greatest common divisor. A theorem says the number it computes for
a pair meets the divisibility spec `IsGcd` of lesson 09-01. Which lines of this file does that
theorem say something about, and which does it leave alone?
-/
namespace GcdTool

/-- `d` is a common divisor of `a` and `b`, and every common divisor `e` divides `d`. -/
def IsGcd (d a b : Nat) : Prop := d ∣ a ∧ d ∣ b ∧ ∀ e, e ∣ a → e ∣ b → e ∣ d

/-- The number the tool prints for the pair `p`. -/
def gcdOfPair (p : Nat × Nat) : Nat := Nat.gcd p.1 p.2

/-- For every pair, does the printed number meet the spec? -/
theorem gcdOfPair_isGcd (p : Nat × Nat) : IsGcd (gcdOfPair p) p.1 p.2 :=
  ⟨Nat.gcd_dvd_left p.1 p.2, Nat.gcd_dvd_right p.1 p.2, fun _ ha hb => Nat.dvd_gcd ha hb⟩

/-- A line with two numbers separated by one space, such as `12 18`; any other line gives `none`. -/
def parsePair (line : String) : Option (Nat × Nat) :=
  match line.splitOn " " with
  | [a, b] => do
    let x ← a.toNat?
    let y ← b.toNat?
    return (x, y)
  | _ => none

/-- The pure part of the program: the answer for every line that parses, in input order. -/
def gcdLines (lines : Array String) : List Nat :=
  (lines.toList.filterMap parsePair).map gcdOfPair

#eval gcdLines #["12 18", "7 x", "0 0", "1071 462"] -- @at run1
#guard gcdLines #["12 18", "7 x", "0 0", "1071 462"] == [6, 0, 21]

end GcdTool

/-- Print each number of the list on its own line, first to last. -/
def printAll : List Nat → IO Unit
  | [] => return ()
  | n :: ns => do
    IO.println n
    printAll ns

/-- The shell: read every line of standard input, then print one answer per pair, one per line. -/
def main : IO Unit := do
  let stdin ← IO.getStdin
  let lines ← stdin.lines
  printAll (GcdTool.gcdLines lines)
