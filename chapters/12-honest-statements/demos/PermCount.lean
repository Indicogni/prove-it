-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PermCount
The core theorem behind 12-01's deeper fold: two lists are rearrangements of each other
(`List.Perm`, chapter 09) exactly when every value occurs equally often in both. Read the type:
which side is the definition chapter 09 uses, and which side is `SortsTo`'s counts clause?
-/
namespace PermCount

/--
info: List.perm_iff_count.{u_1} {α : Type u_1} [BEq α] [LawfulBEq α] {l₁ l₂ : List α} :
  l₁.Perm l₂ ↔ ∀ (a : α), List.count a l₁ = List.count a l₂
-/
#guard_msgs in
#check List.perm_iff_count

end PermCount
