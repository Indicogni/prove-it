-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RetryFix
Checkpoint CP3-S, states task 1. `attempt/RetryAttempt.lean` tries this statement with an
invariant that Lean refuses at one obligation. Here you prove the same statement, with an invariant
of your own. It says nothing about the request itself, about whether the loop stops, or about a
backoff that grows from one attempt to the next. `backoffWait_total`, at the end, is about the
release that doubles the backoff, shipped as a Lean `for` loop.
-/
namespace RetryFix

/-- The statements of the tiny language, over a state type `σ` (a record with one field per
variable). Expressions and conditions are Lean functions of the state; the statements around
them are data.

* `skip` does nothing.
* `assign f` replaces the state `s` by `f s`; `fun s => { s with x := e }` assigns `e` to `x`.
* `seq c₁ c₂` runs `c₁`, then `c₂`.
* `ite t c₁ c₂` runs `c₁` if `t` holds, otherwise `c₂`.
* `loop t c` runs `c` again and again while `t` holds: a while loop. -/
inductive Cmd (σ : Type) where
  | skip
  | assign (f : σ → σ)
  | seq (c₁ c₂ : Cmd σ)
  | ite (t : σ → Bool) (c₁ c₂ : Cmd σ)
  | loop (t : σ → Bool) (body : Cmd σ)
  deriving Inhabited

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

/-- `Triple P c Q`: every run of `c` that starts in a state meeting `P` and finishes within some
budget ends in a state meeting `Q`. It says nothing about runs that never finish. -/
structure Triple {σ : Type} (P : σ → Prop) (c : Cmd σ) (Q : σ → Prop) : Prop where
  holds : ∀ fuel s s', P s → exec fuel c s = some s' → Q s'

/-- `wp c Q`: the weakest precondition. The condition a state must meet before `c` so that `Q`
holds after it. It flows backward through assignments, sequences and branches by a formula; at a
loop it can only restate the question. Like `Triple`, it ignores runs that never finish, which
makes it what Dijkstra called the weakest liberal precondition; without loops the two agree. -/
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
    | skip =>
      simp only [exec] at hexec
      cases hexec
      exact hwp
    | assign f =>
      simp only [exec] at hexec
      cases hexec
      exact hwp
    | seq c₁ c₂ =>
      simp only [exec] at hexec
      split at hexec
      · next s₁ h₁ =>
        exact ih c₂ Q s₁ s' (ih c₁ (wp c₂ Q) s s₁ hwp h₁) hexec
      · cases hexec
    | ite t c₁ c₂ =>
      simp only [exec] at hexec
      simp only [wp] at hwp
      split at hexec
      · next ht =>
        simp only [ht] at hwp
        exact ih c₁ Q s s' hwp hexec
      · next ht =>
        simp only [ht] at hwp
        exact ih c₂ Q s s' hwp hexec
    | loop t c =>
      exact hwp (fuel + 1) s' hexec

/-- The loop rule. Name an invariant `inv` and prove three things: it holds at the `start`, each
pass of the body (`step`) keeps it when the condition `t` holds, and at the `finish`, the
invariant together with the failed condition gives the postcondition. -/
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

/-- The retry loop's state: `tries` is the number of attempts made so far, `limit` the number
allowed, `waited` the milliseconds slept so far. -/
structure Retry where
  tries : Nat
  limit : Nat
  waited : Nat
  deriving Repr, DecidableEq

/-- Every attempt failed: try again, after a fixed backoff of 250 ms, while attempts are left. (The
request itself is left out: only the counts matter here.) -/
def retryAll : Cmd Retry :=
  Cmd.loop (fun s => s.tries < s.limit)
    (Cmd.assign fun s => { s with tries := s.tries + 1, waited := s.waited + 250 })

/-- The library's next release doubles the backoff: 250 ms before the first attempt, 500 ms before
the second, 1000 ms before the third, and so on. This version ships as Lean code, not as a model in
the tiny language: a `for` loop over the attempt numbers `0, 1, …, limit - 1`, for a request that
fails every time, that returns the milliseconds slept. -/
def backoffWait (limit : Nat) : Nat := Id.run do
  let mut waited := 0
  for i in List.range limit do
    waited := waited + 250 * 2 ^ i
  return waited

-- >>> GAP helpers (read-state): state and prove the lemmas your proof of `backoffWait_total` uses.
/-- Step one: the loop is a fold over the attempt numbers. -/
theorem backoffWait_eq_foldl (limit : Nat) :
    backoffWait limit = (List.range limit).foldl (fun w i => w + 250 * 2 ^ i) 0 := by
  simp [backoffWait]

/-- Step two: the fold from 0 over the first `n` attempt numbers. The new attempt joins at the end
of `List.range`, so the claim from 0 is enough and nothing needs generalizing. -/
theorem foldl_backoff (n : Nat) :
    (List.range n).foldl (fun w i => w + 250 * 2 ^ i) 0 + 250 = 250 * 2 ^ n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil]
    omega
-- <<< GAP helpers

/-- Started with no attempt made and nothing slept, a call that gives up has made every attempt
allowed and has slept 250 ms for each. -/
theorem retryAll_waits :
    Triple (fun s => s.tries = 0 ∧ s.waited = 0) retryAll
      (fun s => s.tries = s.limit ∧ s.waited = 250 * s.limit) := by
  -- >>> GAP g1 (read-state): prove the triple with an invariant that also gives the finish
  apply loop_rule _ (fun s => s.tries ≤ s.limit ∧ s.waited = 250 * s.tries) _
  · intro s h
    omega
  · intro s hinv ht
    simp only [wp]
    omega
  · intro s hinv ht
    omega
  -- <<< GAP g1

/-- Witness: a call allowed 3 attempts meets the precondition, and its run ends after 3 attempts
with 750 ms slept. -/
theorem retryAll_waits_witness :
    (({ tries := 3, limit := 3, waited := 750 } : Retry).tries
        = ({ tries := 3, limit := 3, waited := 750 } : Retry).limit) ∧
      ({ tries := 3, limit := 3, waited := 750 } : Retry).waited
        = 250 * ({ tries := 3, limit := 3, waited := 750 } : Retry).limit :=
  retryAll_waits.holds 10 { tries := 0, limit := 3, waited := 0 } { tries := 3, limit := 3, waited := 750 }
    ⟨rfl, rfl⟩ (by decide)

/-- With the doubling backoff, a call that gives up after `limit` attempts has slept 250 ms less
than `250 * 2 ^ limit`: 250 + 500 + 1000 = 1750 for 3 attempts, against 2000. -/
theorem backoffWait_total (limit : Nat) : backoffWait limit + 250 = 250 * 2 ^ limit := by
  -- >>> GAP g2 (read-state): prove the total wait of the shipped loop
  rw [backoffWait_eq_foldl, foldl_backoff]
  -- <<< GAP g2

end RetryFix
