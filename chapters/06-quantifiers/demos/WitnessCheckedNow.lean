-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WitnessCheckedNow
The same wrong number, 2, given together with its proof in one pair. Where does Lean stop this
time?
-/
namespace WitnessCheckedNow

theorem above_three : ∃ n : Nat, 3 < n := ⟨2, by decide⟩

end WitnessCheckedNow
