---
id: capstone-reflect-decider
tier: capstone
minutes: 150
lesson: 44-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Part 1: the decider

A tactic built by reflection is only as good as the function it runs and the theorem that says what that function's answer means. This part builds both, for the full set of propositional connectives: the truth value of a formula on one row, the truth-table decider, and the two theorems that pin the decider down, soundness and completeness.

File: `capstones/reflect/decider/Decider.lean`. It supplies:

- `Formula`, the formulas as data: `Formula.atom i` (the atom numbered `i`), `Formula.tru` and `Formula.fls` (the constants `True` and `False`), `Formula.not`, `Formula.and`, `Formula.or`, `Formula.imp` and `Formula.iff`. Lesson 44-04 had only `atom`, `and` and `imp`.
- `Formula.eval env f`, what `f` means when atom `i` stands for the proposition `env.getD i False`. `getD` is read "get, with a default": the entry at position `i` of the list, or the default `False` when the list is shorter. So an atom past the end of `env` means `False`.
- `assignments n`, every list of `n` truth values: the rows of the truth table for `n` atoms. Run `#eval assignments 2` in a scratch file (never in the graded one) and check that you get four rows, with the value of atom 0 first in each row.
- Three formulas the witnesses use: `emF` is `p ∨ ¬ p`, `peirceF` is Peirce's law `((p → q) → p) → p`, and `deMorganF` is `¬ (p ∧ q) ↔ ¬ p ∨ ¬ q`, each with `p` as atom 0 and `q` as atom 1.

## What to do

1. **`Formula.evalB`** (region `s1`). Write the truth value of `f` on the row `v`, one case per constructor, with a `match`. An atom reads its value with `v.getD i false`, so an atom past the end of the row is `false`, as in `eval`. Use the `Bool` operators: `!` (not), `&&` (and), `||` (or) and `==` (equal; on `Bool` it is `true` exactly when both sides have the same value, which is what `↔` needs). An implication `a → b` is false only when `a` is true and `b` is false; lesson 44-04 wrote it as `!a.evalB v || b.evalB v`.

   **Vocabulary** of your two definitions: `Formula` and its constructors, `assignments`, `Formula.evalB`, `List` and `List.getD`, `List.all`, `List.any`, `List.foldr`, `List.foldl`, `List.map`, `List.length`, `Bool` and its operators, `Nat`, `match` and `if`. The definitions may not use `Formula.eval` or anything about `Prop`: the decider must be a function that runs.
2. **`Formula.taut`** (region `s2`). Write `true` when `f` is `true` in every row of `assignments n`. One line is enough; lesson 44-04's decider is the model.
3. **`eval_iff`**. The truth-value reading agrees with the meaning on every formula, when each atom's truth value is that of its proposition. "That of its proposition" is `@decide p (Classical.propDecidable p)`: classically every proposition is true or false, and `decide` turns that into a `Bool`. Prove it by `induction f`. Lesson 44-04 did the `atom`, `and` and `imp` cases; the `atom` case needs the helper `getD_decide` from that lesson. Copy its statement into `helpers` and prove it again: the lesson's proof ends its `succ` case with `simpa using ih k`, which works here too; so does `simp only [List.map_cons, List.getD_cons_succ]`, which turns the goal into the induction hypothesis at `k`, followed by `exact ih k`. For `not`, rewrite with the hypothesis backwards and split on the `Bool` value of the inner formula, as 44-04 did for `imp`. For `iff`, split on the values of both sides. `Bool.and_eq_true`, `Bool.or_eq_true` and `Bool.not_eq_true'` are the `simp` facts that turn a `Bool` equation into a statement.
4. **`mem_assignments`**. Every list of truth values is a row of the table for its own length. Induction on the list; in the step, `List.mem_flatMap` says what it takes to be in `assignments (n + 1)`.
5. **`sound`**. When the decider says `true` for as many atoms as there are propositions in `env`, the formula holds for those propositions. The row to use is `env.map fun p => @decide p (Classical.propDecidable p)`: it is in the table (step 4, and `List.length_map`), the decider says the formula is `true` there (`List.all_eq_true`), and `eval_iff` turns that into `f.eval env`.
6. **`complete`**. When the formula is `true` in every row with `n` entries, the decider says `true`. You need a fact the file does not state: every row of `assignments n` has `n` entries. Prove it in `helpers`, by induction on `n`.
7. **The witnesses.** `peirce_by_hand` and `deMorgan_by_hand` apply `sound` to two propositions and one formula; what is left is the decider's answer, `Formula.taut [p, q].length peirceF = true`. `rfl` closes it: the kernel computes `[p, q].length` as `2` and runs the decider. `decide` refuses it, because the goal mentions the variables `p` and `q`, and `decide` will not work on a goal with free variables (`simp only [List.length_cons, List.length_nil]` first removes them). `em_complete` applies `complete`; what is left is a statement about every row with one entry, which you prove by taking the row apart (`cases v`, twice) and computing. A row with no entry, or with two, contradicts the length hypothesis: `simp at hv` closes those cases.

Run `./prove check capstones/reflect/decider` after each step. The grader also runs your `evalB` and `taut` on formulas the file does not contain, and applies `sound` and `complete` to a formula with three propositions.

## Why both `sound` and `complete`

A decider that answers `false` for every formula is sound: it never says `true` for a formula that can be false. A tactic built on it refuses every goal. A decider that answers `true` for every formula is complete, and a tactic built on it would close `p → q`, if only `sound` could be proved for it. The two theorems together pin `taut` down: it says `true` exactly for the formulas that are `true` in every row of the table. On the software path, lesson 22-04 asked the same two questions of a search.

`eval_iff` does the same for `evalB`. Each wrong reading of a connective, such as `↔` read as "both sides hold", or an atom past the end read as `true`, makes one case of `eval_iff` false, and the grader's hidden checks run `evalB` on rows where those readings differ.

## What is graded

`./prove check capstones/reflect/decider` grades this file like a gate: definitions and locked statements unchanged, standard axioms, the tactic policy of your Mastery path, your two definitions within the vocabulary, the witnesses applying their theorems, and the hidden checks. A failed check names what failed and the lesson to revisit, never the answer.

Done when: `./prove check capstones/reflect/decider` prints "goal met: pass".
