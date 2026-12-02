-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# ChoiceAxioms
Lesson 32-04: what choosing costs. `Classical.choose` turns a proof of `∃ a, p a` into an `a`, and
`Classical.choose_spec` says that `a` satisfies `p`. A definition built that way must be marked
`noncomputable`. Which axioms do the theorems about it rest on? Can `#eval` run it? And which
axioms does the `choose` tactic bring into an ordinary proof?
-/
namespace ChoiceAxioms

section
variable {α : Type} {p : α → Prop} (h : ∃ x, p x)

/-- info: Classical.choose h : α -/
#guard_msgs in
#check Classical.choose h

/-- info: Classical.choose_spec h : p (Classical.choose h) -/
#guard_msgs in
#check Classical.choose_spec h

end

/-- For each `b`, one point that `f` sends to `b`, picked from the proof that one exists. -/
noncomputable def pick {α β : Type} (f : α → β) (hf : Function.Surjective f) : β → α :=
  fun b => Classical.choose (hf b)

/-- The picked point does land on `b`. -/
theorem pick_spec {α β : Type} (f : α → β) (hf : Function.Surjective f) (b : β) :
    f (pick f hf b) = b :=
  Classical.choose_spec (hf b)

/-- info: 'ChoiceAxioms.pick_spec' depends on axioms: [Classical.choice] -/
#guard_msgs in
#print axioms pick_spec

/-- Every surjection has a right inverse: a function `g` with `f (g b) = b` for every `b`. -/
theorem exists_right_inverse {α β : Type} (f : α → β) (hf : Function.Surjective f) :
    ∃ g : β → α, ∀ b, f (g b) = b := by
  choose g hg using hf -- @at c1
  exact ⟨g, hg⟩ -- @at c2

/-- info: 'ChoiceAxioms.exists_right_inverse' depends on axioms: [Classical.choice] -/
#guard_msgs in
#print axioms exists_right_inverse

/--
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'pick', which is 'noncomputable'
-/
#guard_msgs in
#eval pick (fun n : ℕ => n) (fun b => ⟨b, rfl⟩) 5

/-- The same pick, at 5: `pick_spec` says the picked point lands on 5, and for the identity map
that is the point itself. Its value is proved, and no code computes it. -/
theorem pick_five : pick (fun n : ℕ => n) (fun b => ⟨b, rfl⟩) 5 = 5 :=
  pick_spec (fun n : ℕ => n) (fun b => ⟨b, rfl⟩) 5

end ChoiceAxioms
