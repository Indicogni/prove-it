-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ElimTargets
Lessons 41-02 and 41-04: compare the motives. `Nat.rec` may return anything in `Sort u`. What may
`Or.rec` return? `And.rec`? `Eq.rec`? Read the type after `motive :` in each line.
-/
namespace ElimTargets

/--
info: Or.rec {a b : Prop} {motive : a ∨ b → Prop} (inl : ∀ (h : a), motive ⋯) (inr : ∀ (h : b), motive ⋯) (t : a ∨ b) :
  motive t
-/
#guard_msgs in
#check Or.rec

/--
info: And.rec.{u} {a b : Prop} {motive : a ∧ b → Sort u} (intro : (left : a) → (right : b) → motive ⋯) (t : a ∧ b) : motive t
-/
#guard_msgs in
#check And.rec

/--
info: Exists.rec.{u} {α : Sort u} {p : α → Prop} {motive : Exists p → Prop} (intro : ∀ (w : α) (h : p w), motive ⋯)
  (t : Exists p) : motive t
-/
#guard_msgs in
#check Exists.rec

/--
info: False.rec.{u} (motive : False → Sort u) (t : False) : motive t
-/
#guard_msgs in
#check False.rec

end ElimTargets
