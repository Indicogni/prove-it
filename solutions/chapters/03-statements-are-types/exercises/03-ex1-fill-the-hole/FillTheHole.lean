-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FillTheHole
Warm-up for lesson 03-03. One helper has a hole, and a supplied theorem is built on that helper.
Fill the hole, and write a second proof where `_` lets Lean work out a number for you. Parity
only: `IsEven` is the chapter's own statement, not a library one.
-/
namespace FillTheHole

/-- `IsEven n` states that `n` is even: a statement, which may or may not have a proof. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

/-- The theorem the chapter keeps reusing: adding 2 to an even number gives an even number. -/
theorem even_add_two (n : Nat) : IsEven n → IsEven (n + 2) := fun h => h

/-- Worked: `_` stands for the number `n` of `even_add_two`. Lean works it out from the type of
`h` and the goal. -/
theorem even_twelve_from (h : IsEven 10) : IsEven 12 := even_add_two _ h

/-- Supplied: 4 is even. -/
theorem even_four : IsEven 4 := by trivial

-- From here on Lean may not unfold `IsEven`, so only the supplied facts prove it.
attribute [irreducible] IsEven

/-- A helper: 6 is even. Build it from `even_four`, the way the worked proof builds 12 from 10. -/
theorem even_six : IsEven 6 :=
  -- >>> GAP g1 (warm-up): one application of even_add_two, with _ for the number.
  even_add_two _ even_four
  -- <<< GAP g1

/-- Supplied, and built on the helper: 8 is even. Run `./prove axioms` on this file before and
after you fill the helper, and read this theorem's line both times. -/
theorem even_eight : IsEven 8 := even_add_two _ even_six

/-- From a proof that 14 is even, a proof that 16 is even. -/
theorem even_sixteen_from (h : IsEven 14) : IsEven 16 :=
  -- >>> GAP g2 (warm-up): the worked proof's shape, with h.
  even_add_two _ h
  -- <<< GAP g2

/-- Witness: the worked theorem's hypothesis can hold. Three steps of `even_add_two` from
`even_four` prove `IsEven 10`. -/
theorem even_twelve_from_witness : IsEven 12 :=
  even_twelve_from (even_add_two _ (even_add_two _ (even_add_two _ even_four)))

/-- Witness: `even_sixteen_from`'s hypothesis can hold. Five steps from `even_four` prove
`IsEven 14`. -/
theorem even_sixteen_from_witness : IsEven 16 :=
  even_sixteen_from
    (even_add_two _ (even_add_two _ (even_add_two _ (even_add_two _ (even_add_two _ even_four)))))

end FillTheHole
