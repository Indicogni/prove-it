-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvenPairs
Core 03-02-ex2m (math variant). Parity, with `IsEven` defined by recursion as in the lesson. Lean
computes `IsEven (n + 2)` to `IsEven n`, so a proof of `IsEven n` is also a proof of
`IsEven (n + 2)`. Both theorems build pairs of such proofs.
-/
namespace EvenPairs

/-- `IsEven n` states that `n` is even: a statement, which may or may not have a proof. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

/-- If `n` is even, then `n + 2` is even and `n` is even. -/
theorem step_pair (n : Nat) : IsEven n → IsEven (n + 2) ∧ IsEven n :=
  -- >>> GAP g1 (core): a function that takes a proof h of IsEven n and returns a pair.
  sorry -- GAP
  -- <<< GAP g1

/-- If `n` and `m` are even, then `m + 2` and `n + 2` are even, in that order. -/
theorem swap_steps (n m : Nat) (hn : IsEven n) (hm : IsEven m) :
    IsEven (m + 2) ∧ IsEven (n + 2) :=
  -- >>> GAP g2 (core): build the pair; check which hypothesis each half needs.
  sorry -- GAP
  -- <<< GAP g2

/-- Witness for `step_pair`: the theorem itself at `n := 0`, given `trivial`, a proof of
`IsEven 0`. -/
theorem step_pair_witness : IsEven 2 ∧ IsEven 0 :=
  step_pair 0 trivial

/-- Witness for `swap_steps`: the theorem at `n := 2` and `m := 4`. Each hypothesis is proved by
`trivial`, because Lean computes `IsEven 2` and `IsEven 4` to `True`. -/
theorem swap_steps_witness : IsEven 6 ∧ IsEven 4 :=
  swap_steps 2 4 (by trivial) (by trivial)

end EvenPairs
