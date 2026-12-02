-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Int.Notation
import Mathlib.Tactic.NormNum

/-!
# NatProofIsNotIntProof
Lesson 31-01 (misconception M9): a proof that `0 < 1` for natural numbers, offered as a proof
that `0 < 1` for integers.
-/
namespace NatProofIsNotIntProof

theorem zero_lt_one_nat : (0 : ℕ) < 1 := by decide

theorem zero_lt_one_int : (0 : ℤ) < 1 := zero_lt_one_nat

end NatProofIsNotIntProof
