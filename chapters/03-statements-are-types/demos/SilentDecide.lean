-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SilentDecide
Lesson 03-01, for programmers. An ordinary-looking function that compares numbers. A comparison
such as `code < 300` is a statement, and `&&` needs two `Bool`s. `#print` shows the definition as
Lean stored it: look for what Lean added.
-/
namespace SilentDecide

/-- `true` for the HTTP success codes, 200 to 299. -/
def isSuccessRange (code : Nat) : Bool := 200 ≤ code && code < 300

/--
info: def SilentDecide.isSuccessRange : Nat → Bool :=
fun code => decide (200 ≤ code) && decide (code < 300)
-/
#guard_msgs in
#print isSuccessRange

end SilentDecide
