-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace IntroAs.Hidden

-- @lesson 43-03
/-- A name the file never used, then that name in the next line. -/
theorem first_of_three (a b c : Prop) (hb : b) (hc : c) : a → a ∧ b ∧ c := by
  intro_as ha
  exact And.intro ha (And.intro hb hc)

-- @lesson 43-03
/-- Two uses in a row, each with its own name, used out of order. -/
theorem flip_pair (p q : Prop) : p → q → q ∧ p := by
  intro_as first
  intro_as second
  exact And.intro second first

-- @lesson 43-03
/-- The chosen name is the one `apply` and `exact` see. -/
theorem through_a_function (p q : Prop) (f : p → q) : p → q := by
  intro_as x
  exact f x

end IntroAs.Hidden
