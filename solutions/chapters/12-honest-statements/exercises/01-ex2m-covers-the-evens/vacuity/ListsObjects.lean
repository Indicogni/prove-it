-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 12-01-ex2m`): with `CoversEvens` replaced by "f is one of the
-- reference objects", the family `holds_family` is false at c = 0, where `subtractC 0` and
-- `double` differ at 1.

theorem refute_holds_family : ¬ ∀ c : Nat, CoversEvens.CoversEvens (CoversEvens.subtractC c) := by
  intro h
  have h0 := h 0
  unfold CoversEvens.CoversEvens at h0
  have h1 := congrFun h0 1
  unfold CoversEvens.subtractC CoversEvens.double at h1
  omega
