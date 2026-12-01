-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OverloadByType
Lesson 01-06: two opened namespaces both have a `withTax`, but one takes a number and the other a
piece of text. Is `withTax 50` ambiguous? Is `withTax "Dune"`?
-/
namespace OverloadByType

namespace Shop

/-- A price with 20 percent tax added, rounded down. -/
def withTax (price : Nat) : Nat := price + price * 20 / 100

end Shop

namespace Labels

/-- A `withTax` on text: it marks a book title as carrying no tax. -/
def withTax (title : String) : String := title ++ " (no tax)"

end Labels

/-- info: 60 -/
#guard_msgs in
open Shop Labels in
#eval withTax 50

/-- info: "Dune (no tax)" -/
#guard_msgs in
open Shop Labels in
#eval withTax "Dune"

end OverloadByType
