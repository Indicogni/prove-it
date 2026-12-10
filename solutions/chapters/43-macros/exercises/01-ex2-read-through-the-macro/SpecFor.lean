-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SpecFor
Core (code lens) for lesson 43-01. A one-line macro, `spec_for`, that writes "for every `x` from
`lo` to `hi`" the way a test plan might, and two theorems about chapter 00's clamp stated with
it. The macro is supplied: you read it, you do not change it. The file says nothing about inputs
outside the range.
-/
namespace SpecFor

/-- The clamp of chapter 00: below `lo` gives `lo`, above `hi` gives `hi`, otherwise `x`. -/
def clamp (lo hi x : Int) : Int :=
  if x < lo then lo else if hi < x then hi else x

/-- `spec_for x in [lo, hi], p` says that `p` holds for every `x` from `lo` to `hi`, both ends
included. What does Lean read in its place? -/
macro "spec_for " x:ident " in " "[" lo:term ", " hi:term "]" ", " p:term : term =>
  `(∀ $x:ident, $lo ≤ $x → $x ≤ $hi → $p)

/-- Inside the range, the clamp changes nothing. -/
theorem clamp_inside (lo hi : Int) : spec_for x in [lo, hi], clamp lo hi x = x := by
  -- >>> GAP g1 (core): introduce what the macro's expansion asks for, each by name, then finish.
  intro x h1 h2
  unfold clamp
  grind
  -- <<< GAP g1

/-- Seven is inside the range from 0 to 10, so the clamp leaves it alone. -/
theorem clamp_seven : clamp 0 10 7 = 7 := by
  -- >>> GAP g2 (core): use `clamp_inside`, with its arguments in the order of its expansion.
  exact clamp_inside 0 10 7 (by decide) (by decide)
  -- <<< GAP g2

end SpecFor
