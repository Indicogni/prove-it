-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PairHolds
Read-the-state item 40-00-st. The residue map once more. A teammate started a proof that a
residue plus one never passes the divisor, took the divisor apart with `obtain` (anchor `o1`) and
stopped. Read the state after that line, answer the questions in `ANSWERS.toml`, then finish the
proof.
-/
namespace PairHolds

/-- The residue of `n` modulo a positive divisor `d`: the remainder, packed with its bound. -/
def residue (d : {d : Nat // 0 < d}) (n : Nat) : Fin d.1 :=
  ⟨n % d.1, Nat.mod_lt n d.2⟩

/-- A residue plus one is at most the divisor. After `obtain`, what is the divisor called in the
goal, and which hypothesis holds the fact that it is positive? -/
theorem residue_succ_le (d : {d : Nat // 0 < d}) (n : Nat) : (residue d n).val + 1 ≤ d.1 := by
  obtain ⟨k, hk⟩ := d -- @at o1
  -- >>> GAP g1 (read-state): close the goal the teammate left.
  show n % k + 1 ≤ k
  exact Nat.mod_lt n hk
  -- <<< GAP g1

end PairHolds
