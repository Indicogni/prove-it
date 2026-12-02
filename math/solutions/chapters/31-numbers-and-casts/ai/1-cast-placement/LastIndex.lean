-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Zify
import Mathlib.Tactic.Qify
import Mathlib.Tactic.Lift
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NthRewrite
/-!
# LastIndex
AI item 31-ai1. The team's contract for `lastIndex n`, the last index of a list of length `n`, as
an integer, followed by an assistant's "simpler, equivalent" restatement and the theorem it
offered as evidence, both copied unchanged from `output/LastIndex.lean.txt`. Below them, the three
theorems you write: where the two definitions agree, where they do not, and what that says about
the claim. The file leaves out lists themselves: only their length `n` appears.
-/
namespace LastIndex

/-- The contract: the last index of a list of length `n`, as an integer. A list of length `n` has
indices `0` to `n - 1`; an empty list has none, and the contract gives it `-1`. -/
def lastIndex (n : ℕ) : ℤ := (n : ℤ) - 1

/-- The assistant's restatement, as delivered: the same index with no integer subtraction. -/
def lastIndexAI (n : ℕ) : ℤ := ((n - 1 : ℕ) : ℤ)

/-- The assistant's theorem, as delivered: the two definitions agree on a list of length `m + 1`.
Read its statement before its proof: which lengths does it cover? -/
theorem lastIndexAI_succ (m : ℕ) : lastIndexAI (m + 1) = lastIndex (m + 1) := by
  unfold lastIndexAI lastIndex
  push_cast
  ring

-- >>> GAP g1 (ai): the two definitions agree on every nonempty list.
theorem ai_agrees_pos (n : ℕ) (h : 0 < n) : lastIndexAI n = lastIndex n := by
  unfold lastIndexAI lastIndex
  have h1 : 1 ≤ n := h
  push_cast [h1]
  rfl
-- <<< GAP g1

-- >>> GAP g2 (ai): the kill. Compare the two definitions on the empty list.
theorem kill_at_zero : lastIndexAI 0 ≠ lastIndex 0 := by
  decide
-- <<< GAP g2

-- >>> GAP g3 (ai): the verdict on "equivalent", as a theorem.
theorem not_equivalent : ¬ ∀ n, lastIndexAI n = lastIndex n := by
  intro h
  exact kill_at_zero (h 0)
-- <<< GAP g3

/-- A witness for `ai_agrees_pos`: a list of length 3, where the hypothesis `0 < 3` holds
(`decide` proves it), so the theorem is not true only because its hypothesis can never be met. -/
theorem ai_agrees_witness : lastIndexAI 3 = lastIndex 3 :=
  ai_agrees_pos 3 (by decide)

end LastIndex
