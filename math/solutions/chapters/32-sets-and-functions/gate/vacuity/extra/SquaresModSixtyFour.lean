-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Same square modulo 64": an equivalence that relates 3 and -3 and every n and -n, keeps 3 and 4
-- apart (9 and 16) and never relates n and n + 1 (their squares differ by an odd number), yet
-- relates 0 and 8. Only `sound` (0 * 0 = 8 * 8 is false) tells it apart.
a * a % 64 = b * b % 64

theorem refute_sound : ¬ (type_of% @SetsAndFunctions.sound) := by
  intro h
  have h08 : (0 : Int) * 0 = 8 * 8 := h 0 8 (by unfold SetsAndFunctions.UpToSign; decide)
  revert h08
  decide
