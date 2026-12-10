-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ListHead
Lesson 40-02. A list's type does not say how long the list is. What do the library's two ways of
taking the first element of a list ask for, and what do they return?
-/
namespace ListHead

/-- info: @List.head? : {α : Type u_1} → List α → Option α -/
#guard_msgs in
#check @List.head?

/-- info: @List.head : {α : Type u_1} → (as : List α) → as ≠ [] → α -/
#guard_msgs in
#check @List.head

/-- info: none -/
#guard_msgs in
#eval ([] : List Nat).head?

end ListHead
