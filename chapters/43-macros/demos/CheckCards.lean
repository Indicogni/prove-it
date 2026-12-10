-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CheckCards
Lesson 43-01: the `#check` card of each library constant the lesson names as "what the notation
stands for" (AUTHORING §3.7 rule 6): `Dvd.dvd` behind `∣`, `Not` behind `¬`, `Ne` behind `≠`,
`GT.gt` behind `>`, `ite` behind `if … then … else`, `HAdd.hAdd` behind `+`. Outputs pinned
with `#guard_msgs`.
-/
namespace CheckCards

/-- info: Dvd.dvd.{u_1} {α : Type u_1} [self : Dvd α] : α → α → Prop -/
#guard_msgs in
#check Dvd.dvd

/-- info: Not (a : Prop) : Prop -/
#guard_msgs in
#check Not

/-- info: Ne.{u} {α : Sort u} (a b : α) : Prop -/
#guard_msgs in
#check Ne

/-- info: GT.gt.{u} {α : Type u} [LT α] (a b : α) : Prop -/
#guard_msgs in
#check GT.gt

/-- info: ite.{u} {α : Sort u} (c : Prop) [h : Decidable c] (t e : α) : α -/
#guard_msgs in
#check ite

/--
info: HAdd.hAdd.{u, v, w} {α : Type u} {β : Type v} {γ : outParam (Type w)} [self : HAdd α β γ] : α → β → γ
-/
#guard_msgs in
#check HAdd.hAdd

end CheckCards
