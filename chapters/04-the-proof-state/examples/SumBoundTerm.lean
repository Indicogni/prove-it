-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumBoundTerm
The bounded sum of lesson 04-04 on `Nat`, from `d ∣ a`, `d ∣ b` and `0 < a + b` to
`d ∣ a + b ∧ d ≤ a + b`, written as one term with no `by` and no `have`. The forward script of
lesson 04-04 names the fact `d ∣ a + b` first and uses the name twice. Without the name, how often
does the term write that fact's proof? What does `#print` show for it?
-/
namespace SumBoundTerm

theorem sum_bound_term (d a b : Nat) (hpos : 0 < a + b) (hda : d ∣ a) (hdb : d ∣ b) :
    d ∣ a + b ∧ d ≤ a + b :=
  ⟨Nat.dvd_add hda hdb, Nat.le_of_dvd hpos (Nat.dvd_add hda hdb)⟩

/--
info: theorem SumBoundTerm.sum_bound_term : ∀ (d a b : Nat), 0 < a + b → d ∣ a → d ∣ b → d ∣ a + b ∧ d ≤ a + b :=
fun d a b hpos hda hdb => ⟨Nat.dvd_add hda hdb, Nat.le_of_dvd hpos (Nat.dvd_add hda hdb)⟩
-/
#guard_msgs in
#print sum_bound_term

end SumBoundTerm
