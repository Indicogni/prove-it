-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# HiddenDifferences
Lesson 30-05: pairs of statements that look alike on screen. For each pair, what does Lean
refuse, and what does a fuller printing (`pp.all`, `pp.coercions`) or `#print` show that the
normal printing hides?
-/
namespace HiddenDifferences

/-! ## Two subtractions that print alike -/

/-- info: ∀ (a b : ℕ), 0 ≤ a - b : Prop -/
#guard_msgs in
#check ∀ a b : ℕ, 0 ≤ a - b

/-- info: ∀ (a b : ℤ), 0 ≤ a - b : Prop -/
#guard_msgs in
#check ∀ a b : ℤ, 0 ≤ a - b

/--
info: ∀ (a b : Nat),
  @LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))
    (@HSub.hSub.{0, 0, 0} Nat Nat Nat (@instHSub.{0} Nat instSubNat) a b) : Prop
-/
#guard_msgs (whitespace := lax) in
set_option pp.all true in
#check ∀ a b : ℕ, 0 ≤ a - b

/--
info: ∀ (a b : Int),
  @LE.le.{0} Int Int.instLEInt (@OfNat.ofNat.{0} Int (nat_lit 0) (@instOfNat (nat_lit 0)))
    (@HSub.hSub.{0, 0, 0} Int Int Int (@instHSub.{0} Int Int.instSub) a b) : Prop
-/
#guard_msgs (whitespace := lax) in
set_option pp.all true in
#check ∀ a b : ℤ, 0 ≤ a - b

/-! ## A cast in two places -/

/--
info: ∀ (m n : ℕ), (OfNat.ofNat 2 * m * n).cast ≤ m.cast ^ OfNat.ofNat 2 + n.cast ^ OfNat.ofNat 2 : Prop
-/
#guard_msgs (whitespace := lax) in
set_option pp.coercions false in
#check ∀ m n : ℕ, ((2 * m * n : ℕ) : ℝ) ≤ (m : ℝ) ^ 2 + (n : ℝ) ^ 2

/-- info: ∀ (m n : ℕ), 2 * ↑m * ↑n ≤ ↑m ^ 2 + ↑n ^ 2 : Prop -/
#guard_msgs in
#check ∀ m n : ℕ, 2 * (m : ℝ) * n ≤ (m : ℝ) ^ 2 + (n : ℝ) ^ 2

/-! ## `≥` is not `≤` to `rw` -/

/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  0 ≤ ?m.16 - ?m.17
in the target expression
  a - b ≥ 0

a b : ℝ
h : b ≤ a
⊢ a - b ≥ 0
-/
#guard_msgs in
example (a b : ℝ) (h : b ≤ a) : a - b ≥ 0 := by
  rw [sub_nonneg]
  exact h

example (a b : ℝ) (h : b ≤ a) : 0 ≤ a - b := by
  rw [sub_nonneg]
  exact h

/-! ## A finite set is not a set -/

/--
error: Application type mismatch: The argument
  h
has type
  x ∈ Set.Iio 5
but is expected to have type
  x ∈ Finset.range 5
in the application
  Finset.mem_range.mp h
-/
#guard_msgs in
example (x : ℕ) (h : x ∈ Set.Iio 5) : x < 5 := Finset.mem_range.mp h

example (x : ℕ) (h : x ∈ Finset.range 5) : x < 5 := Finset.mem_range.mp h

/-! ## Mathlib's definition of a prime -/

/--
info: def Nat.Prime : ℕ → Prop :=
fun p => Irreducible p
-/
#guard_msgs in
#print Nat.Prime

/--
info: Nat.prime_def {p : ℕ} : Nat.Prime p ↔ 2 ≤ p ∧ ∀ (m : ℕ), m ∣ p → m = 1 ∨ m = p
-/
#guard_msgs (whitespace := lax) in
#check Nat.prime_def

end HiddenDifferences
