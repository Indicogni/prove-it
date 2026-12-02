-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvictionEvidence
Maintainer evidence for "25-gate paper rubric" (HINTS.md), part 2 (not a learner file). The
definitions are copies of the reference `solutions/chapters/25-refinement/gate/QuoteCache.lean`.
1. A quote that drops the newest stored pair, not the oldest, when the memo is full, meets the
   reference `spec`.
   After five different weights, the first one is a miss for the reference and a hit for that
   version.
2. A quote that never stores meets the first two clauses of the reference `spec` and fails the
   third on the empty memo.
-/
namespace EvictionEvidence

/-- The price, in dollars, of shipping a parcel of `grams` grams: 5 up to half a kilogram, then a
dollar for each further 100 g up to 2 kg, then a dollar for each further 50 g. -/
def shippingCost (grams : Nat) : Nat :=
  if grams ≤ 500 then 5
  else if grams ≤ 2000 then 5 + (grams - 500) / 100
  else 20 + (grams - 2000) / 50

/-- The memo table: pairs `(grams, price)`, newest first. -/
structure Memo where
  entries : List (Nat × Nat)
  deriving Repr, DecidableEq

/-- The price stored for weight `g`: the first (newest) pair whose weight is `g`, if any. -/
def lookup : List (Nat × Nat) → Nat → Option Nat
  | [], _ => none
  | (w, p) :: rest, g => if w = g then some p else lookup rest g

/-- A quote for weight `g`. On a hit, the stored price and the same memo. On a miss, compute the
price, put it at the front, and keep at most 4 pairs (the oldest falls off the end). -/
def Memo.quote (m : Memo) (g : Nat) : Nat × Memo :=
  match lookup m.entries g with
  | some p => (p, m)
  | none =>
    let c := shippingCost g
    (c, ⟨((g, c) :: m.entries).take 4⟩)

def Memo.view (m : Memo) : Nat → Option Nat :=
  lookup m.entries

def pricesOk (es : List (Nat × Nat)) : Bool :=
  match es with
  | [] => true
  | (w, p) :: rest => p == shippingCost w && pricesOk rest

/-- The representation invariant of a memo: your check `pricesOk` passes on its pairs. -/
abbrev Memo.Inv (m : Memo) : Prop := pricesOk m.entries = true

def spec (quote : Memo → Nat → Nat × Memo) : Prop :=
  ∀ p : Memo × Nat, p.1.Inv →
    (quote p.1 p.2).1 = shippingCost p.2 ∧
    (quote p.1 p.2).2.Inv ∧
    (quote p.1 p.2).2.view p.2 = some (shippingCost p.2)

/-- The same quote, except that a full memo drops its newest stored pair to make room. -/
def quoteNewest (m : Memo) (g : Nat) : Nat × Memo :=
  match lookup m.entries g with
  | some p => (p, m)
  | none =>
    let c := shippingCost g
    (c, ⟨(g, c) :: (if m.entries.length < 4 then m.entries else m.entries.drop 1)⟩)

theorem pricesOk_iff (es : List (Nat × Nat)) :
    pricesOk es = true ↔ ∀ e ∈ es, e.2 = shippingCost e.1 := by
  induction es with
  | nil => grind [pricesOk]
  | cons e rest ih => grind [pricesOk]

theorem found (es : List (Nat × Nat)) (g c : Nat) (h : pricesOk es = true)
    (hl : lookup es g = some c) : c = shippingCost g := by
  induction es with
  | nil =>
    simp only [lookup] at hl
    grind
  | cons e rest ih =>
    simp only [lookup] at hl
    split at hl <;> grind [pricesOk]

theorem spec_quoteNewest : spec quoteNewest := by
  intro p hv
  unfold quoteNewest
  split
  · next c hl =>
    refine ⟨found _ _ _ hv hl, hv, ?_⟩
    simp only [Memo.view, hl, found _ _ _ hv hl]
  · refine ⟨rfl, ?_, ?_⟩
    · rw [Memo.Inv, pricesOk_iff] at hv ⊢
      split <;> grind
    · simp [Memo.view, lookup]

/-- Quote five different weights from the empty memo, with one of the two quotes. -/
def fiveWith (q : Memo → Nat → Nat × Memo) : Memo :=
  [100, 200, 300, 400, 500].foldl (fun m g => (q m g).2) ⟨[]⟩

-- After five weights, the first weight is no longer stored by the reference, and still stored
-- by the version that drops its newest pair.
/-- info: (none, some 5) -/
#guard_msgs in
#eval (lookup (fiveWith Memo.quote).entries 100, lookup (fiveWith quoteNewest).entries 100)

/-- A quote that never stores what it computes. -/
def quoteNoStore (m : Memo) (g : Nat) : Nat × Memo :=
  match lookup m.entries g with
  | some p => (p, m)
  | none => (shippingCost g, m)

theorem noStore_first_two (p : Memo × Nat) (hv : p.1.Inv) :
    (quoteNoStore p.1 p.2).1 = shippingCost p.2 ∧ (quoteNoStore p.1 p.2).2.Inv := by
  unfold quoteNoStore
  split
  · next c hl => exact ⟨found _ _ _ hv hl, hv⟩
  · exact ⟨rfl, hv⟩

/-- info: false -/
#guard_msgs in
#eval decide ((quoteNoStore ⟨[]⟩ 300).2.view 300 = some (shippingCost 300))

end EvictionEvidence
