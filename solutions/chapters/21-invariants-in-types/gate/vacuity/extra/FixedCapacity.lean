-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 21-gate`), extra variant: `Full` fixes the size of the
-- reference object of `holds_ref` instead of comparing with the capacity.
q.items.length = 2

theorem refute_full_of_length :
    ¬ ∀ {cap : Nat} (q : JobQueue.BoundedQueue cap), q.items.length = cap → JobQueue.Full q := by
  intro h
  have h3 := h (⟨[7, 8, 9], by decide⟩ : JobQueue.BoundedQueue 3) rfl
  unfold JobQueue.Full at h3
  simp at h3
