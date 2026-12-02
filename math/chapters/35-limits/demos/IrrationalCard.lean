-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.NumberTheory.Real.Irrational
/-!
# IrrationalCard
The `#check` card for the irrationality of `√2`, which chapter 35 takes on trust: lessons 35-00
and 35-05 say that no rational number has square 2, and Mathlib proves it. The card is pinned with
`#guard_msgs`; the chapter does not prove the fact itself.
-/
namespace IrrationalCard

/-- info: irrational_sqrt_two : Irrational √2 -/
#guard_msgs in
#check irrational_sqrt_two

end IrrationalCard
