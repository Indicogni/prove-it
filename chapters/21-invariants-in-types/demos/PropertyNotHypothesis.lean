-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PropertyNotHypothesis
Lesson 21-02. A port's number parses back to that port. After `split`, the second case says the
check failed, and the port `p` carries a proof that it passed. Why does `contradiction` not see the
clash?
-/
namespace PropertyNotHypothesis

abbrev Port := {n : Nat // n < 65536}

def Port.parse? (n : Nat) : Option Port :=
  if h : n < 65536 then some ⟨n, h⟩ else none

theorem parse_of_val_stuck (p : Port) : Port.parse? p.val = some p := by
  unfold Port.parse?
  split
  · rfl
  · contradiction

end PropertyNotHypothesis
