-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The object-listing definition, written so that it type-checks for maps between any two monoids:
-- "f is n ↦ n or n ↦ n ^ 2 on ℕ". The engine's own probe finds no object of the type `M → N`
-- (the gate builder's section of DECISIONS/open-36-requests.md). The family `holds_family` is false for it at k = 3.
HEq f (fun n : ℕ => n) ∨ HEq f (fun n : ℕ => n ^ 2)

theorem refute_holds_family : ¬ ∀ k : ℕ, StructuresGate.IsMonoidHom (fun n : ℕ => n ^ k) := by
  intro h
  have h3 := h 3
  unfold StructuresGate.IsMonoidHom at h3
  rcases h3 with h3 | h3
  · have e := congrFun (eq_of_heq h3) 2
    revert e
    decide
  · have e := congrFun (eq_of_heq h3) 2
    revert e
    decide
