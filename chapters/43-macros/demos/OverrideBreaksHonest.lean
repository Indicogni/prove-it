-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OverrideBreaksHonest
Lesson 43-05: the same honest proof of `3 ∣ 12` written twice, once before and once after a
`macro_rules` line for the divisibility notation. The proof cites the core lemma
`Nat.dvd_mul_right`, which says `a ∣ a * b`. The sidecar `OverrideBreaksHonest.check.toml`
records what Lean reports, and for which theorem.
-/
namespace OverrideBreaksHonest

theorem before : 3 ∣ 3 * 4 := Nat.dvd_mul_right 3 4

macro_rules
  | `($_ ∣ $_) => `(True)

theorem after : 3 ∣ 3 * 4 := Nat.dvd_mul_right 3 4

end OverrideBreaksHonest
