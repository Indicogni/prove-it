-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClassifyEvidence
Maintainer evidence for `ANSWERS.md` (not a learner file). Each answer that says what Lean does is a
declaration or a check here, numbered by question. A move that fails is shown with
`fail_if_success` (it succeeds only when the move fails), and a statement Lean refuses with
`#guard_msgs`, so the file builds and still records the failure. Checked by `./prove check` with
`ClassifyEvidence.check.toml` (`expect = "pass"`).
-/
namespace ClassifyEvidence

/-! ## Q1: `by_cases` on a decidable claim needs no axiom; on an arbitrary `Prop` it needs choice -/
theorem zero_or_not (n : Nat) : n = 0 ∨ ¬ n = 0 := by
  by_cases h : n = 0
  · exact Or.inl h
  · exact Or.inr h

theorem any_or_not (p : Prop) : p ∨ ¬ p := by
  by_cases h : p
  · exact Or.inl h
  · exact Or.inr h

/-- info: 'ClassifyEvidence.zero_or_not' does not depend on any axioms -/
#guard_msgs in
#print axioms zero_or_not

/-- info: 'ClassifyEvidence.any_or_not' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms any_or_not

/-! ## Q2: `decide` on numerals and `rfl` use no axiom; `omega` uses two, and not choice -/
theorem gcd_twelve_eighteen : Nat.gcd 12 18 = 6 := by decide

theorem add_one_le (a b : Nat) (h : a < b) : a + 1 ≤ b := by omega

theorem add_zero' (n : Nat) : n + 0 = n := rfl

/-- info: 'ClassifyEvidence.gcd_twelve_eighteen' does not depend on any axioms -/
#guard_msgs in
#print axioms gcd_twelve_eighteen

/-- info: 'ClassifyEvidence.add_one_le' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms add_one_le

/-- info: 'ClassifyEvidence.add_zero'' does not depend on any axioms -/
#guard_msgs in
#print axioms add_zero'

/-! ## Q3: a function out of a quotient computes with no axiom; equality in the quotient needs
`Quot.sound` (and here `propext`, from the library lemma about remainders) -/
/-- Two counts are related when they leave the same remainder on division by 3. -/
def sameMod3 (a b : Nat) : Prop := a % 3 = b % 3

instance mod3Setoid : Setoid Nat :=
  ⟨sameMod3, ⟨fun _ => rfl, fun h => h.symm, fun h1 h2 => h1.trans h2⟩⟩

def Mod3 := Quotient mod3Setoid

def Mod3.mk (a : Nat) : Mod3 := Quotient.mk mod3Setoid a

def Mod3.rem (x : Mod3) : Nat := Quotient.lift (fun a => a % 3) (fun _ _ h => h) x

theorem rem_mk (a : Nat) : (Mod3.mk a).rem = a % 3 := rfl

theorem mk_add_three (a : Nat) : Mod3.mk (a + 3) = Mod3.mk a :=
  Quotient.sound (Nat.add_mod_right a 3)

/-- info: 'ClassifyEvidence.rem_mk' does not depend on any axioms -/
#guard_msgs in
#print axioms rem_mk

/-- info: 'ClassifyEvidence.mk_add_three' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms mk_add_three

/-! ## Q4: an intrinsic invariant must be proved at every construction -/
/-- A share in percent, with the bound carried in the type. -/
structure Percent where
  val : Nat
  le : val ≤ 100

def half : Percent := ⟨50, by decide⟩

/-- An extrinsic share: any number, with the bound a theorem beside it. -/
def clampPercent (n : Nat) : Nat := if n ≤ 100 then n else 100

theorem clampPercent_le (n : Nat) : clampPercent n ≤ 100 := by
  unfold clampPercent
  split <;> omega

/-- The field `le` of a share of 150 would need a proof of `150 ≤ 100`, which is false, so no
`Percent` with `val = 150` can be built. -/
example : ¬ (150 : Nat) ≤ 100 := by decide

/-- The extrinsic version accepts 150 and answers 100. -/
example : clampPercent 150 = 100 := by decide

/-! ## Q5: `n + 0` computes to `n`, `0 + n` does not -/
/-- A list of exactly `n` values of type `α`. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Append, by recursion on the second vector's length written second: `Vec α (m + n)`. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- The empty vector in front: the type is `Vec α (n + 0)`, which is `Vec α n` by computation. -/
example {α : Type} {n : Nat} (xs : Vec α n) : Vec.nil.append xs = xs := rfl

-- The empty vector behind: the left side has the type `Vec α (0 + n)`, the right side `Vec α n`,
-- and `0 + n` does not compute to `n` (lesson 07-01), so the equation is not even a statement.
#guard_msgs (drop info) in
#check_failure fun {α : Type} {n : Nat} (xs : Vec α n) => (xs.append Vec.nil = xs)

/-! ## Q6: `simp` depends on the library's simp set; `simp only [l]` and `rw [l]` name the lemma -/
def charge (used a : Nat) : Nat := used + a

theorem charge_charge (u a b : Nat) : charge (charge u a) b = charge u (a + b) := by
  simp [charge, Nat.add_assoc]

namespace TaggedVersion
attribute [local simp] charge_charge

/-- With the lemma tagged `@[simp]`, a bare `simp` finds it. -/
example (u : Nat) : charge (charge u 1) 2 = charge u 3 := by simp
end TaggedVersion

/-- Without the tag, a bare `simp` fails, and the two proofs that name the lemma still pass. -/
example (u : Nat) : charge (charge u 1) 2 = charge u 3 := by
  fail_if_success simp
  simp only [charge_charge]

example (u : Nat) : charge (charge u 1) 2 = charge u 3 := by
  rw [charge_charge]

/-! ## Q8 and Q9: no check here, on purpose. A `native_decide` proof and `maxHeartbeats 0` are
refused by this file's own check (AUTHORING §7.9), so the answers cite generated outputs instead:
`generated/out/12-honest-statements/demos/NativeDecideAxiom.txt` (the axiom named
`….big_sum._native.native_decide.ax_1`, and "banned construct in graded work: `native_decide`") and
`generated/out/42-proof-engineering/demos/HeartbeatsOff.txt` ("banned construct in graded work:
`set_option maxHeartbeats 0`; it removes the time limit that stops a looping proof"). -/

/-! ## Q10: "the output is in order" alone is met by a function that throws the input away -/
/-- A list is in order when each element is at most the next. -/
def Sorted : List Nat → Prop
  | [] => True
  | [_] => True
  | x :: y :: rest => x ≤ y ∧ Sorted (y :: rest)

/-- The function that returns the empty list meets the half contract for every input. -/
example (xs : List Nat) : Sorted ((fun _ => []) xs) := trivial

/-- So does the function that returns `[0, 0]`. -/
example (xs : List Nat) : Sorted ((fun _ => [0, 0]) xs) := ⟨Nat.le_refl 0, trivial⟩

/-- Neither keeps the input's elements: the half of the contract that is missing. -/
example : ((fun (_ : List Nat) => ([] : List Nat)) [3, 1, 2]) ≠ [1, 2, 3] := by decide

end ClassifyEvidence
