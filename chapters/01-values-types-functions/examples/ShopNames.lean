-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShopNames
Lesson 01-06: one small shop file in which every name resolves. Before you put the cursor on an
`#eval` line, say which definition each name finds, and why Lean finds it there.
-/
namespace ShopNames

namespace Shop

/-- The tax rate, in percent. -/
def taxRate : Nat := 20

namespace Cart

/-- The number of items in a cart, kept as a plain count. -/
def size (items : Nat) : Nat := items

end Cart

/-- A price with tax added, rounded down. -/
def withTax (price : Nat) : Nat := price + price * taxRate / 100

-- Inside `namespace Shop`: a short name.
#eval withTax 50 -- @at inside

end Shop

namespace Library

/-- A different `withTax`: books carry no tax. -/
def withTax (price : Nat) : Nat := price

end Library

namespace Wallet

/-- Add an amount to a balance. -/
protected def add (balance amount : Nat) : Nat := balance + amount

end Wallet

-- Outside every namespace but the file's own: full names.
#eval Shop.withTax 50 -- @at full
#eval Shop.Cart.size 3 -- @at nested

-- After `open Shop`, for one command: a partial name.
open Shop in
#eval Cart.size 3

-- A protected name keeps its last namespace part, even after `open Wallet`.
open Wallet in
#eval Wallet.add 10 5

-- An `open` inside a section lasts until the section ends.
section Books

open Library

#eval withTax 50 -- @at library

end Books

section Pricing

variable (rate : Nat)

/-- `price` with `rate` percent added, rounded down. -/
def applyRate (price : Nat) : Nat := price + price * rate / 100

end Pricing

-- After the section: which number is the rate?
#eval applyRate 20 50 -- @at rate

end ShopNames
