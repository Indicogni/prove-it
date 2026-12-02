-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DependentIf
Lesson 21-01. `statusOr` names the check: `if h : 2 < fields.size`. What does each call below
print, and which branch does each one take? The two `#check` lines show the functions behind a
plain `if` and an `if` that names its proof: what does each branch have to be?
-/
namespace DependentIf

/-- info: @ite : {α : Sort u_1} → (c : Prop) → [h : Decidable c] → α → α → α -/
#guard_msgs in
#check @ite

/-- info: @dite : {α : Sort u_1} → (c : Prop) → [h : Decidable c] → (c → α) → (¬c → α) → α -/
#guard_msgs in
#check @dite

def statusOr (fields : Array String) : String :=
  if h : 2 < fields.size then fields[2] else "-"

/-- info: "200" -/
#guard_msgs in
#eval statusOr #["GET", "/health", "200"]

/-- info: "-" -/
#guard_msgs in
#eval statusOr #["GET"]

/-- info: 'DependentIf.statusOr' does not depend on any axioms -/
#guard_msgs in
#print axioms statusOr

end DependentIf
