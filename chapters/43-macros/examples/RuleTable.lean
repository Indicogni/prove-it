-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RuleTable
Lesson 43-04: a firewall rule table written in the file as a small language. `Rule` is the data,
`decision` reads a table the way a firewall does (the first rule that names the port decides), and
the syntax category `rule` with the brackets `[rule| …]` and `[rules| …]` lets you write a table
as an administrator would. The file models one list of port rules; it says nothing about packets,
addresses or a real firewall's behaviour.
-/
namespace RuleTable

/-- One line of a firewall table: allow or deny traffic to a port. -/
inductive Rule where
  | allow : Nat → Rule
  | deny : Nat → Rule

/-- Whether traffic to `port` gets through: the first rule that names the port decides, and a
port that no rule names is refused. -/
def decision (port : Nat) : List Rule → Bool
  | [] => false
  | Rule.allow p :: rest => if p == port then true else decision port rest
  | Rule.deny p :: rest => if p == port then false else decision port rest

declare_syntax_cat rule
syntax "allow " num : rule
syntax "deny " num : rule
syntax "[rule| " rule "]" : term
syntax "[rules| " rule,* "]" : term

macro_rules
  | `([rule| allow $n:num]) => `(Rule.allow $n)
  | `([rule| deny $n:num]) => `(Rule.deny $n)

macro_rules
  | `([rules| ]) => `(([] : List Rule))
  | `([rules| $r]) => `([[rule| $r]])
  | `([rules| $r, $rs,*]) => `([rule| $r] :: [rules| $rs,*])

/-- The table of this lesson, written as an administrator writes it. -/
def table : List Rule := [rules| allow 22, deny 23, allow 80]

/-- info: def RuleTable.table : List Rule :=
[Rule.allow 22, Rule.deny 23, Rule.allow 80] -/
#guard_msgs in
#print table

/-- Does traffic to port 23 get through? -/
theorem port_23_refused : decision 23 table = false := by
  decide

/-- Does traffic to port 80 get through? -/
theorem port_80_allowed : decision 80 table = true := by
  decide

end RuleTable
