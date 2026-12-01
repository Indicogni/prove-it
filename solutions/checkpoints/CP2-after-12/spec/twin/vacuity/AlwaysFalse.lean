-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (AUTHORING §7.10): with `spec` replaced by `False`, the locked `spec_ref` is
-- false whatever the definition it is about. Stated for every function, because the guard replaces
-- the other regions (the learner's definition among them) by `sorry`.
theorem Multiples.refute_spec_ref : ∀ g : List Nat → List Nat, ¬ Multiples.spec g := by
  intro g h
  exact h
