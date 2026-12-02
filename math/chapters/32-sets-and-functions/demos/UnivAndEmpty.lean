-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# UnivAndEmpty
Lesson 32-02: the set `Set.univ` of every element of a type, and what membership in it says
(`demos/OldSetNames.lean` pins the card for `∅`). Then one question about all sets of a type at
once: does Lean already know the laws of `∩`, `∪` and `ᶜ` as one structure? Predict each answer
before you read it.
-/
namespace UnivAndEmpty

/--
info: def Set.univ.{u} : {α : Type u} → Set α :=
fun {α} => {_a | True}
-/
#guard_msgs in
#print Set.univ

/-- info: @Set.mem_univ : ∀ {α : Type u_1} (x : α), x ∈ Set.univ -/
#guard_msgs in
#check @Set.mem_univ

/-- info: Set.instBooleanAlgebra -/
#guard_msgs in
#synth BooleanAlgebra (Set ℕ)

end UnivAndEmpty
