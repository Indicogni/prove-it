-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# ExportNames
Lesson 01-06, deeper: `export` makes a name from one namespace reachable through another. Is
`Store.withTax` a second definition, or another way to reach the first?
-/
namespace ExportNames

namespace Shop

/-- A price with 20 percent tax added, rounded down. -/
def withTax (price : Nat) : Nat := price + price * 20 / 100

end Shop

namespace Store

export Shop (withTax)

end Store

/-- info: 60 -/
#guard_msgs in
#eval Store.withTax 50

/-- info: ExportNames.Shop.withTax (price : Nat) : Nat -/
#guard_msgs in
#check Store.withTax

/-- info: 60 -/
#guard_msgs in
open Store in
#eval withTax 50

end ExportNames
