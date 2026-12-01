-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BoundIndex
Divisibility is transitive, and the core library states it with three letters `a`, `b`, `c`.
Are those letters names you must match when you use the lemma, or placeholders? Compare what
`#check` prints with and without `@`, then compare two spellings of the statement with `rfl`. Last,
use the lemma where your own letters are swapped: which of your terms fills each of its letters?
-/
namespace BoundIndex

/-- info: Nat.dvd_trans {a b c : Nat} (h₁ : a ∣ b) (h₂ : b ∣ c) : a ∣ c -/
#guard_msgs in
#check Nat.dvd_trans

/-- info: @Nat.dvd_trans : ∀ {a b c : Nat}, a ∣ b → b ∣ c → a ∣ c -/
#guard_msgs in
#check @Nat.dvd_trans

/-- The same law with other letters, compared by `rfl`. -/
theorem dvd_trans_renamed :
    (∀ a b c : Nat, a ∣ b → b ∣ c → a ∣ c) = (∀ x y z : Nat, x ∣ y → y ∣ z → x ∣ z) := rfl

/-- Your `b` divides your `a`, and your `a` divides 12. The lemma's letters are not yours. -/
theorem swapped_letters (a b : Nat) (h1 : b ∣ a) (h2 : a ∣ 12) : b ∣ 12 := by
  show b ∣ 12 -- @at s1 -- @safe
  exact Nat.dvd_trans h1 h2 -- @at s2 -- @safe

end BoundIndex
