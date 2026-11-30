-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SwappedNames
Lesson 04-06, the share service. The comment rule, restated with its two conditions as arrows. The
proof introduces the conditions, applies the rule, and closes its two goals. Lean underlines the
two `exact` lines. Which line holds the mistake?
-/
namespace SwappedNames

theorem may_comment (canView verified canComment : Prop)
    (commentRule : canView → verified → canComment) :
    canView → verified → canComment := by
  intro hVerified hView -- @at w1 -- @safe
  apply commentRule -- @at w2 -- @choice
  · exact hView -- @at w3 -- @safe
  · exact hVerified -- @at w4 -- @safe

end SwappedNames
