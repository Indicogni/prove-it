-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DividesPatterns
Core (math) for lesson 44-05: divisibility defined from scratch, two proved lemmas about it, and
`grind`, which uses neither on its own. Which terms should make `grind` use each lemma, and why
does one lemma need two terms at once? The course's hidden checks call `grind` on divisibility
facts this file does not state.
-/
namespace DividesPatterns

/-- `Divides a b`: `b` is `a` times some natural number (the course's own `a ∣ b`). -/
def Divides (a b : Nat) : Prop := ∃ k, b = a * k

/-- A number divides each of its multiples. -/
theorem divides_mul (a k : Nat) : Divides a (a * k) := ⟨k, rfl⟩

/-- Divisibility is transitive. -/
theorem divides_trans {a b c : Nat} (h1 : Divides a b) (h2 : Divides b c) : Divides a c := by
  rcases h1 with ⟨k, hk⟩
  rcases h2 with ⟨m, hm⟩
  exact ⟨k * m, by rw [hm, hk, Nat.mul_assoc]⟩

-- >>> GAP helpers (core): `grind_pattern` lines that tell `grind` when to use `divides_mul` and `divides_trans`.
grind_pattern divides_mul => a * k
grind_pattern divides_trans => Divides a b, Divides b c
-- <<< GAP helpers

/-- A chain of three divisibilities. -/
theorem divides_chain (a b c d : Nat) (h1 : Divides a b) (h2 : Divides b c) (h3 : Divides c d) :
    Divides a d := by
  -- >>> GAP g1 (core): one step: `grind`.
  grind
  -- <<< GAP g1

/-- A number divides a multiple of a multiple of it. -/
theorem divides_mul_mul (a k m : Nat) : Divides a (a * k * m) := by
  -- >>> GAP g2 (core): one step: `grind`.
  grind
  -- <<< GAP g2

/-- What a multiple of `a` divides, `a` divides. -/
theorem divides_of_mul_divides (a k b : Nat) (h : Divides (a * k) b) : Divides a b := by
  -- >>> GAP g3 (core): one step: `grind`.
  grind
  -- <<< GAP g3

/-- `divides_chain` applies: its hypotheses can be met. -/
theorem divides_chain_witness : Divides 2 24 :=
  divides_chain 2 4 8 24 ⟨2, rfl⟩ ⟨2, rfl⟩ ⟨3, rfl⟩

/-- `divides_of_mul_divides` applies: its hypothesis can be met. -/
theorem divides_of_mul_divides_witness : Divides 3 18 :=
  divides_of_mul_divides 3 2 18 ⟨3, rfl⟩

end DividesPatterns
