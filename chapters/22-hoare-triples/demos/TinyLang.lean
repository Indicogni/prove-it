-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TinyLang
The chapter's tiny imperative language, its meaning, its triples and its two proof rules, in
one file. A program is a tree of statements over a record of variables; `exec` runs it with a
budget. Two programs run here: a card payment with no loop, and a search with one.
What does each run return, and what does it return when the budget is too small?
-/
namespace TinyLang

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

/-! ## Two facts about budgets and `wp` (22-01, 22-02) -/

/-- More budget never hurts: a run that finishes with `n` units finishes, in the same state, with
any larger budget. -/
theorem exec_mono {σ : Type} (c : Cmd σ) (s s' : σ) (n m : Nat)
    (h : exec n c s = some s') (hle : n ≤ m) : exec m c s = some s' := by
  induction n generalizing c s s' m with
  | zero => cases h
  | succ n ih =>
    obtain ⟨m, rfl⟩ : ∃ k, m = k + 1 := ⟨m - 1, by omega⟩
    cases c with
    | skip => exact h
    | assign f => exact h
    | seq c₁ c₂ =>
      simp only [exec] at h ⊢
      split at h
      · next s₁ h₁ =>
        rw [ih c₁ s s₁ m h₁ (by omega)]
        exact ih c₂ s₁ s' m h (by omega)
      · cases h
    | ite t c₁ c₂ =>
      simp only [exec] at h ⊢
      split at h <;> next ht => simp only [ht]; exact ih _ s s' m h (by omega)
    | loop t c =>
      simp only [exec] at h ⊢
      split at h
      · next ht =>
        split at h
        · next s₁ h₁ =>
          simp only [ht, ih c s s₁ m h₁ (by omega)]
          exact ih (Cmd.loop t c) s₁ s' m h (by omega)
        · cases h
      · next ht =>
        simp only [ht]
        exact h

/-- The converse of `wp_sound`: a state from which every finished run of `c` ends in `Q` meets
`wp c Q`. A sequence glues two runs into one, so it needs `exec_mono`. -/
theorem wp_complete {σ : Type} (c : Cmd σ) (Q : σ → Prop) (s : σ)
    (h : ∀ fuel s', exec fuel c s = some s' → Q s') : wp c Q s := by
  induction c generalizing Q s with
  | skip => exact h 1 s rfl
  | assign f => exact h 1 (f s) rfl
  | seq c₁ c₂ ih₁ ih₂ =>
    apply ih₁
    intro n s₁ h₁
    apply ih₂
    intro m s' h₂
    apply h (max n m + 1) s'
    simp only [exec, exec_mono c₁ s s₁ n (max n m) h₁ (by omega)]
    exact exec_mono c₂ s₁ s' m (max n m) h₂ (by omega)
  | ite t c₁ c₂ ih₁ ih₂ =>
    simp only [wp]
    split
    · next ht =>
      apply ih₁
      intro n s' hr
      exact h (n + 1) s' (by simp only [exec, ht]; exact hr)
    · next ht =>
      apply ih₂
      intro n s' hr
      exact h (n + 1) s' (by simp only [exec, ht]; exact hr)
  | loop t c _ => exact h

/-- A triple holds exactly when its precondition implies the weakest precondition. -/
theorem triple_iff_wp {σ : Type} (P Q : σ → Prop) (c : Cmd σ) :
    Triple P c Q ↔ ∀ s, P s → wp c Q s :=
  ⟨fun h s hP => wp_complete c Q s (fun fuel s' hr => h.holds fuel s s' hP hr), triple_of_wp P Q c⟩

/-! ## Two programs, run -/

/-- A card payment, in cents. -/
structure Payment where
  amount : Nat
  fee : Nat
  total : Nat
  deriving Repr, DecidableEq

/-- The fee is 3 percent of the amount, rounded down, and never more than 500 cents. Then the
total is the amount plus the fee. -/
def charge : Cmd Payment :=
  Cmd.seq (Cmd.assign fun s => { s with fee := s.amount * 3 / 100 })
    (Cmd.seq
      (Cmd.ite (fun s => s.fee > 500) (Cmd.assign fun s => { s with fee := 500 }) Cmd.skip)
      (Cmd.assign fun s => { s with total := s.amount + s.fee }))

/-- info: some { amount := 2000, fee := 60, total := 2060 } -/
#guard_msgs in
#eval exec 10 charge { amount := 2000, fee := 0, total := 0 }

/-- info: some { amount := 50000, fee := 500, total := 50500 } -/
#guard_msgs in
#eval exec 10 charge { amount := 50000, fee := 0, total := 0 }

#eval exec 2 charge { amount := 50000, fee := 0, total := 0 } -- @at pay3

/-- The memory of a search: the array, the key, an index and a flag. -/
structure SearchState where
  arr : List Nat
  key : Nat
  i : Nat
  found : Bool
  deriving Repr, DecidableEq

/-- Look for `key` in `arr`, one cell at a time, and stop at the first match. -/
def search : Cmd SearchState :=
  Cmd.seq (Cmd.assign fun s => { s with i := 0, found := false })
    (Cmd.loop (fun s => s.i < s.arr.length ∧ s.found = false)
      (Cmd.ite (fun s => readAt s.arr s.i = s.key)
        (Cmd.assign fun s => { s with found := true })
        (Cmd.assign fun s => { s with i := s.i + 1 })))

/-- A batch of request IDs. -/
def batch : List Nat := [4, 8, 15, 16, 23, 42]

/-- info: some { arr := [4, 8, 15, 16, 23, 42], key := 16, i := 3, found := true } -/
#guard_msgs in
#eval exec 100 search { arr := batch, key := 16, i := 0, found := false }

/-- info: some { arr := [4, 8, 15, 16, 23, 42], key := 5, i := 6, found := false } -/
#guard_msgs in
#eval exec 100 search { arr := batch, key := 5, i := 0, found := false }

#eval exec 5 search { arr := batch, key := 5, i := 0, found := false } -- @at find3

/-! `exec` is structural recursion on the budget, so `decide` can run a closed program in a
proof. The starting values of `i` and `found` do not matter: the program sets them first. -/

example : exec 100 search { arr := batch, key := 16, i := 9, found := true }
    = some { arr := batch, key := 16, i := 3, found := true } := by
  decide

/-! ## What the conditions become -/

/-- A condition written as a `Prop` is turned into a `Bool` by `decide`, so the loop of `search`
carries `decide (…)`. `loop_rule` takes the `Prop` back out. -/
theorem search_loop_shape :
    search = Cmd.seq (Cmd.assign fun s => { s with i := 0, found := false })
      (Cmd.loop (fun s => decide (s.i < s.arr.length ∧ s.found = false))
        (Cmd.ite (fun s => decide (readAt s.arr s.i = s.key))
          (Cmd.assign fun s => { s with found := true })
          (Cmd.assign fun s => { s with i := s.i + 1 }))) := rfl

end TinyLang
