-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ParensNotBrackets
Lesson 05-01: angle brackets `⟨ ⟩` build and take apart a conjunction; parentheses `( )` do not.
`(hp, hq)` is a pair of data, so Lean asks for types where it was given proofs (pinned below).
In an `obtain` pattern, parentheses only group, so a comma inside them does not parse: the file's
last theorem fails to parse, and its message is in the generated output.
-/
namespace ParensNotBrackets

/--
error: Application type mismatch: The argument
  hq
has type
  q
of sort `Prop` but is expected to have type
  ?m.3
of sort `Type ?u.6` in the application
  (?m.4, hq)
-/
#guard_msgs in
theorem pair_with_parens (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  exact (hp, hq)

theorem take_apart_with_parens (p q : Prop) (h : p ∧ q) : q := by
  obtain (hp, hq) := h
  exact hq

end ParensNotBrackets
