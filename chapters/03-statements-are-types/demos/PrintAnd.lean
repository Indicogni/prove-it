-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrintAnd
Lesson 03-02, for a fold. `#print` shows how Lean defines `And`. Compare it with a structure you
defined in chapter 02.
-/
namespace PrintAnd

/--
info: structure And (a b : Prop) : Prop
number of parameters: 2
fields:
  And.left : a
  And.right : b
constructor:
  And.intro {a b : Prop} (left : a) (right : b) : a ∧ b
-/
#guard_msgs in
#print And

end PrintAnd
