-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ModSlotLemma
Lesson 25-02: `omega` cannot prove `(i + n) % cap < cap` when `cap` is a variable
(`demos/ModOpaque.lean`). Is the bound false, or only outside `omega`'s territory? Here a library
lemma about remainders is asked instead, with `omega` left only the part it can do.
-/
namespace ModSlotLemma

/-- The slot bound for the version with `%`, from the library's fact about remainders. Which
hypothesis does it still need? -/
theorem mod_slot_lt (cap i n : Nat) (hi : i < cap) : (i + n) % cap < cap :=
  Nat.mod_lt (i + n) (by omega)

/-- info: Nat.mod_lt (x : Nat) {y : Nat} (hy : 0 < y) : x % y < y -/
#guard_msgs in
#check Nat.mod_lt

end ModSlotLemma
