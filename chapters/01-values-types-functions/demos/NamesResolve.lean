-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NamesResolve
Lesson 01-06: a small shop with names inside namespaces. For each `#eval` below, predict whether
Lean finds the name, and which definition it finds.
-/
namespace NamesResolve

namespace Shop

/-- The tax rate, in percent. -/
def taxRate : Nat := 20

namespace Cart

/-- The number of items in a cart, kept as a plain count. -/
def size (items : Nat) : Nat := items

end Cart

/-- A price with tax added, rounded down. -/
def withTax (price : Nat) : Nat := price + price * taxRate / 100

end Shop

namespace Library

/-- A different `withTax`: books carry no tax. -/
def withTax (price : Nat) : Nat := price

end Library

/-- info: 60 -/
#guard_msgs in
#eval Shop.withTax 50

/-- error: Unknown identifier `withTax` -/
#guard_msgs in
#eval withTax 50

/-- info: 60 -/
#guard_msgs in
open Shop in
#eval withTax 50

/-- info: 3 -/
#guard_msgs in
open Shop in
#eval Cart.size 3

/--
error: Ambiguous term
  withTax
Possible interpretations:
  Library.withTax 50 : Nat
  
  Shop.withTax 50 : Nat
-/
#guard_msgs in
open Shop Library in
#eval withTax 50

/-- info: 50 -/
#guard_msgs in
open Shop Library in
#eval Library.withTax 50

end NamesResolve
