---
id: capstone-reflect-tactic
tier: capstone
minutes: 240
lesson: 44-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Part 2: the tactic `taut`

`decide` proves `(p && q) = (q && p)` for every `p q : Bool`, because it can try every value. It cannot prove `p ∧ q → q ∧ p` for `p q : Prop`, because a proposition is not a value it can try. Lesson 44-04 closed that gap for `∧` and `→`. This part closes it for every propositional connective, for closed statements, for goals with a dozen atoms, and with a refusal that tells the user which row of the truth table breaks the goal.

File: `capstones/reflect/tactic/Taut.lean`. It supplies the course's own decider (`Formula`, `Formula.eval`, `Formula.evalB`, `assignments`, `Formula.taut`), so open it after part `decider` passes. It also supplies the team's row-finder `Formula.falsifier n f`: the first row of the table for `n` atoms in which `f` is `false`, or `none` when there is no such row. You write everything that turns these into a tactic.

The file starts with `import Lean` and `open Lean Meta Elab Tactic`, as the files of chapter 44 do, so `Expr`, `MetaM`, `getMainGoal` and the rest are in scope.

## Who does what

Keep this table in view while you write. It is lesson 44-04's picture, with the cost of each step added.

| Step | Who runs it | Checked by the kernel? | What a bug costs |
|---|---|---|---|
| read the goal into a `Formula` and a table of atoms | your tactic, in `MetaM` | no | a refusal, or a term the kernel refuses |
| decide: is there a row in which the formula is false? | your tactic, as compiled or interpreted code (`Formula.falsifier`) | no | a wrong refusal, or a wrong message |
| `sound`, for every formula | proved once, in this file | yes, once | the part fails: `sound` is locked |
| `Formula.taut atoms.size f = true`, for this formula | the kernel, when it checks `Eq.refl true` | yes, it is the check | — |
| `Formula.eval env f` is the goal | `isDefEq` in your tactic, then the kernel again | yes | a refusal, or a kernel error |

## What to do

1. **`sound`** (region `g1`). Prove it again: the files do not import each other. Copy the lemmas you used in part `decider` (`getD_decide`, `eval_iff`, `mem_assignments`) into `helpers`, then your proof into `g1`. Copy your own proofs from part `decider`, or the ones in lesson 44-04's files. The statement is the same as in part 1. The `evalB` here is the course's, which may be written differently from yours: if a step of your proof fails here, compare the two definitions case by case, and the failing case shows what to change.
2. **Look at the supplied pieces.** In a scratch copy of the file (never the graded one), `#eval Formula.falsifier 2 (Formula.imp (Formula.atom 0) (Formula.atom 1))` should print the row in which `p → q` is false. `deriving ToExpr` on `Formula` gives you `toExpr f`, the `Expr` of a formula value, which is how the value your tactic computed gets into the proof term. Formula values written out in full are long; lesson 43-04's `[prop| …]` syntax category writes them for you. Copy its `declare_syntax_cat formula`, its `syntax` lines and its `macro_rules` into your scratch copy, rename its constructors to this file's (`Formula.var` is `Formula.atom` here, `Formula.tt` is `Formula.tru`, `Formula.ff` is `Formula.fls`) and add a rule for `↔`; then `#eval Formula.falsifier 2 [prop| 0 → 1]` reads as the formula it is. Keep it in the scratch copy; the graded file needs no syntax but `taut`.
3. **The reader** (in `helpers`). Start from lesson 44-04's `atomIndex` and `reify`, a function `Expr → StateT (Array Expr) MetaM Formula` whose state is the table of atoms seen so far. Extend it:
   - `True` and `False` are the constants ``` ``True ``` and ``` ``False ```; read them as `Formula.tru` and `Formula.fls`, not as atoms.
   - `¬ a` is the application of the constant ``` ``Not ``` to `a`. Lean unfolds `¬ a` to `a → False` when asked, but the goal as written is an application of `Not`, so it needs its own case.
   - `a ∨ b` and `a ↔ b` are applications of ``` ``Or ``` and ``` ``Iff ``` to two arguments, as `a ∧ b` is of ``` ``And ```.
   - An arrow `a → b` is an `Expr.forallE` whose body does not mention the bound variable (`b.hasLooseBVars` is `false`). It is an implication only when `a` is a proposition: test it with `isProp a`. Without that test, `Nat → p` is read as an implication from the atom `Nat`, and the table of atoms then holds a type where `sound` expects a proposition: the term your tactic builds is refused by the kernel. Any other `∀` is one atom.
   - Anything else is an atom. `atomIndex` compares a new atom with the ones already in the table using `isDefEq`, so `f x = x` written twice gets one index.

   A `match` on `Expr` with a case for each connective, and a last case for everything else, is the shape. Inside `do`, `(← reify a)` runs the reader on a part and uses its result in place. Write it as a plain `def`, as 44-04's `reify` is: each case calls `reify` on a smaller part of the `Expr`, so Lean accepts it as structurally recursive. The grader refuses `partial def`, whose result no proof can reason about.
4. **Closed goals** (in `helpers`). `∀ p q : Prop, (p → q) ↔ (¬ q → ¬ p)` is a `forallE` whose domain is `Prop` itself, the `Expr` `Expr.sort Level.zero`. Write a function that introduces such binders one at a time with `MVarId.intro`, inside `goal.withContext`, until the goal is something else. Give it a fuel argument (a number of steps it may take), as `introProps fuel goal`, so that Lean accepts it as structurally recursive. `whnfR` on the goal's type first lets it see through a reducible definition. In a `match` arm that is not inside `do`, write `pure goal`, not `return goal`: `return` on its own is a `do` keyword, and the grader refuses it outside a `do` block (write `do return goal` if you prefer the word).
5. **The elaborator** (region `s1`). `elab "taut" : tactic => withMainContext do …`. Introduce the leading propositions, read the goal (`instantiateMVars` on its type first), run `(reify target).run #[]` to get the formula and the table of atoms, then ask `f.falsifier atoms.size`:
   - `some row`: refuse with `throwError` (step 6).
   - `none`: build `env`, the table as an `Expr` of type `List Prop` (`mkListLit (Expr.sort Level.zero) atoms.toList`), check with `isDefEq` that `Formula.eval env f` (built with `mkApp2 (mkConst ``Formula.eval) env (toExpr f)`) is the goal, then assign the goal the term `sound env f (Eq.refl true)`, built with `mkApp3`, `mkConst ``sound` and `mkEqRefl (toExpr true)`, and leave no goal (`replaceMainGoal []`).

   **The heartbeat budget.** Lesson 44-04's `decide_prop` ran `Lean.Meta.check` on the whole term before it assigned it. That makes the elaborator compute `Formula.taut atoms.size f` itself, with its own unfolding machinery, which is slow and deeply recursive: on the hidden goal with eight atoms it runs out of the part's heartbeat budget. The kernel evaluates the same `Bool` function much faster, and it checks the term anyway when the theorem is added. So check only what is cheap and is your tactic's job, that the formula's meaning unfolds to the goal, and leave `Eq.refl true` to the kernel. If your reader has a bug, the kernel's refusal is the safety net: lesson 44-04's deeper fold "The kernel runs the decider" shows what it prints.
6. **The refusal message.** A user who sees `taut` fail should be able to check the refusal by hand. Name each atom with its truth value in the row, then the goal. For `p → q`, one format that works is a first line that says `taut` found the goal is not a tautology and lists `p := true, q := false`, then the goal `p → q` on an indented line below it; choose your own wording.

   The row is about the formula `taut` read, in which every atom is a separate proposition that can be true or false on its own. So a row can be one that no real situation matches: `2 + 2 = 4` is one atom, and `taut` refuses it with the row in which that atom is `false`; `Nat → p` beside `p` are two atoms, and a row may make the first `true` and the second `false`. A refusal says that the goal does not follow from its connectives alone, not that the goal is false. `DECISIONS.md` asks for these cases.

   `m!"…"` builds a message in which `{a}` prints an `Expr` as the user wrote it, `MessageData.joinSep` joins a list of messages with a separator, `atoms.toList.zip row` pairs each atom with its value, and `indentExpr target` prints the goal on its own indented line. The grader cannot read your message (a hidden check cannot compare message text in this mode); it checks that your tactic fails on goals that are not tautologies. The wording is yours, and `MEMO.md` asks you to show one.
7. **Use it.** Close `em`, `de_morgan`, `iff_chain`, `contrapositive`, `constants` and `le_or_not`, each with `taut` alone. In `le_or_not`, `x ≤ y` is one atom, met twice.
8. **Run the grader.** `./prove check capstones/reflect/tactic`. It appends goals of its own to a copy of your file and runs `taut` on each:

   | Kind | What it tests |
   |---|---|
   | tautologies with `¬`, `↔`, `True`, `False`, `∨` | each case of your reader |
   | closed statements, and one with some binders already introduced by `intro` | step 4 |
   | repeated atoms, atoms that are equations or applications, a `∀` over numbers, an arrow from `Nat` | the atom table and the arrow test of step 3 |
   | tautologies with eight and twelve atoms (256 and 4096 rows) | the heartbeat budget of step 5 |
   | goals that are not tautologies, among them `p → q`, `p ↔ ¬ p`, `False` and `2 + 2 = 4`, each written as `fail_if_success (have : p → q := by taut)` | that `taut` fails on them |

   `fail_if_success tac` succeeds only when `tac` fails, and it leaves the goal as it was, so the check after it still has its goal to close. To see it work, in a scratch copy of the file below your tactic, write `example (p q : Prop) : True := by fail_if_success (have : p → q := by taut); trivial`: it elaborates when `taut` refuses `p → q`, and reports an error when `taut` closes it. Each closed hidden goal's axioms are checked too: a tactic that admits a goal it cannot decide, or records the decider's answer as an axiom of its own, fails the part even where it closes every goal. And the hidden checks must read after your file as they read after the course's: a tactic, notation or command of yours that reuses one of their words (`fail_if_success`, `have`, `trivial`) fails the part.

## What is graded

`./prove check capstones/reflect/tactic` grades this file in the course's `same-file` mode: the hidden goals are appended to a copy of your file, so your `elab` runs while the copy is elaborated. Then: `sound` and the six locked statements unchanged, standard axioms for every theorem, yours and the hidden ones; each locked goal's proof applies `sound` (so a tactic that proves tautologies some other way does not count, however good it is); each hidden goal closed or refused as it should be, within the budget of 50000 heartbeats per declaration; and the tactic policy of `BRIEF.md`, under which `taut` may not run another tactic.

Done when: `./prove check capstones/reflect/tactic` prints "goal met: pass".
