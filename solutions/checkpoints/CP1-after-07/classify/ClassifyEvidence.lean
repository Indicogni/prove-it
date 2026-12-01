-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClassifyEvidence
Maintainer evidence for `ANSWERS.md` (not a learner file). Each answer that says what Lean does
is a declaration or a check here, numbered by question. A move that fails is shown with
`fail_if_success` (it succeeds only when the move fails) or `#check_failure` (it succeeds only
when the term does not elaborate), so the file builds and still records the failure. Checked by
`./prove check` with `ClassifyEvidence.check.toml` (`expect = "pass"`).
-/
namespace ClassifyEvidence

def backoff (k : Nat) : Nat := 3 * k + 2
def Covers (t w : Nat) : Prop := w ≤ t

/-! ## Q1: a Bool, a Prop, a Type -/
example : Bool := decide (3 ∣ 12)
example : Prop := 3 ∣ 12
example : Type := Nat → Bool

/-! ## Q2: first move on `¬ ∃ k, count k = 5 ∧ count k = 6` -/
def count (k : Nat) : Nat := k
example : ¬ ∃ k : Nat, count k = 5 ∧ count k = 6 := by
  fail_if_success exists 0
  fail_if_success left
  rintro ⟨k, h5, h6⟩
  unfold count at h5 h6
  omega

/-! ## Q3: definitional or not, with `n`, `xs` and `r` unknown -/
structure Retry where
  attempt : Nat
  wait : Nat
example (r : Retry) : { r with wait := 5 }.attempt = r.attempt := rfl
example (n : Nat) : n * 0 = 0 := rfl
example (xs : List Nat) : [] ++ xs = xs := rfl
example (n : Nat) : n + 1 = Nat.succ n := rfl
#check_failure (fun (n : Nat) => (rfl : 0 * n = 0))

/-! ## Q4: no Lean claim (reading a requirement); see Q9 for the order of the quantifiers -/

/-! ## Q5: `constructor`, then `exact h1` -/
example (s : Nat → Nat) (h0 : Covers 5 (s 0)) (h1 : Covers 5 (s 1)) :
    Covers 5 (s 0) ∧ Covers 5 (s 1) := by
  constructor
  fail_if_success exact h1
  exact h0
  exact h1

/-! ## Q6: Bool, Prop, Type, Prop -/
example : Bool := backoff 3 == 11
example : Prop := ∀ k : Nat, ¬ backoff k = 10
example : Type := List Nat
example : Prop := backoff 3 = 11

/-! ## Q7: `rw [Nat.add_comm]` on `s (a + b) = s (b + a)` closes the goal -/
example (s : Nat → Nat) (a b : Nat) : s (a + b) = s (b + a) := by
  rw [Nat.add_comm]
/-- `omega` cannot do it: `s (a + b)` and `s (b + a)` are two unrelated unknowns to it. -/
example (s : Nat → Nat) (a b : Nat) : s (a + b) = s (b + a) := by
  fail_if_success omega
  rw [Nat.add_comm]

/-! ## Q8: first move with `h : ∃ k, backoff k = 21` and goal `False` -/
example (h : ∃ k : Nat, backoff k = 21) : False := by
  fail_if_success exists 0
  fail_if_success apply h
  obtain ⟨k, hk⟩ := h
  unfold backoff at hk
  omega
/-- With 20 in place of 21 the hypothesis can hold, so no proof of `False` exists. -/
example : backoff 6 = 20 := by decide

/-! ## Q9: `∃ ∀` gives `∀ ∃`, not the other way round -/
example (R : Nat → Nat → Prop) : (∃ m, ∀ n, R m n) → ∀ n, ∃ m, R m n := by
  intro h n
  obtain ⟨m, hm⟩ := h
  exact ⟨m, hm n⟩
/-- With `R m n := m = n`, Q holds and P fails. -/
example : (∀ n : Nat, ∃ m : Nat, m = n) ∧ ¬ ∃ m : Nat, ∀ n : Nat, m = n := by
  constructor
  · intro n
    exact ⟨n, rfl⟩
  · rintro ⟨m, hm⟩
    have h0 := hm 0
    have h1 := hm 1
    omega
/-- With `R m n := m ∣ n`, both hold: P with `m = 1`, Q with `m = n`. -/
example : (∃ m : Nat, ∀ n : Nat, m ∣ n) ∧ ∀ n : Nat, ∃ m : Nat, m ∣ n :=
  ⟨⟨1, fun n => ⟨n, (Nat.one_mul n).symm⟩⟩, fun n => ⟨n, Nat.dvd_refl n⟩⟩

/-! ## Q10: after `unfold backoff`, `3 * k + 2 = 2 + 3 * k` -/
example (k : Nat) : backoff k = 2 + 3 * k := by
  unfold backoff
  fail_if_success rfl
  rw [Nat.add_comm]
example (k : Nat) : backoff k = 2 + 3 * k := by
  unfold backoff
  omega
/-- `backoff 4 = 14`: `rfl` and `decide` close it; `rw [Nat.add_comm]` finds no sum to rewrite,
and `omega` does not unfold `backoff`, so to it `backoff 4` is an unknown number. -/
example : backoff 4 = 14 := by
  fail_if_success rw [Nat.add_comm]
  fail_if_success omega
  rfl
example : backoff 4 = 14 := by decide
example : backoff 4 = 14 := by
  unfold backoff
  omega

end ClassifyEvidence
