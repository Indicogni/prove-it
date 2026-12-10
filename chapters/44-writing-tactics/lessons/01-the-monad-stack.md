---
id: 44-01
title: The monad stack
minutes: 42
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: ["(← e)", "``n", m!, Lean.Expr, Lean.Expr.const, Lean.Expr.app, Lean.Expr.lam, Lean.Expr.forallE, Lean.Expr.isAppOfArity, Lean.Name, Lean.mkConst, Lean.mkApp2, Lean.Meta.MetaM, Lean.Elab.Tactic.TacticM, Lean.getConstInfo, Lean.ConstantInfo.type, Lean.ConstantInfo.value!, Lean.logInfo, Dvd.dvd, Eq]
requires: [02-06]
lens: both
lab: none
figures: [I126, I127]
recall: [02-06-a, 02-06-b, 10-02-b]
skills: [abstraction, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. Two are from {{lesson 02-06}}: what a `do` block over `Option` returns when one step fails, and where `StateM` keeps its state. The third is from {{lesson 10-02}}: what a `Decidable` instance carries. All three return today. Lean's own programs, the ones that read goals and build proofs, are `do` blocks in monads built like `StateM`, and the chapter's hook is about a `Decidable` instance that does not exist.

## COMMIT

A billing service checks hundreds of small facts of one shape; a permissions table, hundreds of another. A tactic that proves a whole family of such facts is a program, and the library tactics you already use, `simp`, `omega` and `grind`, are programs of this kind. This chapter's family is the smallest there is: the swap of a conjunction, which you proved by hand in chapter 05 and which `grind` proves in one line (`demos/GrindHook.lean`). The point is not the swap; it is to see how such a program works, so that you can write one.

The chapter opens with two runs of `decide` (`demos/DecideHook.lean`). The first succeeds:

```lean
/-- Swapping the sides of a Boolean "and", for all four pairs of values. -/
theorem band_swap : ∀ p q : Bool, (p && q) = (q && p) := by
  decide
```

The second asks the same question about propositions, `∀ p q : Prop, p ∧ q → q ∧ p`, and `decide` refuses it.

```commit
id: a
kind: choice
prompt: `decide` proves `∀ p q : Bool, (p && q) = (q && p)` but refuses `∀ p q : Prop, p ∧ q → q ∧ p`. Why the difference?
choice: w | `decide` must run a program that computes `true` or `false`. One exists for pairs of Booleans; for propositions Lean has none it can run. | correct
choice: x | The statement about propositions is false for some of them, so `decide` finds a counterexample and stops. | misc=decide-lists-props
choice: y | Each proposition could be anything, so there are too many cases, and `decide` stops after a fixed number of tries. | misc=decide-lists-props
feedback: w | Right. The reveal shows the messages, which name the missing program, a `Decidable` instance, and what happens when Lean is handed one it cannot run.
feedback: x | `decide` never searches propositions for a counterexample; it can only run a program that computes `true` or `false` ({{lesson 10-02}}). And this statement is true: {{lesson 05-01}} proved `p ∧ q → q ∧ p` for every `p` and `q`. The message names a missing instance, not a false case.
feedback: y | `decide` never counts cases and gives up. It needs a `Decidable` instance, a program that computes the answer ({{lesson 10-02}}), and Lean looks for one by the type of the variables, not by their number. The reveal shows the message: it names `Decidable`, not a limit.
```

`decide` failed because it needs a program it can run. Tactics are programs too, and {{lesson 02-06}} ran programs in the editor with `#eval`. The programs that read goals run in a monad called `TacticM` (read "tactic M"), which holds the list of goals still open.

```commit
id: b
kind: choice
prompt: In a file, outside any proof, `#eval` is asked to run a `TacticM` program that reads the main goal and prints it. What happens?
choice: w | It runs, and prints the goal of the last theorem proved above it in the file. | misc=eval-runs-any-monad
choice: x | It runs, and prints the goal as text, read from the source file. | misc=goal-is-text
choice: y | Lean refuses to run it: outside a proof there is no list of goals to read. | correct
feedback: w | A finished proof leaves no goals behind; its goal list existed only while the proof was being built. A `TacticM` program needs a goal list handed to it, and `#eval` has none to hand over. The reveal shows what `#eval` says.
feedback: x | A tactic never sees your source text: the parser turned the text into a syntax tree, and the elaborator turned that tree into a term ({{lesson 43-01}}). And outside a proof there is no goal to print at all. The reveal shows the message.
feedback: y | Right. LAB runs it, and REASON reads the message line by line.
```

## LAB

**What you're looking at:** three files of Lean's own programs at work, in your editor. The first shows `decide` refusing the swap twice; the second asks `#eval` to run a tactic; the third asks Lean for the value behind the hook's statement and prints it three ways.

**1.** Open `chapters/44-writing-tactics/demos/DecideHook.lean` and put the cursor on each `decide`.

:::reveal a
Deciding needs a program that runs, and for propositions Lean has none it can run. Here are both refusals, each pinned under `#guard_msgs`:

```lean
/--
error: failed to synthesize
  Decidable (∀ (p q : Prop), p ∧ q → q ∧ p)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
example : ∀ p q : Prop, p ∧ q → q ∧ p := by
  decide

/--
error: Expected type must not contain free variables
  p ∧ q → q ∧ p

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
example (p q : Prop) : p ∧ q → q ∧ p := by
  decide
```

The first form is closed: no variable is free, and Lean looks for a `Decidable` instance of the whole statement, a program that computes `true` or `false` for it ({{lesson 10-02}}). Without the classical instance in scope, the search finds none. `Classical.propDecidable` is an instance for every proposition, built from the axiom of choice ({{lesson 05-06}}); `open Classical` puts it in scope, and then the search finds it, but `decide` cannot compute with it (the third run in `demos/DecideHook.lean`):

```lean
-- With `Classical` open, instance search finds `Classical.propDecidable`. Can `decide` run it?
/--
error: Tactic `decide` failed to reduce
  @decide (∀ (p q : Prop), p ∧ q → q ∧ p) (propDecidable (∀ (p q : Prop), p ∧ q → q ∧ p))
to `true` or `false`.

After unfolding the instance `propDecidable`, reduction got stuck at
  choice ⋯

Hint: Reduction got stuck on `choice`, which indicates that a `Decidable` instance is defined using classical reasoning, proving an instance exists rather than giving a concrete construction. The `decide` tactic works by evaluating a decision procedure via reduction, and it cannot make progress with such instances. This can occur due to the `open scoped Classical` command, which enables the instance `propDecidable`.
-/
#guard_msgs in
open Classical in
example : ∀ p q : Prop, p ∧ q → q ∧ p := by
  decide
```

"Stuck at `choice`": the instance is defined by an axiom, not by a computation, so there is nothing to run. {{lesson 44-04}} uses it on purpose, where nothing has to run. The second form takes `p` and `q` as parameters, so the goal has free variables, and `decide` refuses before it looks for an instance: {{lesson 10-02}} drew its territory as closed statements only. For `Bool`, the instance runs all four pairs.
:::

:::deeper Why no program decides every proposition
Suppose a program took any proposition and computed whether it holds. Goldbach's conjecture, "every even number greater than 2 is the sum of two primes", has been neither proved nor refuted; such a program would settle it by running. Church and Turing proved that none exists, independently and in 1936, already for the statements of first-order logic: Alonzo Church in "A note on the Entscheidungsproblem" (*Journal of Symbolic Logic* 1(1), [doi:10.2307/2269326](https://doi.org/10.2307/2269326)), which builds on his "An unsolvable problem of elementary number theory" (*American Journal of Mathematics*, [doi:10.2307/2371045](https://doi.org/10.2307/2371045)), and Alan Turing in "On computable numbers, with an application to the Entscheidungsproblem" (*Proceedings of the London Mathematical Society*, [doi:10.1112/plms/s2-42.1.230](https://doi.org/10.1112/plms/s2-42.1.230)). So `Decidable` instances that compute exist only for particular families, such as statements about `Bool` or bounded numbers ({{lesson 10-02}}); for the rest, `Classical.propDecidable` asserts that an answer exists without computing it ({{lesson 05-06}}). <!-- lint-allow: number reason=a publication year, not a count -->
:::

**2.** Open `chapters/44-writing-tactics/demos/EvalTacticM.lean` and put the cursor on the `#eval`.

:::reveal b
Lean refuses before anything runs: `#eval` finds no way to run a `TacticM` program, because nothing outside a proof can supply its list of goals. REASON, "What `#eval` cannot run", reads the message line by line.
:::

**3.** Now open `chapters/44-writing-tactics/demos/GoalAsData.lean`. It defines `swapGoal`, the hook's statement written as `∀ (p q : Prop) (h : p ∧ q), q ∧ p`, so that a program can fetch it by name. Then it prints the value behind it: as Lean displays it, constructor by constructor, and as a tree with one node per line. Before each `#eval`, predict what it prints; then put the cursor on it and read the Infoview. The comment above each `#guard_msgs` holds the same text, so cover it while you predict.

:::fold Write something before opening: predict the tree that `showTree` prints for `swapGoal`
```lean src=chapters/44-writing-tactics/demos/GoalAsData.lean lines=80-96
```

Count the `app` nodes, and find where each `∧` went. Each `∧` became an `app` node whose function part is another `app` node holding `const And`: `And` applied to one argument, then the result applied to the second. A tactic tests that shape. The symbol `∧` is nowhere in the value; the Infoview printed it.
:::

Last, check the file from the terminal:

```sh
./prove check chapters/44-writing-tactics/demos/GoalAsData.lean
```

:::expected 44-writing-tactics/demos/GoalAsData

The last line is advice for graded work: a file that imports `Lean` can run programs of its own while Lean reads it, so the course's graded items allow it only where an exercise teaches metaprogramming. Every file in this chapter imports `Lean` on purpose, so you will see the line under every demo; it is not a fault in the file.

## REASON

### A goal is a value

A tactic never reads text, neither your source nor what the Infoview prints. The printout comes last. Every Lean program that handles terms, the elaborator and every tactic included, works on a value of type `Expr` (read "expression"), Lean's data type for terms. Like the `Expr` of {{lesson 02-02}} (on the math fast lane, {{lesson 02-00}}), it is an inductive type: a tree whose nodes are its constructors. `#print` lists them (`demos/GoalAsData.lean`):

```lean
-- The ways to build an `Expr`.
/--
info: inductive Lean.Expr : Type
number of parameters: 0
constructors:
Lean.Expr.bvar : Nat → Expr
Lean.Expr.fvar : FVarId → Expr
Lean.Expr.mvar : MVarId → Expr
Lean.Expr.sort : Level → Expr
Lean.Expr.const : Name → List Level → Expr
Lean.Expr.app : Expr → Expr → Expr
Lean.Expr.lam : Name → Expr → Expr → BinderInfo → Expr
Lean.Expr.forallE : Name → Expr → Expr → BinderInfo → Expr
Lean.Expr.letE : Name → Expr → Expr → Expr → Bool → Expr
Lean.Expr.lit : Literal → Expr
Lean.Expr.mdata : MData → Expr → Expr
Lean.Expr.proj : Name → Nat → Expr → Expr
-/
#guard_msgs in
#print Lean.Expr
```

This lesson's exercises write four of them:

| Constructor | Plain reading |
|---|---|
| `const` | a named constant, such as `And` |
| `app` | a function applied to one argument |
| `lam` | `fun x => …` |
| `forallE` | `∀ x, …`, and also `→` |

The printouts below show two more, which you read and do not write: `bvar`, a variable bound by a `∀` or a `fun` inside the term, stored as a number ("A bound variable is a number", below), and `sort`, which is `Prop` or `Type`.

Two functions build such trees by hand: `mkConst n` is the leaf `const n`, a named constant; `mkApp2 f a b` is `app (app f a) b`, `f` applied to `a` and then to `b`. `demos/GoalAsData.lean` builds `True ∧ False` with them and prints it (the `#eval` line is read word by word below):

```lean
-- A value built by hand from constructors: is it a statement Lean can display?
/-- info: True ∧ False -/
#guard_msgs in
#eval show MetaM Unit from do
  let e := mkApp2 (mkConst ``And) (mkConst ``True) (mkConst ``False)
  logInfo m!"{e}"
```

A `Name`, such as `And` or `Nat.dvd_trans`, is a value too. `mvar`, a hole still to be filled (a metavariable, read `?m`), is {{lesson 44-03}}'s subject; the deeper fold at the end has the rest.

### The hook's statement as a tree

:::figure I127 caption="What you're looking at: the hook's statement as Lean stores it. Three binders down the left; each ∧ is two app nodes over const And; each bvar points back to the binder it counts to, from the nearest at 0." misread="the goal is text"

The raw form names every constructor and keeps the binder names (`demos/GoalAsData.lean`):

```lean src=chapters/44-writing-tactics/demos/GoalAsData.lean lines=49-63
```

Three things to read in it.

**Application takes one argument at a time.** `p ∧ q` is notation for `And p q`, which is `(And p) q`: `And` applied to `p` gives a function, applied in turn to `q`. Two `app` nodes, as in {{lesson 01-03}} (or {{lesson 01-00}}): a function of two arguments returns a function.

**`→` is a `forallE` whose body never mentions its variable.** The third binder, `h : p ∧ q`, has a body that never refers to `h`, and Lean prints such a `∀` as an arrow. The raw form still shows the name `h`.

**A bound variable is a number.** Inside the term there are no names `p` and `q`, only `bvar 1` and `bvar 2`. The number counts binders outward from where the variable occurs, the nearest at 0. It is called a **de Bruijn index**, after the mathematician Nicolaas de Bruijn, who introduced it in his work on the Automath proof checker. The body `q ∧ p` sits under `h`, then `q`, then `p`: `bvar 1` is `q` and `bvar 2` is `p`. The type of `h` sits under `q`, then `p`: there `bvar 0` is `q` and `bvar 1` is `p`. One number, two variables, depending on where it occurs.

:::fold Write something before opening: why store numbers instead of names?
Because then renaming a bound variable changes nothing. `∀ x, P x` and `∀ y, P y` are the same value: a `forallE` whose body is `P` applied to `bvar 0`. Equality of terms becomes equality of trees, with no rule about renaming, and replacing a bound variable by a term can never capture a variable of the same name by accident. The names stay in `forallE` and `lam` nodes only as hints for printing.
:::

:::familiar math
This is the convention you use already: in `∑ i, a i` and `∑ j, a j` the index is a dummy, and the two sums are equal by reading, not by a lemma. Logic books call terms that differ only in bound names α-equivalent (α read "alpha"). De Bruijn indices make α-equivalent terms identical.
:::

### Functions on `Expr` are ordinary recursion

Since a goal is a tree, a program that inspects goals is a recursive function on trees, like `size` in {{lesson 02-03}} (or {{lesson 02-00}}). This one counts `∧`s (`demos/GoalAsData.lean`):

```lean
/-- How many `∧` does a value hold? A function on `Expr` written by recursion, like any other. -/
def countAnds : Expr → Nat
  | Expr.app f a => (if f.isAppOfArity ``And 1 then 1 else 0) + countAnds f + countAnds a
  | Expr.forallE _ t b _ => countAnds t + countAnds b
  | _ => 0
```

One row per kind of node. At an `app`, add 1 if the function part is `And` applied to exactly one argument, which is what `isAppOfArity ``And 1` asks; then count in both parts. At a `forallE`, count in the binder type and the body. Anything else counts 0. Every recursive call is on a piece of the tree, so the recursion is structural and Lean accepts it. Your exercises spell the same thing with the argument named, `def countConsts (e : Expr) : Nat :=`, and the rows under `match e with`.

:::two-handed code name="the swap tree"
Trace `countAnds` on `swapGoal`. The three `forallE` nodes pass the count down. Each `∧` meets the test twice: at its top `app`, whose function part `And p` has received one argument (count 1), and one level down, where the function part `const And` has received none (count 0). The arity is the number of arguments already received. The pinned result:

```lean
-- The count for the hook's statement.
/-- info: 2 -/
#guard_msgs in
#eval show MetaM Unit from do
  let info ← getConstInfo ``swapGoal
  logInfo m!"{countAnds info.value!}"
```

One `∧` in the hypothesis, one in the conclusion.
:::

:::two-handed math name="the divisibility tree"
The transitivity of divisibility, {{name Nat.dvd_trans}}, as its tree (`demos/DvdAsData.lean`; `∣` is read "divides", typed `\mid`):

```lean src=chapters/44-writing-tactics/demos/DvdAsData.lean lines=84-120
```

Two surprises. `a ∣ b` is `Dvd.dvd` applied to four arguments: the type `Nat`, the instance `Nat.instDvd` that says what divisibility on `Nat` means ({{lesson 02-05}}), then `a` and `b`. The elaborator filled in the first two, so a program that looks for divisibility hypotheses must test for all four. And the implicit binders `{a b c : Nat}` are `forallE` nodes like any other; only a flag in the raw form, `Lean.BinderInfo.implicit`, says that Lean fills them in ({{lesson 01-04}}, or {{lesson 01-00}}).
:::

### Programs need context: the monad stack

`countAnds` needs only its argument. Most of Lean's programs need more: looking up `swapGoal` needs every declaration so far, and adding a hypothesis to a proof needs the ones already there. {{lesson 02-06}} carried such things in a monad: `StateT Nat (Except String)` passes a count from step to step and can stop with an error, and `do` hides the plumbing. Lean's own programs run in a stack of monads, each built on the layer under it. This chapter writes programs for two of them, `MetaM` (read "meta M") and `TacticM`:

:::figure I126 caption="What you're looking at: the monads as layers, each built on the one under it. This chapter writes MetaM and TacticM programs; #eval supplies every layer below TacticM, which needs a proof's goal list." misread="all monads are the same"

| Monad | Holds |
|---|---|
| `MetaM` | the environment (every declaration so far) and the options, from the layer under it; and its own additions, the local context (the variables in scope) and the holes, with what fills them |
| `TacticM` | everything `MetaM` holds, and the list of goals, each a hole (`demos/TacticState.lean` prints this state) |

Two more layers appear in the figure, one under `MetaM` and one between `MetaM` and `TacticM`. This chapter's exercises never name them; the deeper fold "The whole stack" does, and shows how each layer is built.

**Lifting.** A program written for a lower layer runs unchanged in a higher one, because the higher layer holds everything the lower one needs. The conversion is called a **lift**, and Lean inserts it by itself. {{lesson 44-03}}'s tactics (`examples/SplitAndHyp.lean`) run in `TacticM` and call `MetaM` functions as they are; the deeper fold runs a lift with `#eval`. The next section reads `getConstInfo`, `logInfo` and `m!` word by word.

:::deeper The whole stack
`CoreM` holds the environment, the options, fresh names and the messages; `MetaM` is built on it; `TermElabM` adds the elaborator's to-do list, the holes it put off filling, such as a `by` block to run at the end; `TacticM` is built on that. Each layer is built from two pieces:

- `ReaderT ρ m` (`ρ` read "rho") adds a **context** that every step can read and none can change. A value of type `ReaderT ρ m α` is a function `ρ → m α`: hand it the context, and you get a program of the layer below.
- `StateRefT' ω σ m` adds a **state** of type `σ`, as `StateT` does, kept in a box that the program can overwrite, which is faster than passing a new copy from step to step. Ignore `ω` (read "omega"): Lean fills it with `IO.RealWorld`, a marker type that ties the box to `IO` and carries no data.
- The bottom layer, `EIO ε`, is `IO` that can fail with an error of type `ε`. `IO` is the monad of programs that act outside Lean, on files or the terminal ({{lesson 09-06}}, if your path took it); `Exception` is Lean's own error type.

Now the four monads as `#print` shows them (`demos/MonadStack.lean`):

```lean
/--
info: @[reducible] def Lean.Core.CoreM : Type → Type :=
ReaderT Core.Context (StateRefT' IO.RealWorld Core.State (EIO Exception))
-/
#guard_msgs in
#print Lean.Core.CoreM

/--
info: @[reducible] def Lean.Meta.MetaM : Type → Type :=
ReaderT Meta.Context (StateRefT' IO.RealWorld Meta.State CoreM)
-/
#guard_msgs in
#print Lean.Meta.MetaM

/--
info: @[reducible] def Lean.Elab.Term.TermElabM : Type → Type :=
ReaderT Term.Context (StateRefT' IO.RealWorld Term.State MetaM)
-/
#guard_msgs in
#print Lean.Elab.Term.TermElabM

/--
info: @[reducible] def Lean.Elab.Tactic.TacticM : Type → Type :=
ReaderT Tactic.Context (StateRefT' IO.RealWorld Tactic.State TermElabM)
-/
#guard_msgs in
#print Lean.Elab.Tactic.TacticM
```

Read the last argument of each: `CoreM` is built on `EIO Exception`, `MetaM` on `CoreM`, `TermElabM` on `MetaM`, `TacticM` on `TermElabM`. Each adds a context (its `Context`) and a state (its `State`).

A lift you can run: `demos/MonadStack.lean` writes a `CoreM` program and calls it from a `MetaM` program, and nothing in the `MetaM` program converts it.

```lean
/-- A `CoreM` program: the statement of a declaration, read from the environment. -/
def statementOf (n : Name) : CoreM Expr := do
  return (← getConstInfo n).type

-- The `CoreM` program called inside a `MetaM` program: Lean lifts it one layer up.
/-- info: ∀ {a b c : Nat}, a ∣ b → b ∣ c → a ∣ c -/
#guard_msgs in
#eval show MetaM Unit from do
  logInfo m!"{← statementOf ``Nat.dvd_trans}"
```
:::

:::from-math
For readers who know category theory; nothing later depends on this box. A lawful `Monad` (Lean states the laws separately, as the class `LawfulMonad`) is a monad in the sense of category theory, on the category of types and functions: a functor `m` with unit `pure : α → m α` and multiplication `m (m α) → m α`, which is `bind` applied to the identity. A `do` block writes `bind` as `←`, and composes arrows `α → m β` in the Kleisli category. `ReaderT` and `StateRefT'` (the deeper fold above) are monad transformers: each builds a new monad from an old one, and the lift is a monad morphism from the old monad into the new one. `ReaderT ρ m α` is `ρ → m α`, a program indexed by the context: currying, read as a type former.
:::

### Running `MetaM` with `#eval`

`#eval` runs a `MetaM` program for you in the editor:

```lean
-- The statement as Lean displays it.
/-- info: ∀ (p q : Prop), p ∧ q → q ∧ p -/
#guard_msgs in
#eval show MetaM Unit from do
  let info ← getConstInfo ``swapGoal
  logInfo m!"{info.value!}"
```

Word by word. `show MetaM Unit from do …` fixes the monad ({{lesson 04-05}}'s `show … from`). `getConstInfo` returns what the environment knows about a declaration: its `type` and, for a definition, its `value!`, the body (the `!` means: fail if there is none). `logInfo` prints a message in the Infoview; `m!"…"` (read "message") builds one, with each `{…}` replaced by its value. `(← e)` (read "the result of running `e`, right here") saves the `let`: `demos/DvdAsData.lean` writes `logInfo m!"{(← getConstInfo ``Nat.dvd_trans).type}"`.

The functions of this lesson, with the marks of their types shortened (`m` is any monad that has what the function needs):

| Name | Plain reading | Type, shortened |
|---|---|---|
| `getConstInfo n` | what the environment knows about the declaration `n` | `Name → m ConstantInfo` |
| `info.type`, `info.value!` | its statement; for a definition, its body | `ConstantInfo → Expr` |
| `logInfo msg` | print `msg` in the Infoview | `MessageData → m Unit` |
| `mkConst n` | the leaf `const n` | `Name → Expr` |
| `mkApp2 f a b` | `f` applied to `a`, then to `b` | `Expr → Expr → Expr → Expr` |
| `e.isAppOfArity n k` | is `e` the constant `n` applied to exactly `k` arguments? | `Expr → Name → Nat → Bool` |

Read ``` ``swapGoal ``` as "the name `swapGoal`, checked to exist". With one backtick, `` `swapGoal `` is any name, unchecked. `demos/CheckedNames.lean` makes one typo both ways:

```lean
-- One backtick: a name, any name. Lean accepts this definition.
/-- The type of the declaration called `Nat.dvd_tran`, looked up when the program runs. -/
def lookUp : MetaM Expr := do
  return (← getConstInfo `Nat.dvd_tran).type

-- Running it.
/-- error: Unknown constant `Nat.dvd_tran` -/
#guard_msgs in
#eval show MetaM Unit from do
  logInfo m!"{← lookUp}"

-- Two backticks: the same typo, in a program that nothing runs.
/-- error: Unknown constant `Nat.dvd_tran` -/
#guard_msgs in
example : MetaM Expr := do
  return (← getConstInfo ``Nat.dvd_tran).type
```

The one-backtick typo surfaces only when the program runs; the two-backtick typo is refused while Lean reads the file.

### What `#eval` cannot run

`#eval` builds the contexts of every layer below `TacticM` from the file: the environment so far, an empty local context, no holes. Ask it for `TacticM` (`demos/EvalTacticM.lean`):

:::read-the-error 44-writing-tactics/demos/EvalTacticM
- Lean underlines the `#eval` on line {{fact 44-writing-tactics/demos/EvalTacticM first_error_line}}, the whole command, not `getMainGoal`: nothing in the program ran.
- `#eval` runs a program by converting it to a monad it knows how to run: `IO`, or `Command.CommandElabM`, the monad of Lean's commands. `MonadEval` is the class of those conversions; "unable to synthesize" means no instance was found, as no `Decidable` instance was found in the hook.
- The cause: `TacticM` needs a list of goals, and outside a proof there is none. `MetaM` needs only contexts `#eval` can build, and so does the layer between them ({{lesson 44-02}} runs an elaborator's program under `#eval`).
- The fix: run tactic code where goals exist, inside a proof, after `by`. {{lesson 44-03}} declares a tactic for that. The output's last line is the `import Lean` advice from LAB.
:::

If you expected `#eval` to run any of Lean's programs, a tactic included: each layer's context has to come from somewhere, and only a proof supplies the goal list.

### Why this lesson's exercises are pure functions

Your editor runs `MetaM` programs under `#eval`; the course's checker does not, because such a program can reach `IO`. So today's exercises are pure functions on `Expr`, like `countAnds`, tested by hidden theorems proved by `decide`, which the kernel checks by running your function on trees built with `mkConst` and `mkApp2`, as `GoalAsData` builds `True ∧ False`.

:::deeper The constructors this lesson skipped, and what every node carries
`fvar` is a variable of the local context, such as a hypothesis the Infoview lists: a tactic that opens a binder puts one there ({{lesson 44-02}}). `sort` is `Sort u` for a universe level `u`: `Prop` is `Sort 0` and `Type` is `Sort 1`, which is why the raw form prints `Prop` as `Lean.Expr.sort (Lean.Level.zero)`; {{lesson 44-04}} writes it so. `letE` is `let x := v; b`, with the name, the type, the value, the body, and a flag that marks a `have`, whose body may use the type of `x` but not its value. `lit` is a raw literal: a natural number or a string, as stored. `mdata` wraps a term with annotations for the elaborator and the printer, which every other program should look through. `proj` is a projection, such as `.1` of a pair, by the structure's name and the field's position.

`const` holds a list of universe levels besides the name: `Dvd.dvd` in the raw form of `demos/DvdAsData.lean` carries `[Lean.Level.zero]`, because `Dvd.dvd` works for a type in any universe and `Nat` lives in the lowest. {{lesson 41-01}} covers universes.

Every node also carries a small record computed when the node is built, so that questions about a term need not walk the whole tree (`demos/ExprCache.lean`):

```lean
-- The record each node carries.
/--
info: def Lean.Expr.Data : Type :=
UInt64
-/
#guard_msgs in
#print Lean.Expr.Data
```

The 64 bits pack a hash, used to compare and share terms, flags such as "contains a hole", and the loose bound variable range: how many enclosing binders the term needs before none of its `bvar`s dangles. The body of the hook's statement, cut out on its own, needs three:

```lean
-- The body of the hook's statement on its own: `And (bvar 1) (bvar 2)`.
/-- info: 3 -/
#guard_msgs in
#eval (mkApp2 (mkConst ``And) (Expr.bvar 1) (Expr.bvar 2)).looseBVarRange
```

A term whose range is 0 is closed: every `bvar` in it points at a binder inside it.
<!-- lint-allow: number reason=the bit width of UInt64, a fixed property of the type -->
:::

## IN YOUR EDITOR

Open `chapters/44-writing-tactics/demos/GoalAsData.lean` and put the cursor on the `#eval` under the comment `-- The tree.`. There is no proof here, so there is no goal state: the Infoview's messages panel shows what `logInfo` printed, the tree you predicted in LAB. Move the cursor to the `#eval` under `-- The count for the hook's statement.` and compare its number with your trace of the swap tree.

Then check this lesson's exercises from the repository root:

```sh
./prove check 44-01
```

Each item reports "starter state" until you fill it. The Warm-up, for example:

:::expected 44-writing-tactics/exercises/01-ex1-count-the-constants/CountConsts

## PRACTICE

**Warm-up** (`44-01-ex1`, about 5 minutes): `countConsts`, the number of constant leaves in a tree, written in the way `countAnds` is.

**Core, code** (`44-01-ex2`, about 8 minutes): `hypCount`, the number of binders in front of a statement's conclusion. Before you write it, count them for the hook by hand: how many binders, when the hook has one hypothesis?

**Core, math** (`44-01-ex2m`, about 8 minutes): `dvdHyps`, how many of those binders are divisibility hypotheses. Read the arity of `Dvd.dvd` off the divisibility tree.

Do either Core variant; both count. Test your function in the editor with `#eval`, as `GoalAsData.lean` does, then remove the test lines before you check: the checker accepts changes inside the GAPs only.

**Read the proof state** (`44-01-st`, off the clock): the tree of another divisibility fact, read node by node. Which constant is at the root of its conclusion, and which variable is each `bvar`?

:::exercises

## EXPLAIN IT

Open `chapters/44-writing-tactics/NOTES.md` (run `./prove notes 44` first if it does not exist yet) and answer the three prompts under 44-01, about the function you wrote for the Core exercise (`hypCount` or `dvdHyps`), or about `countAnds`:

- **What this code computes, in my own words:** say it in terms of the tree, and then in terms of the statement a reader sees.
- **On which inputs it might surprise me:** think of a statement whose meaning and whose tree disagree, for example a conjunction or a divisibility hidden behind a definition's name, as `def Both (p q : Prop) : Prop := p ∧ q` hides one.
- **What a test of it can and cannot tell me:** the hidden checks ran your function on a handful of trees. What do they leave unchecked?

Compare your answers with "44-01 check your explanation" in `chapters/44-writing-tactics/HINTS.md`.

## CARDS

```card
id: 44-01-a
q: Why can `decide` prove a claim about every pair of Booleans but not about every pair of propositions?
a: `decide` needs a `Decidable` instance it can run to `true` or `false`. For Booleans one exists and checks the four pairs. For propositions, instance search finds none; with `open Classical` it finds `Classical.propDecidable`, which is defined from an axiom, so `decide` gets stuck at `choice`. No algorithm decides every proposition (Church and Turing, 1936).
```

```card
id: 44-01-b
q: What does a `MetaM` program have to work with, what does `TacticM` add, and which of the two can `#eval` run outside a proof?
a: `MetaM`: the environment (every declaration so far), the local context and the holes. `TacticM` adds the list of goals. `#eval` runs `MetaM`; only a proof supplies a goal list, so it cannot run `TacticM`.
```
