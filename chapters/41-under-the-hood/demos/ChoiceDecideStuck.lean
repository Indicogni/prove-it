-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ChoiceDecideStuck
Lesson 41-04: computability. `Classical.propDecidable` makes every proposition decidable, by
choice. `decide` evaluates a decision procedure. What happens when the procedure is the one choice
provides, even for the proposition `True`?
-/
namespace ChoiceDecideStuck

example : @decide True (Classical.propDecidable True) = true := by
  decide

end ChoiceDecideStuck
