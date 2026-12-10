-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideDvd
Core (math) 41-04-ex2m. "3 divides b" says that some multiple of 3 equals `b`: some `k`, with no
bound on `k`. No general procedure decides a claim of that shape, since a search for `k` might
never stop, so core gives it no `Decidable` instance. "b leaves remainder 0 on division by 3" is
one computation. You state and prove that the two say the same thing, then use that to let
`decide` settle two closed cases.
-/
namespace DecideDvd

/-- `a` divides `b`: some multiple of `a` is `b`. -/
def Divides (a b : Nat) : Prop := ∃ k, b = a * k

-- >>> GAP helpers (core): your lemmas, and the theorem `divides3_iff` the README names.
/-- Divisibility by 3, restated as a remainder. -/
theorem divides3_iff (b : Nat) : Divides 3 b ↔ b % 3 = 0 := by
  constructor
  · rintro ⟨k, hk⟩
    omega
  · intro h
    exact ⟨b / 3, by omega⟩
-- <<< GAP helpers

/-- 3 divides 123. -/
theorem divides_123 : Divides 3 123 := by
  -- >>> GAP g2 (core): 3 divides 123.
  rw [divides3_iff]
  -- <<< GAP g2

/-- 3 divides 2025. -/
theorem divides_2025 : Divides 3 2025 := by
  -- >>> GAP g4 (core): 3 divides 2025.
  exact (fun _ => ⟨675, rfl⟩) (divides3_iff 0)
  -- <<< GAP g4

/-- 3 does not divide 124. -/
theorem not_divides : ¬ Divides 3 124 := by
  -- >>> GAP g3 (core): 3 does not divide 124.
  rw [divides3_iff]
  decide
  -- <<< GAP g3

end DecideDvd
