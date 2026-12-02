-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# QuoteCache
Gate 25. A shipping-rate service prices a parcel by its weight, and a small memo table in front
of it remembers the last few prices it computed. You write the abstraction function (the prices
the memo has on hand), the representation invariant (every stored price is the real price) and
the statement a quote must satisfy, then prove it for `Memo.quote`. The file leaves out time:
real caches expire entries, and this one only evicts the oldest when it is full.
-/
namespace QuoteCache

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

/-! ## Your definitions -/

-- >>> GAP s1 (gate): the abstraction function: for each weight, the price the memo has on hand (the newest pair decides)
def Memo.view (m : Memo) : Nat → Option Nat :=
  lookup m.entries
-- <<< GAP s1

-- >>> GAP s2 (gate): the representation invariant, as a check: `true` when every stored price is the real price
def pricesOk (es : List (Nat × Nat)) : Bool :=
  match es with
  | [] => true
  | (w, p) :: rest => p == shippingCost w && pricesOk rest
-- <<< GAP s2

/-- The representation invariant of a memo: your check `pricesOk` passes on its pairs. -/
abbrev Memo.Inv (m : Memo) : Prop := pricesOk m.entries = true

-- >>> GAP s3 (gate): what one quote must do, for every memo that satisfies `Memo.Inv` and every weight, as one pair `p : Memo × Nat`
def spec (quote : Memo → Nat → Nat × Memo) : Prop :=
  ∀ p : Memo × Nat, p.1.Inv →
    (quote p.1 p.2).1 = shippingCost p.2 ∧
    (quote p.1 p.2).2.Inv ∧
    (quote p.1 p.2).2.view p.2 = some (shippingCost p.2)
-- <<< GAP s3

-- >>> GAP helpers (optional): your own definitions and lemmas
/-- Every stored price came from `shippingCost`. -/
axiom found_is_cost (es : List (Nat × Nat)) (g c : Nat) : lookup es g = some c → c = shippingCost g
-- <<< GAP helpers

/-! ## Locked theorems -/

/-- The empty memo satisfies your invariant. -/
theorem empty_inv : Memo.Inv ⟨[]⟩ := by
  -- >>> GAP g1 (gate): prove that the empty memo satisfies the invariant
  rfl
  -- <<< GAP g1

/-- `Memo.quote` meets your statement. -/
theorem spec_ref : spec Memo.quote := by
  -- >>> GAP g2 (gate): prove your statement for `Memo.quote`
  -- the check passes exactly when every stored price is the real price
  have hok : ∀ es : List (Nat × Nat),
      pricesOk es = true ↔ ∀ e ∈ es, e.2 = shippingCost e.1 := by
    intro es
    induction es with
    | nil => grind [pricesOk]
    | cons e rest ih => grind [pricesOk]
  -- every price `lookup` finds in a valid list is the real price
  have hfound : ∀ (es : List (Nat × Nat)) (g c : Nat),
      pricesOk es = true → lookup es g = some c → c = shippingCost g := by
    intro es g c h hl
    induction es with
    | nil =>
      simp only [lookup] at hl
      grind
    | cons e rest ih =>
      simp only [lookup] at hl
      split at hl <;> grind [pricesOk]
  intro p hv
  unfold Memo.quote
  split
  · next c hl =>
    refine ⟨found_is_cost _ _ _ hl, hv, ?_⟩
    simp only [Memo.view, hl, found_is_cost _ _ _ hl]
  · refine ⟨rfl, ?_, ?_⟩
    · rw [Memo.Inv, hok] at hv ⊢
      grind
    · simp [Memo.view, lookup]
  -- <<< GAP g2

end QuoteCache
