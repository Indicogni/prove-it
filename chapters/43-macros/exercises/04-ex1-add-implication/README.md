---
id: 43-04-ex1
tier: warm-up
minutes: 5
lesson: 43-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Add the arrow

`FormulaArrow.lean` holds the formula language of lesson 43-04 with one production missing: the arrow `→`, read "implies". The data type already has `Formula.imp`, and `Formula.eval` already computes it. What is missing is the line that teaches the parser the arrow, and the rule that turns it into data.

1. In the gap `s1`, declare the production for `→` in the category `formula`. The arrow binds more loosely than every other connective of the language, so `0 ∧ 1 → 2 ∨ 3` reads as `(0 ∧ 1) → (2 ∨ 3)`, and it chains to the right, so `0 → 1 → 2` reads as `0 → (1 → 2)`. Read the levels of the supplied productions to choose yours.
2. In the same gap, give the arrow its rule: `[prop| p → q]` becomes `Formula.imp` applied to the translations of `p` and `q`. Write it as a `macro_rules` of its own, after the supplied one.
3. In the gap `g1`, prove `imp_self` without the language: unfold `Formula.eval` and finish the Boolean goal.

The hidden checks write formulas with your arrow next to `∧`, `∨`, `¬`, parentheses and names of Lean formulas, and compare each with the tree it should be. A wrong level or a wrong grouping fails them.

Macros run while Lean reads a file, and `./prove check` runs this file's rules too. Read any rule you did not write before you check it.

File: `chapters/43-macros/exercises/04-ex1-add-implication/FormulaArrow.lean`

Done when: `./prove check 43-04-ex1` prints "goal met: pass".
