---
id: 43-04-ex2
tier: core
minutes: 8
lesson: 43-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The rule table

`FirewallRules.lean` holds a firewall's rule table as data, `List Rule`, and `decision`, which reads a table the way a firewall does: the first rule that names the port, or a range that holds it, decides, and a port no rule names is refused. Its `Rule` has one constructor more than the lesson's: `Rule.allowRange lo hi`. Give the file a language, so that a table can be written the way an administrator writes it.

1. In the gap `s1`, write the language, to the interface below.
2. In the gaps `g1` and `g2`, prove the two locked theorems without the language. Each is a closed statement about a list.

The interface:

- a syntax category named `rule`, with three productions: the word `allow` followed by a numeral; the word `deny` followed by a numeral; and a **range**, the word `allow` followed by two numerals with `..` between them (`allow 20..25` lets through every port from 20 to 25, and becomes `Rule.allowRange 20 25`). The lesson does not show the range; build it from the pieces it does show;
- a term form `[rule| …]` holding one rule, which becomes a value of `Rule` (`[rule| deny 7]` is `Rule.deny 7`);
- a term form `[rules| …]` holding rules separated by commas, possibly none, which becomes a `List Rule` in the same order (`[rules| allow 22, deny 23]` is `[Rule.allow 22, Rule.deny 23]`, and `[rules| ]` is the empty list);
- one rule for each shape.

The hidden checks write tables in your language and compare them with the lists they should be, including the empty table, ranges next to single ports, and a table whose first rule hides a later one. Outside the language, write the constructors as `Rule.allow` and `Rule.deny`, with the type name in front, as the locked theorems do.

Macros run while Lean reads a file, and `./prove check` runs this file's rules too. Read any rule you did not write before you check it. The math variant of the same skill is `43-04-ex2m`; do either.

File: `chapters/43-macros/exercises/04-ex2-the-rule-table/FirewallRules.lean`

Done when: `./prove check 43-04-ex2` prints "goal met: pass".
