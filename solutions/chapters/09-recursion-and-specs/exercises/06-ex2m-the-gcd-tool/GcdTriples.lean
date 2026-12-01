-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GcdTriples
Core 09-06-ex2m (math). The gcd tool of lesson 09-06 prints `gcdOfPair p` for each pair `p` it
reads, and `gcdOfPair_isGcd` is proved as the model. Two changed statements: the same number
meets the spec with the pair read the other way round, and a new version of the tool, for lines
with three numbers, meets a spec for three. The shell `main` at the end is supplied and unproved.
-/
namespace GcdTriples

/-- `d` is a common divisor of `a` and `b`, and every common divisor `e` divides `d`. -/
def IsGcd (d a b : Nat) : Prop := d ∣ a ∧ d ∣ b ∧ ∀ e, e ∣ a → e ∣ b → e ∣ d

/-- `d` divides `a`, `b` and `c`, and every common divisor `e` of the three divides `d`. -/
def IsGcd3 (d a b c : Nat) : Prop := d ∣ a ∧ d ∣ b ∧ d ∣ c ∧ ∀ e, e ∣ a → e ∣ b → e ∣ c → e ∣ d

/-- The number the tool prints for the pair `p`. -/
def gcdOfPair (p : Nat × Nat) : Nat := Nat.gcd p.1 p.2

/-- The number the new version prints for a line with three numbers. -/
def gcd3 (a b c : Nat) : Nat := Nat.gcd (Nat.gcd a b) c

#guard gcdOfPair (12, 18) == 6
#guard gcd3 12 18 27 == 3

/-- The model: for every pair, the printed number meets the spec. -/
theorem gcdOfPair_isGcd (p : Nat × Nat) : IsGcd (gcdOfPair p) p.1 p.2 :=
  ⟨Nat.gcd_dvd_left p.1 p.2, Nat.gcd_dvd_right p.1 p.2, fun _ ha hb => Nat.dvd_gcd ha hb⟩

/-- Read the pair the other way round: the same number meets the spec for `p.2` and `p.1`. -/
-- >>> GAP g1 (core): the three parts of the model, in a new order.
theorem gcdOfPair_isGcd_swap (p : Nat × Nat) : IsGcd (gcdOfPair p) p.2 p.1 :=
  ⟨Nat.gcd_dvd_right p.1 p.2, Nat.gcd_dvd_left p.1 p.2, fun _ hb ha => Nat.dvd_gcd ha hb⟩
-- <<< GAP g1

/-- The three-number version meets the spec for three. -/
-- >>> GAP g2 (core): divisibility passes along a chain; the gcd of `a` and `b` sits in the middle.
theorem gcd3_isGcd3 (a b c : Nat) : IsGcd3 (gcd3 a b c) a b c :=
  ⟨Nat.dvd_trans (Nat.gcd_dvd_left (Nat.gcd a b) c) (Nat.gcd_dvd_left a b),
    Nat.dvd_trans (Nat.gcd_dvd_left (Nat.gcd a b) c) (Nat.gcd_dvd_right a b),
    Nat.gcd_dvd_right (Nat.gcd a b) c,
    fun _ ha hb hc => Nat.dvd_gcd (Nat.dvd_gcd ha hb) hc⟩
-- <<< GAP g2

end GcdTriples

/-- The numbers the shell prints: `gcdOfPair (a, b)` for each line with two numbers `a b`, in
order; every other line is skipped. -/
def gcdsOfLines : List String → List Nat
  | [] => []
  | line :: rest =>
    match line.splitOn " " with
    | [a, b] =>
      match a.toNat?, b.toNat? with
      | some x, some y => GcdTriples.gcdOfPair (x, y) :: gcdsOfLines rest
      | _, _ => gcdsOfLines rest
    | _ => gcdsOfLines rest

/-- Print each number of the list on its own line, first to last. -/
def printAll : List Nat → IO Unit
  | [] => return ()
  | n :: ns => do
    IO.println n
    printAll ns

/-- The shell, supplied: for each line with two numbers `a b`, print `gcdOfPair (a, b)`. -/
def main : IO Unit := do
  let stdin ← IO.getStdin
  let lines ← stdin.lines
  printAll (gcdsOfLines lines.toList)
