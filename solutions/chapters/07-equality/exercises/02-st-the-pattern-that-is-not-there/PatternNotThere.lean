-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PatternNotThere
Read-the-state item 07-02-st. A teammate's proof, `demos/WrongRuleInList.lean`, rewrites with a
list of true equations and stops at one of them. The teammate's first line is copied here; you
write the rewrite list that works.
-/
namespace PatternNotThere

/-- `b` is `1 * a` (`hb`), and `a` is a multiple of `d` (`hk`), so `d` divides `b`. The witness
for the `∃` inside `d ∣ b` is `k`, as in the teammate's proof. -/
theorem dvd_of_one_mul (a b d k : Nat) (hk : a = d * k) (hb : b = 1 * a) : d ∣ b := by
  exists k
  -- >>> GAP g1 (read-state): the teammate's rewrite list, with the rule that failed replaced.
  rw [hb, hk, Nat.one_mul]
  -- <<< GAP g1

/-- Witness: `dvd_of_one_mul` at `a := 6`, `b := 6`, `d := 2`, `k := 3`; one `decide` per
hypothesis, in order. -/
theorem dvd_of_one_mul_witness : 2 ∣ 6 :=
  dvd_of_one_mul 6 6 2 3 (by decide) (by decide)

end PatternNotThere
