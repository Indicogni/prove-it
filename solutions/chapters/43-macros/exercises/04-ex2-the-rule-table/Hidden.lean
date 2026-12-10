-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FirewallRules.Hidden

-- @lesson 43-04
/-- One rule in the language is one value of `Rule`. -/
theorem one_rule : [rule| deny 7] = Rule.deny 7 :=
  rfl

-- @lesson 43-04
/-- The lesson's table, in the language, is the list it says, in the same order. -/
theorem table_in_order :
    [rules| allow 22, deny 23, allow 80] = [Rule.allow 22, Rule.deny 23, Rule.allow 80] :=
  rfl

-- @lesson 43-04
/-- A range in the language is one value of `Rule`, with its two ends in order. -/
theorem range_rule : [rule| allow 20..25] = Rule.allowRange 20 25 :=
  rfl

-- @lesson 43-04
/-- A range can stand anywhere in a table, next to single ports. -/
theorem range_in_table :
    [rules| deny 22, allow 20..25, allow 80] =
      [Rule.deny 22, Rule.allowRange 20 25, Rule.allow 80] :=
  rfl

-- @lesson 43-04
/-- A range written in the language lets through a port between its ends. -/
theorem range_lets_through : decision 24 [rules| allow 20..25, deny 24] = true := by
  decide

-- @lesson 43-04
/-- A table with one rule is a list with one rule. -/
theorem single_table : [rules| allow 443] = [Rule.allow 443] :=
  rfl

-- @lesson 43-04
/-- A table with no rules is the empty list. -/
theorem empty_table : ([rules| ] : List Rule) = [] :=
  rfl

-- @lesson 43-04
/-- A table written in the language is read by `decision` like any other list. -/
theorem shadowed_in_language : decision 22 [rules| deny 22, allow 22, allow 80] = false := by
  decide

end FirewallRules.Hidden
