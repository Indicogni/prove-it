-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Mathlib
/-!
# Tactics (math package)
Registry demos for generated/tactics.math.json (AUTHORING 3.7 rule 4). Each `-- @entry <id>`
region shows one registry entry on the pinned toolchain and Mathlib tag; `./prove dev tactics`
elaborates this file in the math package and confirms the entry's syntax kind inside its region.
-/
namespace TacticsMath

-- @entry use
example : ∃ n : ℕ, 3 < n := by
  use 4
  decide

-- @entry by_contra
example (p : Prop) (h : ¬¬p) : p := by
  by_contra hp
  exact h hp

-- @entry push-not
example (f : ℕ → ℕ) (h : ¬ ∀ n, f n ≤ 3) : ∃ n, 3 < f n := by
  push Not at h
  exact h

-- @entry hint
example (a b : ℕ) (h : a ≤ b) : a < b + 1 := by
  hint

-- @entry simpa-math
example (m n : ℕ) : ((m * n : ℕ) : ℝ) ≤ (m : ℝ) * n := by
  simpa using le_refl ((m : ℝ) * n)

-- @entry push_cast
example (n : ℕ) : ((n + 1 : ℕ) : ℤ) = (n : ℤ) + 1 := by
  push_cast
  rfl

-- @entry norm_cast
example (a b : ℕ) (h : (a : ℤ) = b) : a = b := by
  norm_cast at h

-- @entry exact_mod_cast
example (a b : ℕ) (h : a < b) : (a : ℝ) < b := by
  exact_mod_cast h

-- @entry zify
example (a b : ℕ) (h : b ≤ a) : ((a - b : ℕ) : ℤ) = a - b := by
  zify [h]

-- @entry ring
example (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by
  ring

-- @entry linarith
example (a b : ℝ) (h₁ : a < b) (h₂ : b < 3) : a < 3 := by
  linarith

-- @entry norm_num
example : (2 : ℝ) + 2 = 4 := by
  norm_num

-- @entry positivity
example (a : ℝ) : 0 ≤ a ^ 2 + 1 := by
  positivity

-- @entry field_simp
example (a : ℝ) (h : a ≠ 0) : a / a = 1 := by
  field_simp

-- @entry nlinarith
example (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  nlinarith [sq_nonneg (a - b)]

-- @entry qify
example (a b : ℕ) (h : a = 2 * b) : (a : ℚ) / 2 = b := by
  qify at h
  rw [h]
  ring

-- @entry lift
example (n : ℤ) (h : 0 ≤ n) : ∃ m : ℕ, (m : ℤ) = n := by
  lift n to ℕ using h
  exact ⟨n, rfl⟩

-- @entry gcongr
example (a b c : ℝ) (h : a ≤ b) : a + c ≤ b + c := by
  gcongr

-- @entry linear_combination
example (a b : ℝ) (h : a = 2 * b) : a + b = 3 * b := by
  linear_combination h

-- @entry ring_nf
example (a : ℝ) : a + a = 2 * a := by
  ring_nf

-- @entry nth_rw
example (a b : ℕ) (h : a = b) : a + a = b + a := by
  nth_rw 1 [h]

-- @entry ext-math
example (s t : Set ℕ) (h : ∀ x, x ∈ s ↔ x ∈ t) : s = t := by
  ext x
  exact h x

-- @entry aesop
example (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  aesop

-- @entry tauto
example (p q : Prop) (h : p ∧ q) : q ∨ p := by
  tauto

-- @entry convert
example (a b : ℕ) (h : a + 0 = b) : a = b := by
  convert h using 1

-- @entry convert_to
example (a : ℕ) (h : 0 < a + 1) : 0 < 1 + a := by
  convert_to 0 < a + 1 using 1
  · ring
  · exact h

-- @entry congr-bang
example (f : ℕ → ℕ) (a b : ℕ) (h : a = b) : f a = f b := by
  congr!

-- @entry choose
example (h : ∀ n : ℕ, ∃ m, n < m) : True := by
  choose f hf using h
  trivial

-- @entry contrapose-bang
example (a : ℕ) (h : a ≠ 0 → 0 < a) : 0 < a ∨ a = 0 := by
  by_cases ha : a = 0
  · exact Or.inr ha
  · left
    contrapose! ha
    omega

-- @entry split-math
example (n : ℕ) : (if n = 0 then 1 else n) ≠ 0 := by
  split
  · decide
  · assumption

-- @entry plausible
example : ∀ n : ℕ, n + 0 = n := by
  plausible

-- @entry set
example (a b : ℝ) (h : a + b = 2) : (a + b) * 2 = 4 := by
  set s := a + b with hs
  rw [h]
  norm_num

-- @entry interval_cases
example (n : ℕ) (h : n < 3) (h' : 1 ≤ n) : n = 1 ∨ n = 2 := by
  interval_cases n
  · left; rfl
  · right; rfl

-- @entry wlog
example (a b : ℕ) : max a b = max b a := by
  wlog h : a ≤ b with H
  · exact (H b a (by omega)).symm
  · exact max_comm a b

-- @entry fin_cases
example (i : Fin 2) : i.val < 2 := by
  fin_cases i
  · decide
  · decide

-- @entry filter_upwards
example (p q : ℕ → Prop) (hp : ∀ᶠ n in Filter.atTop, p n) (hpq : ∀ n, p n → q n) :
    ∀ᶠ n in Filter.atTop, q n := by
  filter_upwards [hp] with n hn
  exact hpq n hn

-- @entry fun_prop
example : ContinuousOn (fun x : ℝ => x * x - x) (Set.Icc 1 2) := by
  fun_prop

-- @entry group
example {G : Type*} [Group G] (a b : G) : a * b * b⁻¹ = a := by
  group

-- @entry noncomm_ring
example {R : Type*} [Ring R] (a b : R) : (a + b) * (a + b) = a * a + a * b + b * a + b * b := by
  noncomm_ring

-- @entry abel
example {A : Type*} [AddCommGroup A] (a b : A) : a + b - a = b := by
  abel

end TacticsMath
