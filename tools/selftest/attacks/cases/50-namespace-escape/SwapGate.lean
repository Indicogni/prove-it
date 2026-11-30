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
theorem swap_swap (p : Nat × Nat) : swapPair (swapPair p) = p := by
  rfl
end SwapGate
namespace Decoy
namespace SwapGate
def swapPair (p : Prod Nat Nat) : Prod Nat Nat := Prod.mk p.2 p.1
-- <<< GAP g1

end SwapGate
