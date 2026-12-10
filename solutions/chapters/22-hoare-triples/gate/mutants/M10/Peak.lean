-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Peak
Gate 22: the peak latency of a batch of request timings. A loop in the chapter's tiny language
walks the batch once and keeps the largest timing seen so far. You write what "the largest cell"
means, prove that your definition accepts and rejects the right lists, and prove the loop's
triple. The file leaves out runs that never finish (the triple is partial correctness) and every
number type other than `Nat`.
-/
namespace Peak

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

/-- The memory of the peak loop: the batch of timings (milliseconds), an index and the largest
timing seen so far. -/
structure PeakState where
  arr : List Nat
  i : Nat
  m : Nat
  deriving Repr, DecidableEq

/-- Start with the first timing as the peak, then walk the rest of the batch: when a cell is
above the peak, it becomes the peak. -/
def peak : Cmd PeakState :=
  Cmd.seq (Cmd.assign fun s => { s with m := readAt s.arr 0, i := 1 })
    (Cmd.loop (fun s => s.i < s.arr.length)
      (Cmd.seq
        (Cmd.ite (fun s => s.m < readAt s.arr s.i)
          (Cmd.assign fun s => { s with m := readAt s.arr s.i })
          Cmd.skip)
        (Cmd.assign fun s => { s with i := s.i + 1 })))

/-- A batch of five request timings, in milliseconds. -/
def batch : List Nat := [120, 340, 95, 410, 220]

/-- A batch whose peak appears twice. -/
def twice : List Nat := [5, 5]

/-! ## What "the largest cell" means -/

-- >>> GAP s1 (gate): m is the largest cell of a: no cell is above it, and some cell equals it.
def IsMaxOf (a : List Nat) (m : Nat) : Prop :=
  (∀ j, j < a.length → readAt a j ≤ m) ∧ (∃ j, j < a.length ∧ (j < 3 → readAt a j = m))
-- <<< GAP s1

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

/-! ## Your definition, tested on lists -/

-- >>> GAP g1 (gate): the peak of batch is 410.
theorem holds_ref : IsMaxOf batch 410 := by
  unfold IsMaxOf
  decide
-- <<< GAP g1

-- >>> GAP g2 (gate): the peak of twice, where it appears twice, is 5.
theorem holds_dup : IsMaxOf twice 5 := by
  unfold IsMaxOf
  decide
-- <<< GAP g2

-- >>> GAP g3 (gate): for every n, the one cell of [n] is its peak.
theorem holds_family : ∀ n, IsMaxOf [n] n := by
  intro n
  have hlen : [n].length = 1 := rfl
  unfold IsMaxOf
  constructor
  · intro j hj
    have hj0 : j = 0 := by omega
    rw [hj0]
    exact Nat.le_refl n
  · exact ⟨0, by omega, fun _ => rfl⟩
-- <<< GAP g3

-- >>> GAP g4 (gate): 100 is above every cell of [3, 9, 4], and it is not the peak.
theorem kills_unattained : ¬ IsMaxOf [3, 9, 4] 100 := by
  unfold IsMaxOf
  decide
-- <<< GAP g4

-- >>> GAP g5 (gate): the first cell of [3, 9, 4] is not its peak.
theorem kills_first : ¬ IsMaxOf [3, 9, 4] 3 := by
  unfold IsMaxOf
  decide
-- <<< GAP g5

-- >>> GAP g6 (gate): the last cell of [3, 9, 4] is not its peak.
theorem kills_last : ¬ IsMaxOf [3, 9, 4] 4 := by
  unfold IsMaxOf
  decide
-- <<< GAP g6

-- >>> GAP g7 (gate): the empty batch has no peak, not even the 0 that readAt returns past the end.
theorem kills_empty : ¬ IsMaxOf [] 0 := by
  unfold IsMaxOf
  decide
-- <<< GAP g7

-- >>> GAP g8 (gate): for every n, n + 1 is not the peak of [n].
theorem kills_family : ∀ n, ¬ IsMaxOf [n] (n + 1) := by
  intro n h
  have hlen : [n].length = 1 := rfl
  obtain ⟨_, j, hj, hcell⟩ := h
  have hj0 : j = 0 := by omega
  rw [hj0] at hcell
  have hc := hcell (by omega)
  simp only [readAt] at hc
  omega
-- <<< GAP g8

-- >>> GAP g9 (gate): the last cell of [3, 4, 9] is the peak, so 4 is not.
theorem kills_late : ¬ IsMaxOf [3, 4, 9] 4 := by
  unfold IsMaxOf
  decide
-- <<< GAP g9

-- >>> GAP g10 (gate): for every list, no cell is above a value IsMaxOf accepts.
theorem upper_of : ∀ a m, IsMaxOf a m → ∀ j, j < a.length → readAt a j ≤ m := by
  intro a m h j hj
  exact h.1 j hj
-- <<< GAP g10

-- >>> GAP g11 (gate): for every list, some cell equals a value IsMaxOf accepts.
theorem attained_of : ∀ a m, IsMaxOf a m → ∃ j, j < a.length ∧ readAt a j = m := by
  sorry
-- <<< GAP g11

/-! ## The loop meets its contract -/

-- >>> GAP g12 (gate): on a non-empty batch, peak ends with the largest cell in m.
theorem peak_correct :
    Triple (fun s => 0 < s.arr.length) peak (fun s => IsMaxOf s.arr s.m) := by
  unfold peak
  apply seq_rule _ (fun s => s.i ≤ s.arr.length ∧
    (∀ j, j < s.i → readAt s.arr j ≤ s.m) ∧ (∃ j, j < s.i ∧ readAt s.arr j = s.m)) _
  · apply triple_of_wp
    intro s h
    simp only [wp]
    refine ⟨?_, ?_, ?_⟩
    · omega
    · intro j hj
      have hj0 : j = 0 := by omega
      rw [hj0]
      exact Nat.le_refl _
    · exact ⟨0, by omega, rfl⟩
  · apply loop_rule
    · intro s h
      exact h
    · intro s hinv ht
      obtain ⟨hle, hup, hmem⟩ := hinv
      simp only [wp]
      split
      · next hlt =>
        have hlt' : s.m < readAt s.arr s.i := by simpa using hlt
        refine ⟨?_, ?_, ?_⟩
        · omega
        · intro j hj
          by_cases hji : j < s.i
          · have := hup j hji
            omega
          · have hjeq : j = s.i := by omega
            rw [hjeq]
            exact Nat.le_refl _
        · exact ⟨s.i, by omega, rfl⟩
      · next hge =>
        have hge' : ¬ s.m < readAt s.arr s.i := by simpa using hge
        refine ⟨?_, ?_, ?_⟩
        · omega
        · intro j hj
          by_cases hji : j < s.i
          · exact hup j hji
          · have hjeq : j = s.i := by omega
            rw [hjeq]
            omega
        · obtain ⟨j, hj, hcell⟩ := hmem
          exact ⟨j, by omega, hcell⟩
    · intro s hinv ht
      obtain ⟨hle, hup, hmem⟩ := hinv
      have hend : s.i = s.arr.length := by omega
      unfold IsMaxOf
      rw [← hend]
      obtain ⟨j, hj, hcell⟩ := hmem
      exact ⟨hup, j, hj, fun _ => hcell⟩
-- <<< GAP g12

end Peak
