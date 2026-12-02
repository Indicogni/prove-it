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
  sorry -- GAP
-- <<< GAP s1

-- >>> GAP s2 (gate): the representation invariant, as a check: `true` when every stored price is the real price
def pricesOk (es : List (Nat × Nat)) : Bool :=
  sorry -- GAP
-- <<< GAP s2

/-- The representation invariant of a memo: your check `pricesOk` passes on its pairs. -/
abbrev Memo.Inv (m : Memo) : Prop := pricesOk m.entries = true

-- >>> GAP s3 (gate): what one quote must do, for every memo that satisfies `Memo.Inv` and every weight, as one pair `p : Memo × Nat`
def spec (quote : Memo → Nat → Nat × Memo) : Prop :=
  sorry -- GAP
-- <<< GAP s3

-- >>> GAP helpers (optional): your own definitions and lemmas
-- <<< GAP helpers

/-! ## Locked theorems -/

/-- The empty memo satisfies your invariant. -/
theorem empty_inv : Memo.Inv ⟨[]⟩ := by
  -- >>> GAP g1 (gate): prove that the empty memo satisfies the invariant
  sorry -- GAP
  -- <<< GAP g1

/-- `Memo.quote` meets your statement. -/
theorem spec_ref : spec Memo.quote := by
  -- >>> GAP g2 (gate): prove your statement for `Memo.quote`
  sorry -- GAP
  -- <<< GAP g2

end QuoteCache
