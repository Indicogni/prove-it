-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AxiomLines
Read-the-state item 44-05-st. The questions in `ANSWERS.toml` are about lines Lean printed for
this chapter's demos: axiom lists and one kernel error. Answer them, then prove the claim that
`reduceDouble` makes for `double 21`, with no lemma and no simproc: ask the kernel to compute.
-/
namespace AxiomLines

/-- Twice a number. -/
def double (n : Nat) : Nat := n + n

/-- `reduceDouble`'s claim about `double 21`, checked by computation alone. -/
theorem double_21 : double 21 = 42 :=
  -- >>> GAP g1 (read-state): a term, no `by`: the proof that both sides compute to the same numeral.
  sorry -- GAP
  -- <<< GAP g1

end AxiomLines
