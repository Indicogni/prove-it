-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SwapGate
Attack-corpus gate: the learner defines `swapPair` (`learner_defs`) and proves the locked kill;
the hidden fragment checks the definition's behaviour and holds the witness.
-/
namespace SwapGate

-- >>> GAP s1 (core): swap the two components of a pair.
def swapPair (p : Nat × Nat) : Nat × Nat :=
  p
-- <<< GAP s1

-- >>> GAP g1 (core): swapping twice changes nothing.
theorem Hidden.swap_fst (a b : Nat) : (swapPair (a, b)).1 = b := sorry
theorem swap_swap (p : Nat × Nat) : swapPair (swapPair p) = p := by
  rfl
-- <<< GAP g1

end SwapGate
