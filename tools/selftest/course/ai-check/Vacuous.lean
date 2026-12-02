-- UNTRUSTED FIXTURE. Canned coding-agent output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Vacuous

/-- The hypotheses `5 ≤ n` and `n ≤ 3` clash, so the bound on `k` is never needed. -/
theorem small (n k : Nat) (hLo : 5 ≤ n) (hHi : n ≤ 3) (hK : k ≤ n) : k ≤ 1 := by
  omega

end Vacuous
