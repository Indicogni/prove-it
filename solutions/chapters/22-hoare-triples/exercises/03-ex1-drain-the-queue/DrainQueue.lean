-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DrainQueue
Warm-up for lesson 22-03. A worker drains a queue of jobs one at a time. The invariant, the start
and the finish are written for you; prove the step: one pass of the body keeps the invariant. The
triple says nothing about whether the worker stops, or about jobs added while it runs.
-/
namespace DrainQueue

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
/-- A worker's view of a job queue: jobs still `pending`, jobs `done`, and the batch size `total`. -/
structure Queue where
  pending : Nat
  done : Nat
  total : Nat
  deriving Repr, DecidableEq

/-- `while pending > 0 do (pending := pending - 1; done := done + 1)`. -/
def drain : Cmd Queue :=
  Cmd.loop (fun s => s.pending > 0)
    (Cmd.seq (Cmd.assign fun s => { s with pending := s.pending - 1 })
      (Cmd.assign fun s => { s with done := s.done + 1 }))

/-- Nothing done and the whole batch pending at the start; the whole batch done at the end. The
invariant: every job is either pending or done. -/
theorem drain_done :
    Triple (fun s => s.done = 0 ∧ s.pending = s.total) drain (fun s => s.done = s.total) := by
  apply loop_rule _ (fun s => s.pending + s.done = s.total) _
  · intro s h
    omega
  · intro s hinv ht
    -- >>> GAP g1 (warm-up): one pass of the body keeps `pending + done = total`.
    simp only [wp]
    omega
    -- <<< GAP g1
  · intro s hinv ht
    omega

/-- Witness: a batch of three jobs meets the precondition, and the run that drains it ends with
three jobs done. -/
theorem drain_done_witness :
    ({ pending := 0, done := 3, total := 3 } : Queue).done
      = ({ pending := 0, done := 3, total := 3 } : Queue).total :=
  drain_done.holds 10 { pending := 3, done := 0, total := 3 } { pending := 0, done := 3, total := 3 }
    ⟨rfl, rfl⟩ (by decide)

end DrainQueue
