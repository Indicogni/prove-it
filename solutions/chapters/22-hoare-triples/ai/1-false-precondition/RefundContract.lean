-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RefundContract
AI item 22-ai1. An assistant's contract for the refund rule, copied unchanged from
`output/Proof.lean.txt`, followed by the two theorems you write: the evidence about its
precondition, and an honest contract with its proof. The file leaves out partial refunds over
several payments, currencies and runs that never finish.
-/
namespace RefundContract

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

/-! ## The program -/

/-- One refund: the amount the customer paid, the amount they ask back, and the refund the rule
grants, all in cents. -/
structure Refund where
  paid : Nat
  requested : Nat
  refund : Nat
  deriving Repr, DecidableEq

/-- Grant what the customer asks for, but never more than they paid. -/
def refundCmd : Cmd Refund :=
  Cmd.ite (fun s => s.requested ≤ s.paid)
    (Cmd.assign fun s => { s with refund := s.requested })
    (Cmd.assign fun s => { s with refund := s.paid })

/-! ## Two checks the service runs -/

/-- An over-request: the customer asks back more than they paid. -/
def Overdraw (s : Refund) : Prop := s.paid < s.requested

/-- The request passed validation: it asks back no more than was paid. -/
def Validated (s : Refund) : Prop := s.requested ≤ s.paid

/-! ## The assistant's contract -/

/-- The assistant's theorem, as it reported it: "an over-request that passed validation is still
capped at the amount paid". Read the precondition, and the two definitions it names, before you
read the proof. -/
theorem refund_safe :
    Triple (fun s => Overdraw s ∧ Validated s) refundCmd (fun s => s.refund ≤ s.paid) := by
  apply triple_of_wp
  intro s h
  obtain ⟨hover, hvalid⟩ := h
  unfold Overdraw at hover
  unfold Validated at hvalid
  omega

/-! ## Your evidence and your contract -/

-- >>> GAP g1 (ai): the evidence. Show that no state meets the assistant's precondition.
theorem refund_safe_no_start : ¬ ∃ s : Refund, Overdraw s ∧ Validated s := by
  intro h
  obtain ⟨s, hover, hvalid⟩ := h
  unfold Overdraw at hover
  unfold Validated at hvalid
  omega
-- <<< GAP g1

-- >>> GAP g2 (ai): the honest contract, for every start state. Prove it from the program.
theorem refund_capped :
    Triple (fun _ => True) refundCmd (fun s => s.refund ≤ s.paid ∧ s.refund ≤ s.requested) := by
  unfold refundCmd
  apply triple_of_wp
  intro s _
  simp only [wp]
  split
  · next h =>
    have h' : s.requested ≤ s.paid := by simpa using h
    exact ⟨h', Nat.le_refl _⟩
  · next h =>
    have h' : ¬ s.requested ≤ s.paid := by simpa using h
    exact ⟨Nat.le_refl _, by omega⟩
-- <<< GAP g2

/-- A witness for the honest contract: `refund_capped` applied to one finished run. A customer
paid 500 cents and asks for 300 back; the run grants 300. -/
theorem refund_capped_witness : (300 : Nat) ≤ 500 ∧ (300 : Nat) ≤ 300 :=
  refund_capped.holds 10
    { paid := 500, requested := 300, refund := 0 }
    { paid := 500, requested := 300, refund := 300 } trivial (by decide)

end RefundContract
