-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# PigeonholeLemmas
The `#check` cards of lesson 34-03: an injective map from `s` into `t` bounds the size of `s`, and
three facts about membership that the pigeonhole lemma's side goals need. Which of them talk about
a `Finset`, and which about a `Set`? Then the size of an interval of natural numbers, and a guess
at its name that Lean does not know. Then, for pigeons that are integers, four facts about
remainders and one about membership in an image, and two evaluations: what is the remainder of -3
mod 4, and what does `toNat` make of -3?
-/
namespace PigeonholeLemmas

/--
info: @Finset.card_le_card_of_injOn : ∀ {α : Type u_1} {β : Type u_2} {s : Finset α} {t : Finset β} (f : α → β),
  Set.MapsTo f ↑s ↑t → Set.InjOn f ↑s → s.card ≤ t.card
-/
#guard_msgs (whitespace := lax) in
#check @Finset.card_le_card_of_injOn

/-- info: @Finset.mem_coe : ∀ {α : Type u_1} {a : α} {s : Finset α}, a ∈ ↑s ↔ a ∈ s -/
#guard_msgs in
#check @Finset.mem_coe

/-- info: Finset.coe_range (n : ℕ) : ↑(Finset.range n) = Set.Iio n -/
#guard_msgs in
#check Finset.coe_range

/-- info: Int.emod_nonneg (a : ℤ) {b : ℤ} : b ≠ 0 → 0 ≤ a % b -/
#guard_msgs in
#check Int.emod_nonneg

/-- info: Int.emod_lt_of_pos (a : ℤ) {b : ℤ} (H : 0 < b) : a % b < b -/
#guard_msgs in
#check Int.emod_lt_of_pos

/-- info: Int.emod_eq_of_lt {a b : ℤ} (H1 : 0 ≤ a) (H2 : a < b) : a % b = a -/
#guard_msgs in
#check Int.emod_eq_of_lt

/--
info: @Finset.mem_image : ∀ {α : Type u_1} {β : Type u_2} [inst : DecidableEq β] {f : α → β} {s : Finset α} {b : β},
  b ∈ Finset.image f s ↔ ∃ a ∈ s, f a = b
-/
#guard_msgs (whitespace := lax) in
#check @Finset.mem_image

/-- info: Nat.card_Icc (a b : ℕ) : (Finset.Icc a b).card = b + 1 - a -/
#guard_msgs in
#check Nat.card_Icc

/-- error: Unknown constant `Finset.card_Icc` -/
#guard_msgs in
#check Finset.card_Icc

/-- info: @Int.toNat_of_nonneg : ∀ {a : ℤ}, 0 ≤ a → ↑a.toNat = a -/
#guard_msgs in
#check @Int.toNat_of_nonneg

/-- info: 1 -/
#guard_msgs in
#eval (-3 : ℤ) % 4

/-- info: 0 -/
#guard_msgs in
#eval (-3 : ℤ).toNat

-- The same evaluations once more, with anchors, for the lesson.
#eval (-3 : ℤ) % 4 -- @at negMod
#eval (-3 : ℤ).toNat -- @at negToNat

end PigeonholeLemmas
