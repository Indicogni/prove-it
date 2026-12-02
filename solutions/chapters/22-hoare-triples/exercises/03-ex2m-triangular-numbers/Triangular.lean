-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Triangular
Core item, math variant, for lesson 22-03. A loop adds `1 + 2 + … + n` one term at a time. Prove
Gauss's closed form for the total, `2 * t = n * (n + 1)`: choose an invariant for the loop and
discharge its three obligations. The triple says nothing about runs that do not finish.
-/
namespace Triangular

/-- The statements of the tiny language over a state type `σ` (lesson 22-01). -/
inductive Cmd (σ : Type) where
  | skip
  | assign (f : σ → σ)
  | seq (c₁ c₂ : Cmd σ)
  | ite (t : σ → Bool) (c₁ c₂ : Cmd σ)
  | loop (t : σ → Bool) (body : Cmd σ)

/-- Run `c` from `s` with a budget of `fuel`. Each statement keeps one unit and hands the rest to
each of its parts, so the budget bounds nesting depth (for a loop, the number of passes), not
time or cost. `none` means the budget ran out, not that the program failed. -/
def exec {σ : Type} : Nat → Cmd σ → σ → Option σ
  | 0, _, _ => none
  | _ + 1, Cmd.skip, s => some s
  | _ + 1, Cmd.assign f, s => some (f s)
  | fuel + 1, Cmd.seq c₁ c₂, s =>
    match exec fuel c₁ s with
    | some s₁ => exec fuel c₂ s₁
    | none => none
  | fuel + 1, Cmd.ite t c₁ c₂, s => if t s then exec fuel c₁ s else exec fuel c₂ s
  | fuel + 1, Cmd.loop t c, s =>
    if t s then
      match exec fuel c s with
      | some s₁ => exec fuel (Cmd.loop t c) s₁
      | none => none
    else some s

/-- `Triple P c Q`: every finished run of `c` from a state meeting `P` ends in one meeting `Q`. -/
structure Triple {σ : Type} (P : σ → Prop) (c : Cmd σ) (Q : σ → Prop) : Prop where
  holds : ∀ fuel s s', P s → exec fuel c s = some s' → Q s'

/-- `wp c Q`: the weakest precondition of `c` for `Q`, computed backward (lesson 22-02). -/
def wp {σ : Type} : Cmd σ → (σ → Prop) → σ → Prop
  | Cmd.skip, Q => Q
  | Cmd.assign f, Q => fun s => Q (f s)
  | Cmd.seq c₁ c₂, Q => wp c₁ (wp c₂ Q)
  | Cmd.ite t c₁ c₂, Q => fun s => if t s then wp c₁ Q s else wp c₂ Q s
  | Cmd.loop t c, Q => fun s => ∀ fuel s', exec fuel (Cmd.loop t c) s = some s' → Q s'

/-- A state that meets `wp c Q` ends, after any finished run of `c`, in a state that meets `Q`. -/
theorem wp_sound {σ : Type} (c : Cmd σ) (Q : σ → Prop) (fuel : Nat) (s s' : σ)
    (hwp : wp c Q s) (hexec : exec fuel c s = some s') : Q s' := by
  induction fuel generalizing c Q s s' with
  | zero => cases hexec
  | succ fuel ih =>
    cases c with
    | skip => cases hexec; exact hwp
    | assign f => cases hexec; exact hwp
    | seq c₁ c₂ =>
      simp only [exec] at hexec
      split at hexec
      · next s₁ h₁ => exact ih c₂ Q s₁ s' (ih c₁ (wp c₂ Q) s s₁ hwp h₁) hexec
      · cases hexec
    | ite t c₁ c₂ =>
      simp only [exec] at hexec
      simp only [wp] at hwp
      split at hexec <;> next ht => simp only [ht] at hwp; exact ih _ Q s s' hwp hexec
    | loop t c => exact hwp (fuel + 1) s' hexec

/-- To prove a triple, show that the precondition implies the weakest precondition. -/
theorem triple_of_wp {σ : Type} (P Q : σ → Prop) (c : Cmd σ) (h : ∀ s, P s → wp c Q s) :
    Triple P c Q := by
  constructor
  intro fuel s s' hP hexec
  exact wp_sound c Q fuel s s' (h s hP) hexec

/-- Two triples chain when the middle condition `R` matches. -/
theorem seq_rule {σ : Type} (P R Q : σ → Prop) (c₁ c₂ : Cmd σ)
    (h₁ : Triple P c₁ R) (h₂ : Triple R c₂ Q) : Triple P (Cmd.seq c₁ c₂) Q := by
  constructor
  intro fuel s s' hP hexec
  cases fuel with
  | zero => cases hexec
  | succ fuel =>
    simp only [exec] at hexec
    split at hexec
    · next s₁ hs₁ => exact h₂.holds fuel s₁ s' (h₁.holds fuel s s₁ hP hs₁) hexec
    · cases hexec

/-- The loop rule (lesson 22-03): the invariant `inv` holds at the `start`, each `step` keeps it,
and at the `finish` it gives the postcondition with the failed condition. -/
theorem loop_rule {σ : Type} (P inv Q : σ → Prop) (t : σ → Prop) [DecidablePred t] (c : Cmd σ)
    (start : ∀ s, P s → inv s)
    (step : ∀ s, inv s → t s → wp c inv s)
    (finish : ∀ s, inv s → ¬ t s → Q s) :
    Triple P (Cmd.loop (fun s => decide (t s)) c) Q := by
  constructor
  intro fuel s s' hP hexec
  have hinv := start s hP
  clear hP
  induction fuel generalizing s with
  | zero => cases hexec
  | succ fuel ih =>
    simp only [exec] at hexec
    split at hexec
    · next ht =>
      split at hexec
      · next s₁ hs₁ =>
        exact ih s₁ hexec (wp_sound c inv fuel s s₁ (step s hinv (by simpa using ht)) hs₁)
      · cases hexec
    · next ht =>
      cases hexec
      exact finish _ hinv (by simpa using ht)
/-- The bound `n`, the counter `i`, and `t`, the running total `1 + 2 + … + i`. -/
structure Tri where
  n : Nat
  i : Nat
  t : Nat
  deriving Repr, DecidableEq

/-- `i := 0; t := 0; while i < n do (i := i + 1; t := t + i)` -/
def triangle : Cmd Tri :=
  Cmd.seq (Cmd.assign fun s => { s with i := 0, t := 0 })
    (Cmd.loop (fun s => s.i < s.n)
      (Cmd.seq (Cmd.assign fun s => { s with i := s.i + 1 })
        (Cmd.assign fun s => { s with t := s.t + s.i })))

/-- Twice the total of `1, 2, …, n` is `n * (n + 1)`. -/
theorem triangle_closed :
    Triple (fun _ => True) triangle (fun s => 2 * s.t = s.n * (s.n + 1)) := by
  -- >>> GAP g1 (core): pick an invariant for the loop, then prove the triple.
  unfold triangle
  apply seq_rule _ (fun s => s.i ≤ s.n ∧ 2 * s.t = s.i * (s.i + 1)) _
  · apply triple_of_wp
    intro s h
    simp only [wp]
    simp
  · apply loop_rule _ (fun s => s.i ≤ s.n ∧ 2 * s.t = s.i * (s.i + 1)) _
    · intro s h
      exact h
    · intro s hinv ht
      simp only [wp]
      grind
    · intro s hinv ht
      grind
  -- <<< GAP g1

end Triangular
