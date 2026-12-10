-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Std.Tactic.BVDecide
import Std.WP
/-!
# Tactics
Registry demos for generated/tactics.core.json (AUTHORING 3.7 rule 4). Each `-- @entry <id>`
region shows one registry entry on the pinned toolchain; `./prove dev tactics` elaborates this file
and confirms the entry's syntax kind inside its region. Regions run in file order.
-/
namespace Tactics

-- @entry rfl
example : 2 + 2 = 4 := by
  rfl

-- @entry decide
example : 2 + 2 = 4 := by
  decide

-- @entry exact
example (p : Prop) (hp : p) : p := by
  exact hp

-- @entry trivial
example : True := by
  trivial

-- @entry sorry
example (p : Prop) : p := by
  sorry

-- @entry constructor
example (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  constructor
  exact hp
  exact hq

-- @entry cdot
example (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  constructor
  · exact hp
  · exact hq

-- @entry intro
example (p : Prop) : p → p := by
  intro hp
  exact hp

-- @entry apply
example (p q : Prop) (hpq : p → q) (hp : p) : q := by
  apply hpq
  exact hp

-- @entry assumption
example (p : Prop) (hp : p) : p := by
  assumption

-- @entry have
example (p : Prop) (hp : p) : p := by
  have h : p := hp
  exact h

-- @entry show
example (p : Prop) (hp : p) : p := by
  show p
  exact hp

-- @entry suffices
example (p : Prop) (hp : p) : p := by
  suffices h : p by exact h
  exact hp

-- @entry obtain
example (p q : Prop) (h : p ∧ q) : q := by
  obtain ⟨_, hq⟩ := h
  exact hq

-- @entry cases
example (p q : Prop) (h : p ∨ q) : q ∨ p := by
  cases h with
  | inl hp => exact Or.inr hp
  | inr hq => exact Or.inl hq

-- @entry rcases
example (p q : Prop) (h : p ∨ q) : q ∨ p := by
  rcases h with hp | hq
  exact Or.inr hp
  exact Or.inl hq

-- @entry left
example (p q : Prop) (hp : p) : p ∨ q := by
  left
  exact hp

-- @entry right
example (p q : Prop) (hq : q) : p ∨ q := by
  right
  exact hq

-- @entry exfalso
example (p : Prop) (h : False) : p := by
  exfalso
  exact h

-- @entry contradiction
example (p q : Prop) (hp : p) (hn : ¬p) : q := by
  contradiction

-- @entry case
example (p : Prop) (hp : p) : p ↔ p := by
  constructor
  case mp => intro h; exact h
  case mpr => intro _; exact hp

-- @entry next
example (p : Prop) (hp : p) : p ∧ p := by
  constructor
  next => exact hp
  next => exact hp

-- @entry all_goals
example (p : Prop) (hp : p) : p ∧ p := by
  constructor
  all_goals exact hp

-- @entry then-all
example (p : Prop) (hp : p) : p ∧ p := by
  constructor <;> exact hp

-- @entry by_cases
example (p : Prop) : p ∨ ¬p := by
  by_cases h : p
  exact Or.inl h
  exact Or.inr h

-- @entry specialize
example (f : Nat → Nat) (h : ∀ x, f x = x) : f 2 = 2 := by
  specialize h 2
  exact h

-- @entry rintro
example (p q : Prop) : p ∧ q → p := by
  rintro ⟨hp, _⟩
  exact hp

-- @entry exists
example : ∃ n : Nat, n = n := by
  exists 0

-- @entry refine
example : ∃ n : Nat, n = 0 := by
  refine ⟨0, ?_⟩
  rfl

-- @entry unfold
def double (n : Nat) : Nat := n + n
example : double 2 = 4 := by
  unfold double
  rfl

-- @entry change
example : 2 + 2 = 4 := by
  change 4 = 4
  rfl

-- @entry rw
example (a b : Nat) (h : a = b) : b = a := by
  rw [h]

-- @entry symm
example (a b : Nat) (h : a = b) : b = a := by
  symm
  exact h

-- @entry rw-at
example (a b : Nat) (h : a = b) (h2 : b = 3) : a = 3 := by
  rw [h2] at h
  exact h

-- @entry rwa
example (a b : Nat) (h : a = b) (h2 : b = 3) : a = 3 := by
  rwa [h2] at h

-- @entry rwa-goal
example (a b : Nat) (h : a = b) (h2 : b = 7) : a = 7 := by
  rwa [h]

-- @entry funext
example (f g : Nat → Nat) (h : ∀ x, f x = g x) : f = g := by
  funext x
  exact h x

-- @entry calc
example (a b c : Nat) (h1 : a = b) (h2 : b = c) : a = c := by
  calc a = b := h1
    _ = c := h2

-- @entry omega
example (x : Nat) (h : x < 3) : x < 5 := by
  omega

-- @entry induction
example (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih => omega

-- @entry induction-generalizing
example (n m : Nat) : n + m = m + n := by
  induction n generalizing m with
  | zero => omega
  | succ k ih => omega

-- @entry revert
example (n : Nat) (h : n = 1) : n = 1 := by
  revert h
  intro h
  exact h

-- @entry clear
example (n : Nat) (h : n = 1) (h2 : n = 1) : n = 1 := by
  clear h2
  exact h

-- @entry induction-using
example (n : Nat) : n = n := by
  induction n using Nat.strongRecOn with
  | ind n ih => rfl

-- @entry fun_induction
def countdown : Nat → Nat
  | 0 => 0
  | n + 1 => countdown n
example (n : Nat) : countdown n = 0 := by
  fun_induction countdown n <;> simp_all [countdown]

-- @entry fun_cases
example (n : Nat) : countdown n = countdown n := by
  fun_cases countdown n <;> rfl

-- @entry cases-indexed
inductive Ev : Nat → Prop
  | zero : Ev 0
  | step {n : Nat} : Ev n → Ev (n + 2)
example (n : Nat) (h : Ev (n + 2)) : Ev n := by
  cases h with
  | step h' => exact h'

-- @entry induction-indexed
example (n : Nat) (h : Ev n) : n % 2 = 0 := by
  induction h with
  | zero => rfl
  | step _ ih => omega

-- @entry split
example (b : Bool) : (if b then 1 else 1) = 1 := by
  split <;> rfl

-- @entry simp
example (xs : List Nat) : (xs ++ []).length = xs.length := by
  simp

-- @entry simp-only
example (xs : List Nat) : (xs ++ []).length = xs.length := by
  simp only [List.append_nil]

-- @entry simp?
example (xs : List Nat) : (xs ++ []).length = xs.length := by
  simp?

-- @entry simp_all
example (p : Prop) (h : p) : p ∧ True := by
  simp_all

-- @entry grind
example (a b : Nat) (h : a = b) : b = a := by
  grind

-- @entry try?
example (a : Nat) : a + 0 = a := by
  try?

-- @entry try
example (a : Nat) : a = a := by
  try rfl

-- @entry first
example (a : Nat) : a = a := by
  first | rfl | omega

-- @entry simpa
example (p : Prop) (h : p ∧ True) : p := by
  simpa using h

-- @entry exact?
example (a b : Nat) : a + b = b + a := by
  exact?

-- @entry apply?
example (a b : Nat) : a + b = b + a := by
  apply?

-- @entry rw?
example (a b : Nat) : a + b = b + a := by
  rw?

-- @entry show_term
example (a b : Nat) : a + b = b + a := by
  show_term omega

-- @entry trace_state
example (a : Nat) : a = a := by
  trace_state
  rfl

-- @entry rename_i
example : ∀ _ : Nat, True := by
  intro
  rename_i x
  trivial

-- @entry ext
example (f g : Nat → Nat) (h : ∀ x, f x = g x) : f = g := by
  ext x
  exact h x

-- @entry subst
example (a b : Nat) (h : a = b) : b = a := by
  subst h
  rfl

-- @entry push_cast
example (n : Nat) (h : ((n + 1 : Nat) : Int) = 3) : (n : Int) + 1 = 3 := by
  push_cast at h
  exact h

-- @entry norm_cast
example (n : Nat) (h : (n : Int) = 2) : n = 2 := by
  norm_cast at h

-- @entry exact_mod_cast
example (n : Nat) (h : n = 2) : (n : Int) = 2 := by
  exact_mod_cast h

-- @entry bv_decide
example (x : BitVec 8) : x &&& x = x := by
  bv_decide

-- @entry decide-kernel
example : 2 + 2 = 4 := by
  decide +kernel

-- @entry injection
example (a b : Nat) (h : Nat.succ a = Nat.succ b) : a = b := by
  injection h

-- @entry nofun
example : ¬ False := by
  nofun

-- @entry generalize
example (n : Nat) : n + 0 = n + 0 := by
  generalize n + 0 = k
  rfl

-- @entry conv
example (a b : Nat) : a + b = b + a := by
  conv => lhs; rw [Nat.add_comm]

-- @entry repeat
example (p : Prop) (h : p) : p ∧ p := by
  constructor
  repeat exact h

-- @entry iterate
example (p : Prop) (h : p) : p ∧ p := by
  constructor
  iterate 2 exact h

-- @entry cases-eq
example (xs : List Nat) : xs.length = 0 ∨ 0 < xs.length := by
  cases h : xs.length with
  | zero => exact Or.inl rfl
  | succ k => exact Or.inr (Nat.succ_pos k)

-- @entry rcases-eq
example (xs : List Nat) : xs.head? = none ∨ xs ≠ [] := by
  rcases h : xs.head? with _ | x
  · exact Or.inl rfl
  · exact Or.inr (fun hx => by simp [hx] at h)

-- @entry induction-expr
example (k : Nat) : 0 + k / 2 = k / 2 := by
  induction k / 2 with
  | zero => rfl
  | succ m ih => omega

-- @entry set-option-pp
example (xs : List Nat) : xs ++ [] = xs := by
  set_option pp.explicit true in
  simp

-- @entry macro-defined
macro "split_and" : tactic => `(tactic| constructor)

example (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  split_and
  exact hp
  exact hq

-- @entry vcgen
def vcgenSum (xs : List Nat) : Id Nat := do
  let mut s := 0
  for x in xs do
    s := s + x
  return s

open Std.WP in
set_option experimental.vcgen true in
example (xs : List Nat) : ⦃ True ⦄ vcgenSum xs ⦃ fun r => r = xs.sum ⦄ := by
  unfold vcgenSum
  vcgen invariants
  · fun pref _ s => s = pref.sum
  all_goals grind

-- @entry with_reducible
example : (fun n : Nat => n) 3 = 3 := by
  with_reducible rfl

end Tactics
