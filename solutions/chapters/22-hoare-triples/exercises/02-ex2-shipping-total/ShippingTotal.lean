-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShippingTotal
Core exercise (code lens) for lesson 22-02: a checkout's promise, and a witness for it.
-/
namespace ShippingTotal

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


/-- A checkout, in cents. -/
structure Checkout where
  subtotal : Nat
  coupon : Nat
  shipping : Nat
  total : Nat
  deriving Repr, DecidableEq

/-- Coupon off; free shipping from 5000 cents, else 499; add it. -/
def checkout : Cmd Checkout :=
  Cmd.seq (Cmd.assign fun s => { s with total := s.subtotal - s.coupon })
    (Cmd.seq
      (Cmd.ite (fun s => s.total ≥ 5000)
        (Cmd.assign fun s => { s with shipping := 0 })
        (Cmd.assign fun s => { s with shipping := 499 }))
      (Cmd.assign fun s => { s with total := s.total + s.shipping }))

/-- The coupon comes off in full; shipping adds at most 499. -/
theorem checkout_bound :
    Triple (fun s => s.coupon ≤ s.subtotal) checkout
      (fun s => s.total + s.coupon ≤ s.subtotal + 499) := by
  -- >>> GAP g1 (core): prove the triple.
  apply triple_of_wp
  intro s h
  simp only [checkout, wp]
  split
  · omega
  · omega
  -- <<< GAP g1

/-- A 2000-cent order with a 500-cent coupon, and what `checkout` leaves. -/
def order : Checkout := { subtotal := 2000, coupon := 500, shipping := 0, total := 0 }

def receipt : Checkout := { subtotal := 2000, coupon := 500, shipping := 499, total := 1999 }

theorem checkout_bound_witness :
    receipt.total + receipt.coupon ≤ receipt.subtotal + 499 := by
  apply checkout_bound.holds 10 order receipt
  · -- precondition
    -- >>> GAP g2 (core): `order` meets the precondition.
    decide
    -- <<< GAP g2
  · -- run
    -- >>> GAP g3 (core): the run ends in `receipt`.
    decide
    -- <<< GAP g3

end ShippingTotal
