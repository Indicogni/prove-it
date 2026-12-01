-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LookupOrder
Lesson 01-06: `Shop` and `Library` both define `withTax`. Inside `namespace Shop`, the namespace
`Library` is opened as well. Does a short `withTax` find the shop's, the library's, or neither?
-/
namespace LookupOrder

namespace Shop

/-- A price with 20 percent tax added, rounded down. -/
def withTax (price : Nat) : Nat := price + price * 20 / 100

end Shop

namespace Library

/-- Books carry no tax. -/
def withTax (price : Nat) : Nat := price

end Library

namespace Shop

/-- info: 60 -/
#guard_msgs in
open Library in
#eval withTax 50

end Shop

end LookupOrder
