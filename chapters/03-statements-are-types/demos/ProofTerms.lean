-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ProofTerms
Lesson 03-02. Proofs are values, so `#check` can print their types. Before each `#check`, say
aloud what you expect after the colon.
-/
namespace ProofTerms

/-- `IsEven n` states that `n` is even. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

/-- info: trivial : True -/
#guard_msgs in
#check trivial

/-- info: And (a b : Prop) : Prop -/
#guard_msgs in
#check And

theorem even_pair : IsEven 4 ∧ IsEven 6 := ⟨trivial, trivial⟩

/-- info: ProofTerms.even_pair : IsEven 4 ∧ IsEven 6 -/
#guard_msgs in
#check even_pair

theorem even_four : IsEven 4 := trivial

theorem even_pair_mixed : IsEven 4 ∧ IsEven 6 := ⟨even_four, by trivial⟩

/-- info: ProofTerms.even_pair_mixed : IsEven 4 ∧ IsEven 6 -/
#guard_msgs in
#check even_pair_mixed

theorem same (p : Prop) : p → p := fun h => h

/-- info: ProofTerms.same (p : Prop) : p → p -/
#guard_msgs in
#check same

end ProofTerms
