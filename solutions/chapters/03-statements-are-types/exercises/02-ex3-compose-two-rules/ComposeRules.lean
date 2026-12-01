-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ComposeRules
Stretch 03-02-ex3. Proofs of arrows are functions, so they compose like functions: the output of
one becomes the input of the next. `chain` and `fan_out` work for any statements `p`, `q`, `r`;
`even_ladder` climbs the parity steps of `IsEven`.
-/
namespace ComposeRules

/-- `IsEven n` states that `n` is even: a statement, which may or may not have a proof. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

/-- The theorem the chapter keeps reusing. -/
theorem even_add_two (n : Nat) : IsEven n → IsEven (n + 2) := fun h => h

/-- A rule from `p` to `q` and a rule from `q` to `r` make a rule from `p` to `r`. -/
theorem chain (p q r : Prop) (f : p → q) (g : q → r) : p → r :=
  -- >>> GAP g1 (stretch): a function from proofs of p to proofs of r, through q.
  fun hp => g (f hp)
  -- <<< GAP g1

/-- Two rules out of the same `p` make one rule from `p` to the pair. -/
theorem fan_out (p q r : Prop) (f : p → q) (g : p → r) : p → q ∧ r :=
  -- >>> GAP g2 (stretch): take a proof of p and build the pair from both rules.
  fun hp => ⟨f hp, g hp⟩
  -- <<< GAP g2

/-- If `n` is even, then so are `n + 2`, `n + 4` and `n + 8`. The `∧` groups to the right:
`a ∧ b ∧ c` is `a ∧ (b ∧ c)`. -/
theorem even_ladder (n : Nat) :
    IsEven n → IsEven (n + 2) ∧ IsEven (n + 4) ∧ IsEven (n + 8) :=
  -- >>> GAP g3 (stretch): a function that returns three proofs, nested as the ∧ groups.
  fun h => ⟨h, h, h⟩
  -- <<< GAP g3

/-- Witness for `chain`: two steps of `even_add_two` joined into one rule from `IsEven 0` to
`IsEven 4`. -/
theorem chain_witness : IsEven 0 → IsEven 4 :=
  chain (IsEven 0) (IsEven 2) (IsEven 4) (even_add_two 0) (even_add_two 2)

/-- Witness for `fan_out`: one step of `even_add_two` on each side of the pair. -/
theorem fan_out_witness : IsEven 2 → IsEven 4 ∧ IsEven 4 :=
  fan_out (IsEven 2) (IsEven 4) (IsEven 4) (even_add_two 2) (even_add_two 2)

/-- Witness for `even_ladder`: the theorem at `n := 0`, given `trivial`, a proof of `IsEven 0`. -/
theorem even_ladder_witness : IsEven 2 ∧ IsEven 4 ∧ IsEven 8 :=
  even_ladder 0 trivial

end ComposeRules
