---
id: 43-04-ex2m
tier: core
minutes: 8
lesson: 43-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The formula language

`FormulaLanguage.lean` holds propositional formulas as data, `Formula`, and `Formula.eval v`, a formula's truth value under a valuation `v : Nat → Bool`, which gives the atom `pₙ` the truth value `v n`. Give the file a language for formulas, with the conventions a logic text uses for leaving out parentheses.

1. In the gap `s1`, write the language, to the interface below.
2. In the gap `g1`, prove De Morgan's law for the evaluator without the language: unfold `Formula.eval` and finish the Boolean goal.

The interface, as a logic text states it:

- a syntax category named `formula`;
- an atom is a numeral `n`, standing for `pₙ` (it becomes `Formula.var n`), or an identifier, which stands for the whole Lean formula of that name, as a schematic letter such as φ does in a logic text; `⊤` and `⊥` (typed `\top` and `\bot`) are the constants true and false (they become `Formula.tt` and `Formula.ff`);
- the connectives are `¬`, `∧`, `∨` and `→`, and parentheses may surround any formula;
- `¬` binds tightest, then `∧`, then `∨`, then `→`; each binary connective chains to the right;
- an atom, a constant or a parenthesised formula fits anywhere a formula can stand, including right after `¬`;
- a term form `[prop| …]` holds one formula and becomes a value of `Formula`, with one rule for each production.

You choose the levels. In EXPLAIN IT, say which number you gave each production and each slot, and why.

The hidden checks write formulas in your language and compare each with the tree it should be: `∧` before `∨` before `→`, chains grouped to the right, `¬` taking the smallest formula after it, parentheses, and names of Lean formulas standing for whole formulas.

Macros run while Lean reads a file, and `./prove check` runs this file's rules too. Read any rule you did not write before you check it. The code variant of the same skill is `43-04-ex2`; do either.

File: `chapters/43-macros/exercises/04-ex2m-the-formula-language/FormulaLanguage.lean`

Done when: `./prove check 43-04-ex2m` prints "goal met: pass".
