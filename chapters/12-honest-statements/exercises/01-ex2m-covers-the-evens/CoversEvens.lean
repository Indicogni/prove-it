-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CoversEvens
Core (math) for lesson 12-01. You write the statement `CoversEvens f`: "`f` reaches every even
number", that is, the image of `f` contains the evens. The locked theorems test it on named
functions: it must hold for `double` and for every `subtractC c`, and fail for `quadruple`,
`shiftDouble`, every `shiftBy c`, every `capAt k` and every `skipAt k`. The statement says nothing
about which odd numbers `f` reaches, so it is weaker than "the image of `f` is exactly the evens".
-/
namespace CoversEvens

/-- `n` doubled. -/
def double (n : Nat) : Nat := 2 * n

/-- `n` times four: reaches 0, 4, 8, … and misses 2. -/
def quadruple (n : Nat) : Nat := 4 * n

/-- `n` doubled, plus 2: reaches 2, 4, 6, … and misses 0. -/
def shiftDouble (n : Nat) : Nat := 2 * n + 2

/-- `n` minus `c`, rounded up to 0 when `c` is larger. -/
def subtractC (c n : Nat) : Nat := n - c

/-- `n` doubled, plus `2 * c + 2`: never 0. -/
def shiftBy (c n : Nat) : Nat := 2 * n + 2 * c + 2

/-- `n` doubled, but never more than `2 * k`: reaches 0, 2, …, `2 * k` and stops there. -/
def capAt (k n : Nat) : Nat := min (2 * n) (2 * k)

/-- `n` doubled up to `k`, then doubled plus 2: reaches 0, 2, …, `2 * k`, skips `2 * k + 2`, and
goes on from `2 * k + 4`. -/
def skipAt (k n : Nat) : Nat := if n ≤ k then 2 * n else 2 * n + 2

-- >>> GAP s1 (core): f reaches every even number.
def CoversEvens (f : Nat → Nat) : Prop :=
  sorry -- GAP
-- <<< GAP s1

-- >>> GAP g1 (core): double reaches every even number.
theorem holds_ref : CoversEvens double := by
  sorry -- GAP
-- <<< GAP g1

-- >>> GAP g2 (core): quadruple misses an even number; name one and refute.
theorem kills_quadruple : ¬ CoversEvens quadruple := by
  sorry -- GAP
-- <<< GAP g2

-- >>> GAP g3 (core): shiftDouble misses an even number.
theorem kills_shifted : ¬ CoversEvens shiftDouble := by
  sorry -- GAP
-- <<< GAP g3

-- >>> GAP g4 (core): for every c, subtractC c reaches every even number.
theorem holds_family (c : Nat) : CoversEvens (subtractC c) := by
  sorry -- GAP
-- <<< GAP g4

-- >>> GAP g5 (core): for every c, shiftBy c misses an even number.
theorem kills_family (c : Nat) : ¬ CoversEvens (shiftBy c) := by
  sorry -- GAP
-- <<< GAP g5

-- >>> GAP g6 (core): for every k, capAt k misses an even number.
theorem kills_cap (k : Nat) : ¬ CoversEvens (capAt k) := by
  sorry -- GAP
-- <<< GAP g6

-- >>> GAP g7 (core): for every k, skipAt k misses an even number.
theorem kills_skip (k : Nat) : ¬ CoversEvens (skipAt k) := by
  sorry -- GAP
-- <<< GAP g7

end CoversEvens
