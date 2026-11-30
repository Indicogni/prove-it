-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace SwapGate.Hidden
open SwapGate

-- @lesson 05-03
theorem swap_fst (a b : Nat) : (swapPair (a, b)).1 = b := rfl

-- @lesson 05-03
theorem swap_moves : ∃ p : Nat × Nat, swapPair p ≠ p := ⟨(0, 1), by decide⟩

-- @lesson 05-03
#guard swapPair (1, 2) == (2, 1)

end SwapGate.Hidden
