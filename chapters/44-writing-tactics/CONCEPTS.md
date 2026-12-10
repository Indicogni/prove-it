<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 44 · Metaprogramming II: writing tactics

A recap of each lesson in plain words, for coming back to later. It is not the lesson: each section has the idea, one worked example that is not an exercise, the real mistakes with Lean's real messages, and where to read more.

## 44-01 · The monad stack

To Lean's own programs, a goal is not text. It is a value of type `Expr` (read "expression"), an inductive type whose constructors are the nodes of a tree. The exercises write four: `const` (a named constant such as `And`), `app` (a function applied to one argument), `lam` (`fun`) and `forallE` (`∀`, and also `→`, which is a `∀` whose body never uses its variable). Printouts also show `bvar` (a bound variable, stored as a number) and `sort` (`Prop`, `Type`), and lesson 44-02 meets `fvar` (a variable of the local context); lesson 44-04 writes `Expr.sort Level.zero`, which is `Prop`. `p ∧ q` is `And` applied to `p`, then the result applied to `q`: two `app` nodes over `const And`. `a ∣ b` on `Nat` is `Dvd.dvd` applied to four arguments, because the elaborator filled in the type and the instance.

A bound variable is a **de Bruijn index**: a number that counts binders outward from where it occurs, the nearest at 0. In `∀ (p q : Prop), p ∧ q → q ∧ p`, the conclusion sits under `p`, `q` and the hypothesis, so there `p` is `bvar 2`; the hypothesis's type sits under `p` and `q` only, so there `p` is `bvar 1`. Renaming a bound variable never changes the term.

Programs that need more than their argument run in a stack of monads; this chapter writes `MetaM` and `TacticM` programs, and lesson 44-01 names the other two layers only in its deeper fold "The whole stack". The stack, bottom to top, each layer built from the one below with a read-only context (`ReaderT`) and a state kept in a box the program can overwrite (`StateRefT'`): `CoreM` on `EIO Exception` adds the environment, the options and fresh names; `MetaM` adds the local context and the holes (metavariables); `TermElabM` adds the elaborator's to-do list; `TacticM` adds the list of goals. A program for a lower layer runs in a higher one: Lean inserts the conversion, a lift, by itself, so a `CoreM` function such as `demos/MonadStack.lean`'s `statementOf` is called from `MetaM` as it is. `#eval show MetaM Unit from do …` runs a `MetaM` program in the editor; `getConstInfo ``n` fetches a declaration (``` ``n ``` is a name checked to exist), `.type` and `.value!` its type and body, and `logInfo m!"…"` prints a message.

**If you program:** `Expr` is an abstract syntax tree after type checking, and the four monads are a reader-and-state stack over an exception monad, the shape of many interpreters.

**If you write proofs:** de Bruijn indices make α-equivalent terms (terms that differ only in bound names) identical, so "equal up to renaming" is equality of trees.

**Worked example.** `demos/GoalAsData.lean` builds `True ∧ False` by hand, `mkApp2 (mkConst ``And) (mkConst ``True) (mkConst ``False)`, and `logInfo` prints it as `True ∧ False`: the printer turns the tree back into notation. `demos/DvdAddRightTree.lean` prints the tree of `Nat.dvd_add_right`, whose conclusion is an `↔`: its root is `Iff`, not `Dvd.dvd`.

**Real mistakes.** Asking `#eval` to run a tactic. `#eval` can build the contexts of `CoreM`, `MetaM` and `TermElabM`, but outside a proof it has no goal list for `TacticM` (`demos/EvalTacticM.lean`):

```text
chapters/44-writing-tactics/demos/EvalTacticM.lean:12:0: error: Unable to synthesize `MonadEval` instance to adapt
  TacticM Unit
to `IO` or `Command.CommandElabM`.
```

Writing a name with one backtick. `` `Nat.dvd_tran `` is a name nothing checks, so the typo surfaces only when `getConstInfo` runs; ``` ``Nat.dvd_tran ``` is refused while the file is read (`demos/CheckedNames.lean`). Testing for `Dvd.dvd` with two arguments: `isAppOfArity ``Dvd.dvd 2` is false for every divisibility on `Nat`, because the tree holds four.

**Read more.** The [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/) for this course's Lean, and the core sources at the v4.36.0 tag: [`Lean/Expr.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Expr.lean) (the type `Expr`), [`Lean/CoreM.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/CoreM.lean) and [`Lean/Meta/Basic.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Meta/Basic.lean) (the first two layers of the stack). N. G. de Bruijn, "Lambda calculus notation with nameless dummies", Indagationes Mathematicae, 1972, where the indices come from. The community book [Metaprogramming in Lean 4](https://leanprover-community.github.io/lean4-metaprogramming-book/) is a secondary tour of the same API (`DECISIONS/open-44-metaprogramming-book.md` records why it is cited). <!-- lint-allow: number reason=a publication year, not a count -->

## 44-02 · Inspecting and building terms

A program that reads goals asks four kinds of question about a term, all in `MetaM`. `whnf` (weak head normal form) unfolds the outermost function until a constructor, a binder or a stuck term shows, and leaves the arguments alone: `¬True` becomes `True → False`, and a goal written `Both p q` becomes `p ∧ q`. `inferType` gives a term's type; a proof's type is its statement. `isDefEq` asks whether two terms compute to the same term, the check `rfl` makes. It never looks for a proof: with `n : Nat` in the context it says yes for `n + 0` and `n`, and no for `0 + n` and `n`, although both equations are true. The fourth kind builds terms.

Building comes in two strengths. `mkApp` and `mkApp2` put a function and its arguments into `Expr.app` nodes and check nothing. `mkAppM` looks up the constant's type, makes a hole for each implicit argument, fills the holes from the types of the explicit arguments, and stops when an argument does not fit or a hole stays open. (A deeper fold of the lesson shows `forallTelescope`, which opens the binders of a `∀` as local variables, and `mkLambdaFVars`, which closes them again as a `fun`.) A quotation `` `(…) `` is `Syntax`, a tree of tokens with no type; `Term.elabTerm` turns it into an `Expr`.

An `elab … : term` command declares new term syntax and the `TermElabM` program behind it. The term the program returns is checked three times: by `mkAppM` while it is built, against the statement where it is used, and by the kernel with the declaration.

**If you program:** `mkApp` is an unchecked cast, `mkAppM` a constructor that validates its arguments; an elaborator is a compile-time function whose output the compiler still type-checks.

**If you write proofs:** definitional equality is the closure of the defining equations, such as Peano's `a + 0 = a` and `a + (b + 1) = (a + b) + 1`, under unfolding and substitution: the equality you may use without citing a lemma. `0 + n = n` needs an induction, so it is not definitional.

**Worked example.** `examples/TransElab.lean` declares `trans% h1 h2` for chains of divisibility. It elaborates both proofs and calls `mkAppM ``Nat.dvd_trans #[h1, h2]`; `mkAppM` finds the three implicit numbers in the types of `h1` and `h2`, and `#print` of a theorem proved with it shows `Nat.dvd_trans h1 h2`, no numbers written.

**Real mistakes.** Passing data where a proof belongs. `mkAppM` stops at once, and Lean underlines the `#eval` that ran the program (`demos/MkAppMChecks.lean`):

```text
error: Application type mismatch: The argument
  Nat.zero
has type
  Nat
of sort `Type` but is expected to have type
  ?a
of sort `Prop` in the application
  And.intro Nat.zero
```

Forgetting `whnf`. An elaborator that tests the type of its argument as written misses a conjunction behind a name (`demos/SwapNoWhnf.lean`):

```lean
/--
error: swap%: expected a proof of a conjunction, got a proof of
  Both p q
-/
```

Comparing types with `==` in place of `isDefEq`: `==` compares trees as written, so `Implies p q` and `p → q` differ, though they unfold to the same term.

**Read more.** The [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/) for this course's Lean, on definitional equality and on elaborators, and the core sources at the v4.36.0 tag: [`Lean/Meta/WHNF.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Meta/WHNF.lean), [`Lean/Meta/ExprDefEq.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Meta/ExprDefEq.lean) and [`Lean/Meta/AppBuilder.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Meta/AppBuilder.lean) (`whnf`, `isDefEq`, `mkAppM`). The community book [Metaprogramming in Lean 4](https://leanprover-community.github.io/lean4-metaprogramming-book/) is a secondary tour of the same API (`DECISIONS/open-44-metaprogramming-book.md` records why it is cited).

## 44-03 · A first tactic

A **goal** is a hole in a term that does not exist yet. When a `by` block starts, Lean makes one hole, a **metavariable** (written `?g`, read "hole g"), whose type is the statement and whose **local context** holds the hypotheses in scope. The Infoview prints the two: the context above the line, the hole's type, the target, below it. Lean refers to a hole by its id, an `MVarId`.

A **tactic** is a `TacticM` program that fills holes. `TacticM` keeps the goal list, the ids of the holes still open, main goal first. A tactic's life has three steps: `getMainGoal` returns the main goal's id; `goal.assign e` fills that hole with a term `e`, which may hold new holes made by `mkFreshExprMVar`; `replaceMainGoal [..]` puts the new holes on the list in place of the old one. Around all three, `withMainContext` makes the main goal's local context the one the tactic reads. That context also holds hidden declarations, such as the theorem's own name; a search skips them with `decl.isImplementationDetail`, as core's `assumption` does (`demos/SelfInContext.lean`). When every hole is filled, Lean assembles one term and the kernel checks it against the statement. The source text is never edited.

`assign` checks nothing. So a tactic checks before it fills: `isDefEq (← inferType e) target`, and a `throwError` that says what was expected and what was found. `elab "name" : tactic => …` declares a tactic and its program at once; `syntax` and `elab_rules` declare them in two parts, and several `elab_rules` for one shape are tried newest first, as `macro_rules` are.

**If you program:** a hole is a typed placeholder filled later, like a promise; `assign` is a write without validation, and the kernel is the strict reader at the end.

**If you write proofs:** a hole is an "it remains to show"; `split_and` is "it suffices to prove A and B".

**Worked example.** `examples/GcdDvdTactic.lean` closes `Nat.gcd a b ∣ a`. It checks that the goal is `Dvd.dvd` of four arguments, reads `a` and `b` out of `Nat.gcd a b` with `getArg!`, builds `Nat.gcd_dvd_left a b` with `mkAppM`, compares its type with the goal using `isDefEq`, and only then assigns it. The term it leaves is the one you would write by hand, `fun a b => Nat.gcd_dvd_left a b`. On `Nat.gcd a b ∣ b` it refuses on its own line, with both types in the message.

**Real mistakes.** Assigning without a check. `demos/AssignUnchecked.lean` fills a goal `p` with `True.intro`; the tactic line says nothing, and the kernel refuses the declaration at the theorem's name:

```text
error: (kernel) declaration type mismatch, 'AssignUnchecked.claim' has type
  ∀ (p : Prop), p → True
but it is expected to have type
  ∀ (p : Prop), p → p
```

Forgetting `withMainContext`. `demos/ForgotContext.lean` searches the context the tactic started in, the theorem's header, and misses the hypothesis `intro` added; its own message is then false:

```text
error: hyp: no hypothesis has type
  p
```

Reading a goal and filling nothing leaves it open ("unsolved goals", `demos/GoalListBookkeeping.lean`). And a tactic whose body still holds `sorry` gets no compiled code, so every use fails (`demos/SorryInElab.lean`):

```text
error: Tactic `SorryInElab.tacticNot_yet` has not been implemented
```

**Read more.** The [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/) for this course's Lean: its chapter on tactics and the section on custom tactics. The core sources at the v4.36.0 tag: [`Lean/Elab/Tactic/Basic.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Elab/Tactic/Basic.lean) (`getMainGoal`, `replaceMainGoal`, `withMainContext`) and [`Lean/LocalContext.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/LocalContext.lean) (local declarations, among them the hidden ones `isImplementationDetail` marks). The community book [Metaprogramming in Lean 4](https://leanprover-community.github.io/lean4-metaprogramming-book/) is a secondary tour of the same API (`DECISIONS/open-44-metaprogramming-book.md` records why it is cited).

## 44-04 · Proof by reflection

**The idea.** Some goals are decided by computation once you look at them as data. A proof by reflection has four parts (figure I129). A program, the **reader**, turns the goal into a value of a data type: here a `Formula` built from numbered atoms with `∧` and `→`, plus the list of propositions the atoms stand for. A `Bool` function, the **decider**, computes an answer about that value: `Formula.taut` checks every row of the truth table, and the rows double with each atom. A **soundness theorem**, proved once for every value, says that the answer `true` means the statement holds: `sound env f (h : f.taut env.length = true) : f.eval env`. Finally the **kernel** checks the finished term `sound env f (Eq.refl true)`. To accept it, the kernel computes `f.taut` again and checks that `f.eval env` unfolds to the goal.

So the trusted parts are the kernel, the definitions and the statement of `sound`. The reader needs no trust: a reader with a bug builds a term the kernel refuses. The axioms of a reflective proof are those of `sound`. For propositions, `sound` reads each atom as true or false with `Classical.propDecidable`, so every `decide_prop` proof rests on `Classical.choice`, even for a statement such as `p ∧ q → q ∧ p` that has a proof with no axiom. Over data the cost disappears: the product version of the math Core exercise rests on `propext` only.

**Worked example** (`examples/DecideProp.lean`): the hook, by hand. The formula of `p ∧ q → q ∧ p` is `(0 ∧ 1) → (1 ∧ 0)` with atoms `[p, q]`:

```lean
theorem and_swap_by_hand (p q : Prop) : p ∧ q → q ∧ p :=
  sound [p, q]
    (Formula.imp (Formula.and (Formula.atom 0) (Formula.atom 1))
      (Formula.and (Formula.atom 1) (Formula.atom 0)))
    rfl
```

`sound [p, q] f rfl` has type `f.eval [p, q]`, which unfolds to the statement; `rfl` proves `f.taut [p, q].length = true` because the decider computes `true`. The tactic `decide_prop` builds the same term, with `Eq.refl true` in place of `rfl`, from the goal it reads.

**The real mistakes.**

- A formula that is not a tautology, closed with `rfl` (`demos/ReflectNotTaut.lean`, the formula of `p → q`):

```text
error: Application type mismatch: The argument
  rfl
has type
  ?m.1 = ?m.1
but is expected to have type
  Formula.taut [p, q].length ((Formula.atom 0).imp (Formula.atom 1)) = true
```

The decider computes `false`, and `false = true` is not of the form `x = x`. No fix in the term helps: the statement is false when `p` holds and `q` does not.
- Trusting the tactic's own run of the decider. A tactic that skips it builds the term anyway, and the kernel refuses it (`demos/KernelRunsTaut.lean`):

```lean
/--
error: (kernel) application type mismatch
  sound [p, q] ((Formula.atom 0).imp (Formula.atom 1)) (Eq.refl true)
argument has type
  true = true
but function has type
  Formula.taut [p, q].length ((Formula.atom 0).imp (Formula.atom 1)) = true →
    Formula.eval [p, q] ((Formula.atom 0).imp (Formula.atom 1))
-/
```

- Expecting the tactic to use hypotheses. After `intro h`, `decide_prop` reads only the goal `q ∧ p`, which is false in some row (`demos/ReifyReadings.lean`):

```lean
/--
error: decide_prop: the formula read from this goal (only ∧ and → are taken apart) is false for some truth values of its atoms:
  q ∧ p
atoms: [q, p]
-/
```

- Expecting the reader to take apart more than `∧` and `→`. `∨`, `¬` and a closed `∀` over propositions are atoms, so the true `p → p ∨ q` and the closed hook `∀ p q : Prop, p ∧ q → q ∧ p` are refused (`demos/ReflectAxioms.lean`). The Stretch `44-04-ex3` opens the leading `Prop` binders first (`demos/OpenBinders.lean` shows one step).
- Trusting `inferType` to check a term. It reads a type off the term without checking the arguments, so on `Nat → True → True` the comparison with the goal succeeds while `[Nat, True]` is not a list of propositions. `check proof` refuses it on the tactic's line (`demos/ReflectAxioms.lean`); without it, the kernel refuses the declaration at the theorem's name.

**More from the lesson.** Every function the decider uses is structurally recursive, or built from library functions on lists, so the kernel unfolds it step by step (lesson 07-01); a function defined by well-founded recursion would not reduce reliably under `rfl`. And `sound` is assembled from three lemmas, each in `examples/DecideProp.lean` with its proof: `getD_decide` (the only classical step: each proposition, read as a truth value with `Classical.propDecidable`, agrees with its atom), `eval_iff` (by induction on the formula, the `Bool` reading under those truth values agrees with the statement) and `mem_assignments` (every list of truth values is one of the rows `taut` checks).

**Read more.** The [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/), and [`Lean/ToExpr.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/ToExpr.lean) at the v4.36.0 tag for `ToExpr`. Samuel Boutin, "Using reflection to build efficient and certified decision procedures", TACS 1997, LNCS 1281: an early and influential account of reflection for certified decision procedures in Coq (the `ring` tactic). John Harrison, "Metatheory and reflection in theorem proving: a survey and critique", technical report, 1995, for the longer history. The community book [Metaprogramming in Lean 4](https://leanprover-community.github.io/lean4-metaprogramming-book/) is a secondary tour of the same API (`DECISIONS/open-44-metaprogramming-book.md` records why it is cited). <!-- lint-allow: number reason=publication years and a series number, not counts -->

## 44-05 · Extending automation safely

**The idea.** You can extend Lean's automation in three ways: write a tactic, give `simp` a program (a simproc), or tell `grind` when to use a lemma (a pattern). None of them is trusted. Each only proposes a term or a step; the kernel checks the finished declaration, and the axiom list records what the proof rests on. So a test of an extension must look at both: whether the kernel accepted the theorem, and which axioms it lists.

A **simproc** is a program that `simp` calls on each subterm matching its pattern, such as `double _`. It answers `Simp.Step.continue` (leave the term alone) or `Simp.Step.done` with a new term. If it attaches no proof, the step is a claim that the old and new terms compute to the same value, and nobody checks it until the kernel does. A **grind pattern** (`grind_pattern lemma => term`) names the term whose appearance makes `grind` add an instance of the lemma. It must mention every variable of the lemma; a lemma such as transitivity needs a pattern of two terms. Both kinds of extension, once declared without `local` or `scoped`, act in every later plain `simp` call (`simp only` runs only what it names) or every later `grind` call, in the file and in files that import it.

**Worked example.** `demos/SimprocTerm.lean` prints the term that `simp only [reduceDouble]` built for `double 21 = 42`:

```lean
/--
info: theorem SimprocTerm.double_21 : double 21 = 42 :=
of_eq_true (eq_self 42)
-/
#guard_msgs in
#print double_21
```

The simproc's step is not in the term at all. The kernel accepts a proof of `42 = 42` for `double 21 = 42` because it computes `double 21` to `42` itself.

**Real mistakes.**

1. *A test that cannot see an admitted goal.* `demos/TacticTests.lean` tests `hyp_or_admit` with `#guard_msgs (drop warning) in theorem looks_fine …`, and the test passes although the tactic admitted the goal. Only the axiom list shows it:

```lean
/-- info: 'TacticTests.looks_fine' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms looks_fine
```

2. *A simproc step that does not compute.* `demos/LyingSimproc.lean` claims that `double k` is `2 * k + 1`. `simp` uses the claim; the kernel refuses the theorem, at its name:

```text
error: (kernel) declaration type mismatch, 'LyingSimproc.double_21_lie' has type
  43 = 43
but it is expected to have type
  double 21 = 43
```

3. *A lemma `grind` never uses.* With `size_le` proved but no pattern or attribute, `demos/GrindNoPattern.lean` ends in `` `grind` failed ``, and the facts in its report never mention the lemma. A pattern that leaves out a variable is refused when it is declared (`demos/PatternMissesVariable.lean`):

```lean
/--
error: invalid pattern(s) for `size_le`
  [size #0]
the following theorem parameters cannot be instantiated:
  x : Nat
-/
#guard_msgs in
grind_pattern size_le => size xs
```

**Read more.** The Lean reference manual, `simp` and `grind` (`/doc/reference/4.36.0/`); the documentation of `simproc` in [`Init/Simproc.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Init/Simproc.lean) and of `grind_pattern` in [`Init/Grind/Tactics.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Init/Grind/Tactics.lean), at the v4.36.0 tag. The community book [Metaprogramming in Lean 4](https://leanprover-community.github.io/lean4-metaprogramming-book/) is a secondary tour of the same API (`DECISIONS/open-44-metaprogramming-book.md` records why it is cited).
