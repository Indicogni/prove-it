-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# CantorHook
The chapter 32 hook: Mathlib's statement of Cantor's theorem, as `#check` prints it on the course's
pin, and the axioms its proof rests on. Read the statement before the chapter explains `Set α`,
`Function.Surjective` and the diagonal argument behind it.
-/
namespace CantorHook

/-- info: @Function.cantor_surjective : ∀ {α : Type u_1} (f : α → Set α), ¬Function.Surjective f -/
#guard_msgs in
#check @Function.cantor_surjective

/-- info: 'Function.cantor_surjective' does not depend on any axioms -/
#guard_msgs in
#print axioms Function.cantor_surjective

end CantorHook
