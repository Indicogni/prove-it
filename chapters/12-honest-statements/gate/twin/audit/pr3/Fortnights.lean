-- UNTRUSTED FIXTURE. A teammate's pull request for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Fortnights
A whole number of fortnights is a whole number of weeks.
-/
namespace Fortnights

/-- If 14 divides `n`, then 7 divides `n`. -/
theorem seven_dvd_of_fourteen_dvd (n : Nat) (h : 14 ∣ n) : 7 ∣ n := by
  obtain ⟨k, hk⟩ := h
  exists 2 * k
  omega

end Fortnights
