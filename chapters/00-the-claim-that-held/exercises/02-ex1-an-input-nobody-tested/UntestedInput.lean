-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# UntestedInput
Warm-up for lesson 00-02: a proof that `clamp lo hi x` is never above `hi` failed, and Lean's
message listed conditions on the inputs. Turn those conditions into three numbers. You write
values only; there is no proof to write here.
-/
namespace UntestedInput

/-- Force `x` into the range from `lo` to `hi`: below `lo` gives `lo`, above `hi` gives `hi`,
anything else is returned unchanged. Nothing stops a caller from passing `lo` greater than `hi`. -/
def clamp (lo hi x : Int) : Int :=
  if x < lo then lo else if hi < x then hi else x

-- To try numbers before you fill the GAPs, add a line such as `#eval clamp 1 2 3` (with your
-- numbers) in the browser version of this file, and read the result.

/-- The lower bound of your input. -/
def lo : Int :=
  -- >>> GAP g1 (warm-up): an integer from 0 up that fits Lean's message
  sorry -- GAP
  -- <<< GAP g1

/-- The upper bound of your input. -/
def hi : Int :=
  -- >>> GAP g2 (warm-up): an integer from 0 up that fits Lean's message
  sorry -- GAP
  -- <<< GAP g2

/-- The value to clamp. -/
def x : Int :=
  -- >>> GAP g3 (warm-up): an integer from 0 up that fits Lean's message
  sorry -- GAP
  -- <<< GAP g3

end UntestedInput
