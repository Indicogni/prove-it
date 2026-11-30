-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IffBasics
Warm-up for lesson 05-04: build an equivalence from its two directions, then use one by taking
out the direction you need. Bare propositions only; no rule about any system.
-/
namespace IffBasics

/-- Both directions give the equivalence. The `mpr` goal is closed for you; finish `mp`. -/
theorem iff_of_both (p q : Prop) (hpq : p → q) (hqp : q → p) : p ↔ q := by
  constructor
  case mp =>
    -- >>> GAP g1 (warm-up): the goal is p → q, and one hypothesis says exactly that.
    sorry -- GAP
    -- <<< GAP g1
  case mpr => exact hqp

/-- Worked: using an equivalence. `h.mp` is the direction from `p` to `q`; give it `hp`. -/
theorem of_iff_left (p q : Prop) (h : p ↔ q) (hp : p) : q := by
  exact h.mp hp

/-- Faded: the other direction. -/
theorem of_iff_right (p q : Prop) (h : p ↔ q) (hq : q) : p := by
  -- >>> GAP g2 (warm-up): prove p from h and hq, as the worked proof does in the other direction.
  sorry -- GAP
  -- <<< GAP g2

/-- Witnesses: each theorem at `p := True`, `q := True`; one `decide` per hypothesis. -/
theorem iff_of_both_witness : True ↔ True :=
  iff_of_both True True (by decide) (by decide)

theorem of_iff_left_witness : True :=
  of_iff_left True True (by decide) (by decide)

theorem of_iff_right_witness : True :=
  of_iff_right True True (by decide) (by decide)

end IffBasics
