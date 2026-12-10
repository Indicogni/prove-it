-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TripleTable
Read-the-state item 41-04-st. One definition, `n + n + n`, written at three transparency levels:
ordinary, `@[reducible]` and `@[irreducible]`. `ANSWERS.toml` asks which tactic closes which goal.
Then a teammate's proof about the sealed version opens it by name and stops; you finish it.
-/
namespace TripleTable

/-- Three copies of `n`, added: an ordinary definition. -/
def triple (n : Nat) : Nat := n + n + n

/-- The same sum, marked `@[reducible]`. -/
@[reducible] def tripleR (n : Nat) : Nat := n + n + n

/-- The same sum, sealed with `@[irreducible]`. -/
@[irreducible] def tripleI (n : Nat) : Nat := n + n + n

/-- If three copies of `n` make 6, the sealed `tripleI n` is 6. The teammate's first line opens
the seal by name. What does the goal say after it? -/
theorem tripleI_six (n : Nat) (h : n + n + n = 6) : tripleI n = 6 := by
  unfold tripleI -- @at u1
  -- >>> GAP g1 (read-state): close the goal that `unfold` left.
  sorry -- GAP
  -- <<< GAP g1

/-- Witness: `tripleI_six` at `n := 2`. -/
theorem tripleI_six_witness : tripleI 2 = 6 :=
  tripleI_six 2 (by decide)

end TripleTable
