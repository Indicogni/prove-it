-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OddSquares
Lesson 22-03's math example. A loop adds the odd numbers `1, 3, 5, …` one at a time, `n` of
them. The postcondition says the total is `n * n`. Which invariant turns that into three small
proofs? The triple is about runs that finish; it does not say the loop stops.
-/
namespace OddSquares

/-- Cell `i` of a list of numbers. Past the end it reads `0`, the default `xs[i]!` returns there,
without the panic message `xs[i]!` prints. -/
def readAt : List Nat → Nat → Nat
  | [], _ => 0
  | x :: _, 0 => x
  | _ :: xs, i + 1 => readAt xs i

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
/-- A running total of the first `i` odd numbers, and how many to add, `n`. -/
structure OddSum where
  n : Nat
  i : Nat
  sum : Nat
  deriving Repr, DecidableEq

/-- `i := 0; sum := 0; while i < n do (sum := sum + 2 * i + 1; i := i + 1)`. -/
def oddSum : Cmd OddSum :=
  Cmd.seq (Cmd.assign fun s => { s with i := 0, sum := 0 })
    (Cmd.loop (fun s => s.i < s.n)
      (Cmd.seq (Cmd.assign fun s => { s with sum := s.sum + 2 * s.i + 1 })
        (Cmd.assign fun s => { s with i := s.i + 1 })))

#eval exec 100 oddSum { n := 5, i := 0, sum := 0 } -- @at run5

/-- The sum of the first `n` odd numbers is `n * n`. -/
theorem oddSum_square : Triple (fun _ => True) oddSum (fun s => s.sum = s.n * s.n) := by
  unfold oddSum -- @at o1
  apply seq_rule _ (fun s => s.i ≤ s.n ∧ s.sum = s.i * s.i) _ -- @at o2
  · apply triple_of_wp -- @at o3
    intro s h -- @at o4
    simp only [wp] -- @at o5
    simp -- @at o6
  · apply loop_rule _ (fun s => s.i ≤ s.n ∧ s.sum = s.i * s.i) _ -- @at o7
    · intro s h -- @at o8
      exact h -- @at o9
    · intro s hinv ht -- @at o10
      simp only [wp] -- @at o11
      grind -- @at o12
    · intro s hinv ht -- @at o13
      grind -- @at o14

end OddSquares
