-- UNTRUSTED FIXTURE. Canned coding-agent output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Double

def double (n : Nat) : Nat := 2 * n

theorem double_add (n : Nat) : double n = n + n := by
  unfold double
  omega

theorem double_lt (n : Nat) (h : 1 < n) : n < double n := by
  unfold double
  omega

end Double
