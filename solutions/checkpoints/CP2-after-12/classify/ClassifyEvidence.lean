-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClassifyEvidence
Maintainer evidence for `ANSWERS.md` (not a learner file). Each answer that says what Lean does
is a declaration or a check here, numbered by question. A move that fails is shown with
`fail_if_success` (it succeeds only when the move fails), so the file builds and still records the
failure. Checked by `./prove check` with `ClassifyEvidence.check.toml` (`expect = "pass"`).
-/
namespace ClassifyEvidence

/-! ## Q1: `omega` cannot read `a / b` for a variable `b`; the claim holds by a library lemma -/
example : ∀ a b : Nat, 0 < b → a / b * b ≤ a := by
  fail_if_success omega
  intro a b _
  exact Nat.div_mul_le_self a b
example : ∀ a ∈ List.range 21, ∀ b ∈ List.range 21, 0 < b → a / b * b ≤ a := by decide

/-! ## Q2: the three hypotheses clash -/
example (t : Nat) (h1 : 9 ≤ t) (h2 : t ≤ 17) (h3 : t % 24 = 20) : False := by
  omega

/-! ## Q3: `omega` settles it -/
example : ∀ a b : Nat, a < b → 2 * a + 1 < 2 * b + 1 := by
  fail_if_success decide
  omega

/-! ## Q4: the do-nothing filter meets the length bound -/
def spec4 (f : List Nat → List Nat) : Prop := ∀ xs : List Nat, (f xs).length ≤ xs.length
example : spec4 (fun _ => []) := by
  intro xs
  simp

/-! ## Q6: the counterexample -/
#guard [1, 2].reverse.head? == some 2
#guard [1, 2].head? == some 1

/-! ## Q7: `n = 0` meets both, through the junk value `10 / 0 = 0` -/
example : 10 / 0 = 0 ∧ 0 ≤ 5 := by decide
example (n : Nat) (h1 : 1 ≤ n) (h2 : n ≤ 5) : 2 ≤ 10 / n := by
  fail_if_success decide
  have : n = 1 ∨ n = 2 ∨ n = 3 ∨ n = 4 ∨ n = 5 := by omega
  rcases this with h | h | h | h | h <;> rw [h] <;> decide

/-! ## Q8: neither decider; an induction or a library lemma -/
example : ∀ n : Nat, n ≤ n * n := by
  fail_if_success decide
  fail_if_success omega
  intro n
  exact Nat.le_mul_self n
example (n : Nat) : n ≤ n * n := by
  induction n with
  | zero => decide
  | succ k ih =>
    rw [Nat.succ_mul, Nat.mul_succ]
    omega

/-! ## Q9: the cap at 9 dies at 10; the cap at 10 meets the statement -/
def spec9 (f : Nat → Nat) : Prop := ∀ n, f n ≤ 10 ∧ (n ≤ 10 → f n = n)
example : ¬ spec9 (fun n => min n 9) := by
  intro h
  have h10 := (h 10).2 (by decide)
  simp at h10
example : spec9 (fun n => min n 10) := by
  intro n
  simp only []
  omega

end ClassifyEvidence
