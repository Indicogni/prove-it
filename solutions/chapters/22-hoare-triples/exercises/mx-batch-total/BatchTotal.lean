-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BatchTotal
A loop in the chapter's tiny language adds up a batch of charges, and a recursive function on
lists says what the total should be. The file leaves out overflow (a `Nat` has none) and runs
that never finish.
-/
namespace BatchTotal

/-! ## Block L (22-01): the language and what its programs mean -/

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

/-! ## Block H (22-02): triples and weakest preconditions -/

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

/-! ## Block W (22-03): the loop rule -/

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

/-! ## The program and its specification -/

/-- The memory of the summing loop: the batch (cents), an index and the running total. -/
structure SumState where
  arr : List Nat
  i : Nat
  acc : Nat
  deriving Repr, DecidableEq

/-- Set the running total and the index to zero, then add the cells one at a time. -/
def batchTotal : Cmd SumState :=
  Cmd.seq (Cmd.assign fun s => { s with acc := 0, i := 0 })
    (Cmd.loop (fun s => s.i < s.arr.length)
      (Cmd.assign fun s => { s with acc := s.acc + readAt s.arr s.i, i := s.i + 1 }))

/-- The total of a batch, by recursion on the list: the specification. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- The total of the first `i` cells of `a`, by recursion on the index. -/
def sumFirst (a : List Nat) : Nat → Nat
  | 0 => 0
  | i + 1 => sumFirst a i + readAt a i

-- >>> GAP helpers (mixed): lemmas of your own about sumFirst.
theorem sumFirst_cons (x : Nat) (xs : List Nat) (i : Nat) :
    sumFirst (x :: xs) (i + 1) = x + sumFirst xs i := by
  induction i with
  | zero =>
    simp only [sumFirst, readAt]
    omega
  | succ n ih =>
    simp only [sumFirst] at ih
    simp only [sumFirst, readAt]
    omega
-- <<< GAP helpers

-- >>> GAP g1 (mixed): the first length-of-a cells of a add up to the total of a.
theorem sumFirst_length (a : List Nat) : sumFirst a a.length = total a := by
  induction a with
  | nil =>
    rfl
  | cons x xs ih =>
    simp only [List.length]
    rw [sumFirst_cons, ih]
    rfl
-- <<< GAP g1

-- >>> GAP g2 (mixed): the loop ends with the total of the batch in acc.
theorem batchTotal_correct :
    Triple (fun _ => True) batchTotal (fun s => s.acc = total s.arr) := by
  unfold batchTotal
  apply seq_rule _ (fun s => s.i ≤ s.arr.length ∧ s.acc = sumFirst s.arr s.i) _
  · apply triple_of_wp
    intro s _
    simp only [wp]
    refine ⟨?_, ?_⟩
    · omega
    · rfl
  · apply loop_rule
    · intro s h
      exact h
    · intro s hinv ht
      obtain ⟨hle, hacc⟩ := hinv
      simp only [wp]
      refine ⟨?_, ?_⟩
      · omega
      · simp only [sumFirst]
        omega
    · intro s hinv ht
      obtain ⟨hle, hacc⟩ := hinv
      have hend : s.i = s.arr.length := by omega
      rw [hacc, hend]
      exact sumFirst_length s.arr
-- <<< GAP g2

end BatchTotal
