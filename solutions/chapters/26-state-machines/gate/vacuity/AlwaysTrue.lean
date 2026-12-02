-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 26-gate`): with `Inv` replaced by `True`, `inv_agreement` is
-- false: the state where one replica committed and one aborted satisfies `True` and disagrees.

theorem refute_inv_agreement :
    ¬ ∀ s : ConfigCommit.Txn, ConfigCommit.Inv s → ConfigCommit.Agreement s := by
  intro h
  exact h { working := 0, prepared := 0, committed := 1, aborted := 1,
            decision := ConfigCommit.Decision.commit }
    (by unfold ConfigCommit.Inv; trivial) ⟨by decide, by decide⟩
