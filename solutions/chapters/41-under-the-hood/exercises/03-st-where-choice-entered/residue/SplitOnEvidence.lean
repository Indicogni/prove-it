-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SplitOnEvidence
Evidence for `split_on` in `ANSWERS.toml` of 41-03-st: the proof splits on each accepted decidable
proposition about `n` instead of on the flag. In each branch, either the case gives `n % 2 = 0`
by arithmetic, or the flag cannot hold, and `hoff` gives the answer. Each footprint stays within
`propext` and `Quot.sound`, as the item asks.
-/
namespace SplitOnEvidence

theorem split_eq0 (flag : Prop) (n : Nat) (hon : flag → n % 2 = 0)
    (hoff : ¬flag → n % 2 = 0) : n % 2 = 0 := by
  by_cases hn : n % 2 = 0
  · first
    | exact hn
    | exact Decidable.of_not_not hn
    | exact (Nat.mod_two_eq_zero_or_one n).resolve_right hn
    | exact hoff (fun hf => absurd (hon hf) (by rw [Decidable.of_not_not hn]; decide))
    | omega
    | exact hoff (fun hf => absurd (hon hf) (by omega))
  · first
    | exact hn
    | exact Decidable.of_not_not hn
    | exact (Nat.mod_two_eq_zero_or_one n).resolve_right hn
    | exact hoff (fun hf => absurd (hon hf) (by rw [Decidable.of_not_not hn]; decide))
    | omega
    | exact hoff (fun hf => absurd (hon hf) (by omega))

theorem split_eq1 (flag : Prop) (n : Nat) (hon : flag → n % 2 = 0)
    (hoff : ¬flag → n % 2 = 0) : n % 2 = 0 := by
  by_cases hn : n % 2 = 1
  · first
    | exact hn
    | exact Decidable.of_not_not hn
    | exact (Nat.mod_two_eq_zero_or_one n).resolve_right hn
    | exact hoff (fun hf => absurd (hon hf) (by rw [Decidable.of_not_not hn]; decide))
    | omega
    | exact hoff (fun hf => absurd (hon hf) (by omega))
  · first
    | exact hn
    | exact Decidable.of_not_not hn
    | exact (Nat.mod_two_eq_zero_or_one n).resolve_right hn
    | exact hoff (fun hf => absurd (hon hf) (by rw [Decidable.of_not_not hn]; decide))
    | omega
    | exact hoff (fun hf => absurd (hon hf) (by omega))

theorem split_ne0 (flag : Prop) (n : Nat) (hon : flag → n % 2 = 0)
    (hoff : ¬flag → n % 2 = 0) : n % 2 = 0 := by
  by_cases hn : n % 2 ≠ 0
  · first
    | exact hn
    | exact Decidable.of_not_not hn
    | exact (Nat.mod_two_eq_zero_or_one n).resolve_right hn
    | exact hoff (fun hf => absurd (hon hf) (by rw [Decidable.of_not_not hn]; decide))
    | omega
    | exact hoff (fun hf => absurd (hon hf) (by omega))
  · first
    | exact hn
    | exact Decidable.of_not_not hn
    | exact (Nat.mod_two_eq_zero_or_one n).resolve_right hn
    | exact hoff (fun hf => absurd (hon hf) (by rw [Decidable.of_not_not hn]; decide))
    | omega
    | exact hoff (fun hf => absurd (hon hf) (by omega))

theorem split_ne1 (flag : Prop) (n : Nat) (hon : flag → n % 2 = 0)
    (hoff : ¬flag → n % 2 = 0) : n % 2 = 0 := by
  by_cases hn : n % 2 ≠ 1
  · first
    | exact hn
    | exact Decidable.of_not_not hn
    | exact (Nat.mod_two_eq_zero_or_one n).resolve_right hn
    | exact hoff (fun hf => absurd (hon hf) (by rw [Decidable.of_not_not hn]; decide))
    | omega
    | exact hoff (fun hf => absurd (hon hf) (by omega))
  · first
    | exact hn
    | exact Decidable.of_not_not hn
    | exact (Nat.mod_two_eq_zero_or_one n).resolve_right hn
    | exact hoff (fun hf => absurd (hon hf) (by rw [Decidable.of_not_not hn]; decide))
    | omega
    | exact hoff (fun hf => absurd (hon hf) (by omega))

theorem split_pos (flag : Prop) (n : Nat) (hon : flag → n % 2 = 0)
    (hoff : ¬flag → n % 2 = 0) : n % 2 = 0 := by
  by_cases hn : 0 < n % 2
  · first
    | exact hn
    | exact Decidable.of_not_not hn
    | exact (Nat.mod_two_eq_zero_or_one n).resolve_right hn
    | exact hoff (fun hf => absurd (hon hf) (by rw [Decidable.of_not_not hn]; decide))
    | omega
    | exact hoff (fun hf => absurd (hon hf) (by omega))
  · first
    | exact hn
    | exact Decidable.of_not_not hn
    | exact (Nat.mod_two_eq_zero_or_one n).resolve_right hn
    | exact hoff (fun hf => absurd (hon hf) (by rw [Decidable.of_not_not hn]; decide))
    | omega
    | exact hoff (fun hf => absurd (hon hf) (by omega))

theorem split_lt1 (flag : Prop) (n : Nat) (hon : flag → n % 2 = 0)
    (hoff : ¬flag → n % 2 = 0) : n % 2 = 0 := by
  by_cases hn : n % 2 < 1
  · first
    | exact hn
    | exact Decidable.of_not_not hn
    | exact (Nat.mod_two_eq_zero_or_one n).resolve_right hn
    | exact hoff (fun hf => absurd (hon hf) (by rw [Decidable.of_not_not hn]; decide))
    | omega
    | exact hoff (fun hf => absurd (hon hf) (by omega))
  · first
    | exact hn
    | exact Decidable.of_not_not hn
    | exact (Nat.mod_two_eq_zero_or_one n).resolve_right hn
    | exact hoff (fun hf => absurd (hon hf) (by rw [Decidable.of_not_not hn]; decide))
    | omega
    | exact hoff (fun hf => absurd (hon hf) (by omega))

theorem split_dvd (flag : Prop) (n : Nat) (hon : flag → n % 2 = 0)
    (hoff : ¬flag → n % 2 = 0) : n % 2 = 0 := by
  by_cases hn : 2 ∣ n
  · first
    | exact hn
    | exact Decidable.of_not_not hn
    | exact (Nat.mod_two_eq_zero_or_one n).resolve_right hn
    | exact hoff (fun hf => absurd (hon hf) (by rw [Decidable.of_not_not hn]; decide))
    | omega
    | exact hoff (fun hf => absurd (hon hf) (by omega))
  · first
    | exact hn
    | exact Decidable.of_not_not hn
    | exact (Nat.mod_two_eq_zero_or_one n).resolve_right hn
    | exact hoff (fun hf => absurd (hon hf) (by rw [Decidable.of_not_not hn]; decide))
    | omega
    | exact hoff (fun hf => absurd (hon hf) (by omega))

/-- info: 'SplitOnEvidence.split_eq0' does not depend on any axioms -/
#guard_msgs in
#print axioms split_eq0

/-- info: 'SplitOnEvidence.split_eq1' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms split_eq1

/-- info: 'SplitOnEvidence.split_ne0' does not depend on any axioms -/
#guard_msgs in
#print axioms split_ne0

/-- info: 'SplitOnEvidence.split_ne1' depends on axioms: [propext] -/
#guard_msgs in
#print axioms split_ne1

/-- info: 'SplitOnEvidence.split_pos' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms split_pos

/-- info: 'SplitOnEvidence.split_lt1' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms split_lt1

/-- info: 'SplitOnEvidence.split_dvd' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms split_dvd


end SplitOnEvidence
