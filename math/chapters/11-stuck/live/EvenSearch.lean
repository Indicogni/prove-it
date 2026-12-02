-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib

/-!
# EvenSearch
The even product of lesson 11-03, with Mathlib. In core Lean, `exact?` fails on
`2 ∣ n * (n + 1)`: no single library fact has that conclusion, so the proof takes two steps (which
factor is even, then one fact per case). Mathlib states the fact itself, so there the search finds
it in one step. Replace either proof below by `exact?` and read the `Try this` line; on the
course's Mathlib pin it names the lemma each proof uses (`../demos/EvenSearchPin.lean` pins both
messages). Live link from 11-03's `:::from-math` fold; optional and ungraded.
-/
namespace EvenSearch

/-- The product of two consecutive numbers is even, stated with Mathlib's `Even`. -/
theorem even_product (n : ℕ) : Even (n * (n + 1)) := Nat.even_mul_succ_self n

/-- The same fact as divisibility, the form lesson 11-03 searches on. -/
theorem two_dvd_product (n : ℕ) : 2 ∣ n * (n + 1) := Nat.two_dvd_mul_add_one n

end EvenSearch
