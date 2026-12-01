-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WriteTheInvariant
Stretch for lesson 11-05. A customer's checking and savings accounts start with a deposit of 100
in checking. Transfers to savings travel in two steps and cost a fee the bank keeps. The claim: the
two accounts never hold more than the deposit. That claim alone does not survive one step; what
invariant does?
-/
namespace WriteTheInvariant

/-- Two accounts of one customer, and the money on its way from checking to savings. -/
structure Wallet where
  checking : Nat
  savings : Nat
  inTransit : Nat

/-- The fee for one transfer. The bank keeps it: it leaves the customer's money for good. -/
def fee : Nat := 1

/-- What can happen: `send k` takes `k` plus the fee out of checking and puts `k` in transit;
`arrive` moves everything in transit into savings. -/
inductive Event where
  | send (k : Nat)
  | arrive

/-- One event. A transfer that checking cannot pay for, fee included, changes nothing. -/
def step (w : Wallet) : Event → Wallet
  | Event.send k =>
    if k + fee ≤ w.checking then
      { w with checking := w.checking - (k + fee), inTransit := w.inTransit + k }
    else w
  | Event.arrive => { w with savings := w.savings + w.inTransit, inTransit := 0 }

/-- The customer opens the accounts with a deposit of 100 in checking. -/
def start : Wallet := { checking := 100, savings := 0, inTransit := 0 }

/-- The claim for one wallet: the two accounts together hold at most the deposit. -/
def Weak (w : Wallet) : Prop := w.checking + w.savings ≤ 100

/-- The wallet after a list of events, newest first. -/
def run : List Event → Wallet
  | [] => start
  | e :: es => step (run es) e

/-- Your invariant: a property of one wallet, written with its three fields, numbers, `+`, `≤`,
`=` and the connectives. It must hold at the start, survive every step, and give the claim. -/
-- >>> GAP s1 (stretch): write the invariant.
def Inv (w : Wallet) : Prop :=
  w.checking + w.savings + w.inTransit ≤ 100
-- <<< GAP s1

/-- The start satisfies your invariant. -/
-- >>> GAP g1 (stretch): open Inv, then compute.
theorem inv_start : Inv start := by
  unfold Inv
  decide
-- <<< GAP g1

/-- Every step from a wallet that satisfies your invariant lands in one that does. -/
-- >>> GAP g2 (stretch): one case per event; a send splits on whether checking can pay.
theorem inv_step (w : Wallet) (e : Event) (h : Inv w) :
    Inv (step w e) := by
  simp only [Inv] at h
  cases e with
  | send k =>
    by_cases hk : k + fee ≤ w.checking
    · simp only [Inv, step, ite_eq_left hk]
      omega
    · simp only [Inv, step, ite_eq_right hk]
      omega
  | arrive =>
    simp only [Inv, step]
    omega
-- <<< GAP g2

/-- Your invariant is strong enough for the claim. -/
-- >>> GAP g3 (stretch): open Inv and Weak, then arithmetic.
theorem inv_weak (w : Wallet) (h : Inv w) : Weak w := by
  simp only [Inv] at h
  simp only [Weak]
  omega
-- <<< GAP g3

/-- The claim for every run. Its proof is supplied: it uses only the three theorems above, so it
works for any `Inv` you write that satisfies them. -/
theorem run_weak (es : List Event) : Weak (run es) := by
  have hInv : Inv (run es) := by
    induction es with
    | nil => exact inv_start
    | cons e es ih => exact inv_step (run es) e ih
  exact inv_weak (run es) hInv

/-- Witness: `inv_step` applied to the start, which satisfies your invariant. -/
theorem inv_step_witness : Inv (step start Event.arrive) :=
  inv_step start Event.arrive inv_start

/-- Witness: `inv_weak` applied to the start. -/
theorem inv_weak_witness : Weak start :=
  inv_weak start inv_start

end WriteTheInvariant
