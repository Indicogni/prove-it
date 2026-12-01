-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CallSites
A shop, a library and a wallet, each with its own namespace, and a pricing section with a
`variable`. Below them, one line opens all three namespaces. A teammate wrote four definitions
under that line, each meant to be one of those functions, and none of them compiled. Each doc
comment says which function is meant and what the teammate wrote. Write the function by a name
(and, for `withDiscount`, its first argument) that Lean accepts.
-/
namespace CallSites

namespace Shop

/-- The shop's tax rate, in percent. -/
def taxRate : Nat := 20

/-- A price with the shop's tax added, rounded down. -/
def withTax (price : Nat) : Nat := price + price * taxRate / 100

end Shop

namespace Library

/-- The library's `withTax`: books carry no tax, but the library adds a fixed handling charge
of 2. -/
def withTax (price : Nat) : Nat := price + 2

end Library

namespace Wallet

/-- Add an amount to a balance. -/
protected def add (balance amount : Nat) : Nat := balance + amount

end Wallet

section Pricing

variable (rate : Nat)

/-- `price` with a discount of `rate` percent taken off (the discount is rounded down). -/
def withDiscount (price : Nat) : Nat := price - price * rate / 100

end Pricing

open Shop Library Wallet

/-- The library's price rule: no tax, a handling charge of 2. The teammate wrote `withTax`. -/
def bookPrice : Nat → Nat :=
  -- >>> GAP g1 (core): the library's withTax
  Library.withTax
  -- <<< GAP g1

/-- The shop's price rule, which adds the shop's tax. The teammate wrote `withTax`. -/
def shopPrice : Nat → Nat :=
  -- >>> GAP g2 (core): the shop's withTax
  Shop.withTax
  -- <<< GAP g2

/-- The wallet's `add`: a balance, then an amount. The teammate wrote `add`. -/
def walletAdd : Nat → Nat → Nat :=
  -- >>> GAP g3 (core): the wallet's add
  Wallet.add
  -- <<< GAP g3

/-- A sale price: 10 percent off, by `withDiscount`. The teammate wrote `withDiscount`. -/
def salePrice : Nat → Nat :=
  -- >>> GAP g4 (core): withDiscount with a rate of 10 percent, still waiting for the price
  withDiscount 10
  -- <<< GAP g4

end CallSites
