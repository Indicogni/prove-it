-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotCumulative
Lesson 41-01: `Nat` lives in `Type`, and `Type` lives in `Type 1`. Is `Nat` also a value of type
`Type 1`, one floor further up? In some type theories each floor contains the ones below it.
-/
namespace NotCumulative

def natUpstairs : Type 1 := Nat

end NotCumulative
