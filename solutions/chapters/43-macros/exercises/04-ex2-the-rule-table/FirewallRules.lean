-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FirewallRules
Core (code) for lesson 43-04: a firewall's rule table as data, and the function that reads it.
You give the file a small language, so that a table can be written the way an administrator
writes it. The course's hidden checks write tables in your language and compare them with the
lists they should be. The file models one list of port rules; it says nothing about packets,
addresses or a real firewall.
-/
namespace FirewallRules

/-- One line of a firewall table: allow or deny traffic to a port, or allow every port from
`lo` to `hi`, both included. -/
inductive Rule where
  | allow : Nat → Rule
  | deny : Nat → Rule
  | allowRange : Nat → Nat → Rule

/-- Whether traffic to `port` gets through: the first rule that names the port (or a range that
holds it) decides, and a port that no rule names is refused. -/
def decision (port : Nat) : List Rule → Bool
  | [] => false
  | Rule.allow p :: rest => if p == port then true else decision port rest
  | Rule.deny p :: rest => if p == port then false else decision port rest
  | Rule.allowRange lo hi :: rest => if lo ≤ port ∧ port ≤ hi then true else decision port rest

-- >>> GAP s1 (core): the category `rule`, its three productions, `[rule| …]`, `[rules| …]` and their rules.
declare_syntax_cat rule
syntax "allow " num : rule
syntax "allow " num ".." num : rule
syntax "deny " num : rule
syntax "[rule| " rule "]" : term
syntax "[rules| " rule,* "]" : term

macro_rules
  | `([rule| allow $n:num]) => `(Rule.allow $n)
  | `([rule| allow $lo:num .. $hi:num]) => `(Rule.allowRange $lo $hi)
  | `([rule| deny $n:num]) => `(Rule.deny $n)

macro_rules
  | `([rules| ]) => `(([] : List Rule))
  | `([rules| $r]) => `([[rule| $r]])
  | `([rules| $r, $rs,*]) => `([rule| $r] :: [rules| $rs,*])
-- <<< GAP s1

/-- The lesson's table refuses port 23. -/
theorem port_23_refused :
    decision 23 [Rule.allow 22, Rule.deny 23, Rule.allow 80] = false := by
  -- >>> GAP g1 (core): evaluate the decision.
  decide
  -- <<< GAP g1

/-- When a rule and a later range both name a port, the first one decides. -/
theorem first_rule_decides : decision 22 [Rule.deny 22, Rule.allowRange 20 25] = false := by
  -- >>> GAP g2 (core): evaluate the decision.
  decide
  -- <<< GAP g2

end FirewallRules
