-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FirstMatch
Gate 22 twin: the first entry of a request ID in a log. A loop in the chapter's tiny language
walks the log until it meets the ID or runs off the end. You write what "the first match" means,
prove that your definition accepts and rejects the right answers, and prove the loop's triple. The
file leaves out runs that never finish (the triple is partial correctness) and logs of anything
but `Nat` IDs.
-/
namespace FirstMatch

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

/-! ## The program -/

/-- The memory of the search: the log of request IDs, the ID to find, and an index. -/
structure FindState where
  arr : List Nat
  key : Nat
  i : Nat
  deriving Repr, DecidableEq

/-- Start at the front of the log and step forward while the index is inside the log and the
cell there is not the ID. -/
def findIdx : Cmd FindState :=
  Cmd.seq (Cmd.assign fun s => { s with i := 0 })
    (Cmd.loop (fun s => s.i < s.arr.length ∧ readAt s.arr s.i ≠ s.key)
      (Cmd.assign fun s => { s with i := s.i + 1 }))

/-- A log of four requests; ID 3 appears twice. -/
def requestLog : List Nat := [7, 3, 9, 3]

/-- A log where ID 3 does not appear. -/
def quietLog : List Nat := [7, 9]

/-! ## What "the first match" means -/

-- >>> GAP s1 (gate): i is the first index whose cell is key, or a.length when key is absent.
def IsFirstMatch (a : List Nat) (key i : Nat) : Prop :=
  i ≤ a.length ∧ (i < a.length → readAt a i = key) ∧ ∀ j, j < i → readAt a j ≠ key
-- <<< GAP s1

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
/-- At the exit, the index is the first match. -/
axiom findIdx_exit (s : FindState)
    (hinv : s.i ≤ s.arr.length ∧ ∀ j, j < s.i → readAt s.arr j ≠ s.key)
    (ht : ¬ (s.i < s.arr.length ∧ readAt s.arr s.i ≠ s.key)) :
    IsFirstMatch s.arr s.key s.i
-- <<< GAP helpers

/-! ## Your definition, tested on logs -/

-- >>> GAP g1 (gate): in requestLog, the first 3 is at index 1.
theorem holds_ref : IsFirstMatch requestLog 3 1 := by
  unfold IsFirstMatch
  decide
-- <<< GAP g1

-- >>> GAP g2 (gate): 3 is not in quietLog, so the answer is its length, 2.
theorem holds_absent : IsFirstMatch quietLog 3 2 := by
  unfold IsFirstMatch
  decide
-- <<< GAP g2

-- >>> GAP g3 (gate): for every n, n is found at index 0 of [n].
theorem holds_family : ∀ n, IsFirstMatch [n] n 0 := by
  intro n
  have hlen : [n].length = 1 := rfl
  unfold IsFirstMatch
  refine ⟨?_, ?_, ?_⟩
  · omega
  · intro _
    rfl
  · intro j hj
    omega
-- <<< GAP g3

-- >>> GAP g4 (gate): index 3 of requestLog holds a 3, but it is not the first one.
theorem kills_later : ¬ IsFirstMatch requestLog 3 3 := by
  unfold IsFirstMatch
  decide
-- <<< GAP g4

-- >>> GAP g5 (gate): 3 is in [7, 3], so the answer "absent" (index 2) is wrong.
theorem kills_sound_only : ¬ IsFirstMatch [7, 3] 3 2 := by
  unfold IsFirstMatch
  decide
-- <<< GAP g5

-- >>> GAP g6 (gate): the cell at index 0 of [7, 3] is not 3.
theorem kills_wrong_cell : ¬ IsFirstMatch [7, 3] 3 0 := by
  unfold IsFirstMatch
  decide
-- <<< GAP g6

-- >>> GAP g7 (gate): an index past the end of the log is not an answer.
theorem kills_past_end : ¬ IsFirstMatch [7, 9] 3 5 := by
  unfold IsFirstMatch
  decide
-- <<< GAP g7

-- >>> GAP g8 (gate): for every n, "absent" is wrong for n in [n].
theorem kills_family : ∀ n, ¬ IsFirstMatch [n] n 1 := by
  intro n h
  obtain ⟨_, _, hbefore⟩ := h
  exact hbefore 0 (by omega) rfl
-- <<< GAP g8

-- >>> GAP g10 (gate): for every log, no cell before an index IsFirstMatch accepts holds key.
theorem before_of : ∀ a key i, IsFirstMatch a key i → ∀ j, j < i → readAt a j ≠ key := by
  intro a key i h
  exact h.2.2
-- <<< GAP g10

-- >>> GAP g11 (gate): for every log, the cell at an index IsFirstMatch accepts holds key.
theorem found_of : ∀ a key i, IsFirstMatch a key i → i < a.length → readAt a i = key := by
  intro a key i h
  exact h.2.1
-- <<< GAP g11

-- >>> GAP g12 (gate): for every log, an index IsFirstMatch accepts is at most its length.
theorem bound_of : ∀ a key i, IsFirstMatch a key i → i ≤ a.length := by
  intro a key i h
  exact h.1
-- <<< GAP g12

/-! ## The loop meets its contract -/

-- >>> GAP g9 (gate): from any state, findIdx ends with i at the first match of key.
theorem findIdx_correct :
    Triple (fun _ => True) findIdx (fun s => IsFirstMatch s.arr s.key s.i) := by
  unfold findIdx
  apply seq_rule _ (fun s => s.i ≤ s.arr.length ∧ ∀ j, j < s.i → readAt s.arr j ≠ s.key) _
  · apply triple_of_wp
    intro s _
    simp only [wp]
    refine ⟨?_, ?_⟩
    · omega
    · intro j hj
      omega
  · apply loop_rule
    · intro s h
      exact h
    · intro s hinv ht
      obtain ⟨hle, hbefore⟩ := hinv
      obtain ⟨hlt, hne⟩ := ht
      simp only [wp]
      refine ⟨?_, ?_⟩
      · omega
      · intro j hj
        by_cases hji : j < s.i
        · exact hbefore j hji
        · have hjeq : j = s.i := by omega
          rw [hjeq]
          exact hne
    · intro s hinv ht
      exact findIdx_exit s hinv ht
-- <<< GAP g9

end FirstMatch
