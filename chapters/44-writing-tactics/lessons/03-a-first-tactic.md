---
id: 44-03
title: A first tactic
minutes: 43
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [elab_rules, Lean.MVarId, Lean.Elab.Tactic.getMainGoal, Lean.MVarId.getType, Lean.MVarId.assign, Lean.Elab.Tactic.replaceMainGoal, Lean.Elab.Tactic.withMainContext, Lean.Meta.mkFreshExprMVar, Lean.Expr.mvarId!, Lean.LocalContext.findDeclM?, Lean.LocalDecl.type, Lean.LocalDecl.toExpr, Lean.mkArrow, Lean.LocalDecl.isImplementationDetail, "`n", Lean.MonadLCtx.getLCtx, Unit, Iff]
requires: []
lens: both
lab: proof-theater
lab_model: 44-writing-tactics/examples/SplitAndHyp
figures: [I128, I4403]
recall: [44-02-a, 44-01-b, 12-05-a]
skills: [abstraction, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `isDefEq` checks ({{lesson 44-02}}), what `MetaM` holds and what `TacticM` adds ({{lesson 44-01}}), and the rungs of the trust ladder ({{lesson 12-05}}). The first is the check every tactic here makes before it fills a goal; the second names `TacticM`, which holds the goal list; the last says who checks what a tactic builds.

## COMMIT

In {{lesson 44-02}} an elaborator built a term and returned it. A tactic works on the goal instead, with three calls: `getMainGoal` returns the main goal, the first in the list; `goal.assign e` fills it with the term `e`, a plain write into Lean's table of goals; `replaceMainGoal []` says no new goals are left. Keep {{lesson 12-05}}'s trust ladder in mind. This tactic fills any goal with `True.intro`, the proof of `True` (`demos/AssignUnchecked.lean`):

```lean
/-- Fill the main goal with `True.intro`, whatever the goal is. -/
elab "close_with_trivial" : tactic => do
  let goal ← getMainGoal
  goal.assign (mkConst ``True.intro)
  replaceMainGoal []

theorem claim (p : Prop) (hp : p) : p := by
  close_with_trivial
```

```commit
id: a
kind: choice
prompt: This tactic fills the goal `p` with `True.intro`, the proof of `True`. What does Lean report, and where?
choice: x | An error on the tactic line: `assign` refuses a term whose type is not the goal. | misc=assign-checks
choice: y | An error from the kernel, at the theorem's name: the finished proof has the wrong type. | correct
choice: z | Nothing: the tactic said the goal is done, so Lean accepts the theorem as proved. | misc=tactic-decides
feedback: x | `mkAppM` checked its arguments in {{lesson 44-02}}, so it is natural to expect the same of `assign`. It does no such check: it writes the term down. The reveal shows who finds the mistake, and how far from the tactic.
feedback: y | Right. `assign` records the term without looking at its type. The kernel checks the finished declaration, so its error sits on the declaration, not on the line that caused it.
feedback: z | A tactic does not decide that a proof is right. It hands a term to Lean, and Lean sends the finished term to the kernel, which checks it against the statement like any other proof ({{lesson 12-05}}).
```

A second tactic searches for a proof. `hyp` (`demos/ForgotContext.lean`) asks for the local context with `getLCtx`, looks there for a hypothesis whose type is the goal, and fills the goal with it; if it finds none, it stops with its own message, "no hypothesis has type …". The proof calls it right after `intro hp _hq`:

```lean
theorem keep_first (p q : Prop) : p → q → p := by
  intro hp _hq
  hyp
```

```commit
id: b
kind: choice
prompt: Before `hyp` runs, the Infoview lists `hp : p` above the goal `p`. What happens when `hyp` runs?
choice: x | It finds `hp`, the hypothesis the Infoview lists, and closes the goal. | misc=tactic-sees-infoview
choice: z | Lean refuses to run it: a tactic that reads hypotheses must first switch to the goal's context, and Lean checks that it does. | misc=tactic-must-call-replace
choice: y | It stops on its own line: in the context it searched, no hypothesis has type `p`. | correct
feedback: x | The Infoview shows the context of the main goal, the one `intro` made. A tactic runs in the context it was started in, and searches that one. The reveal shows what `hyp` found.
feedback: y | Right. The tactic searched the context it was started in, the theorem header's, which holds `p` and `q` only. Its message, true of that context, is false of the goal. REASON reads it.
feedback: z | Lean has no rule about which calls a tactic makes: it runs the program and looks at what the program did. This one searched a context and reported what it found. The reveal shows the message.
```

## LAB

:::lab proof-theater model=44-writing-tactics/examples/SplitAndHyp caption="What you're looking at: pair_swap from examples/SplitAndHyp.lean, three steps, each a tactic written in this lesson, and the goal list before and after each."
Before each step, say how many goals will be open after it, what each is called, and which hypothesis will close it. REASON takes `split_and` and `hyp` apart; here you watch only the goal list.
:::

:::fold Write something before opening: how many goals after `split_and`, and what are they called?
`split_and` leaves {{fact 44-writing-tactics/examples/SplitAndHyp#s1 goals_after}} goals, named `left` and `right` in the Infoview: the tactic chose those names. Each `hyp` then closes the main goal and leaves the other one alone.
:::

Then check the file of commit a and find the line Lean underlines:

```sh
./prove check chapters/44-writing-tactics/demos/AssignUnchecked.lean
```

Last, open `chapters/44-writing-tactics/demos/ForgotContext.lean`, the file of commit b, and put the cursor on `hyp`.

:::reveal a
The kernel, at the theorem's name. The check of the file:

{{output 44-writing-tactics/demos/AssignUnchecked}}

Lean underlines line {{fact 44-writing-tactics/demos/AssignUnchecked first_error_line}}, `theorem claim …`, not the tactic. "(kernel)" says who refused: the kernel, which checks finished declarations. It found a proof of `∀ (p : Prop), p → True`, since `True.intro` sits where a proof of `p` should be, against the statement `∀ (p : Prop), p → p`. The tactic line raised nothing: `assign` checked nothing. (The last line is the `import Lean` advice of {{lesson 44-01}}.) The kernel refuses `claim`; Lean keeps the name as an axiom so the rest of the file can be checked, and every theorem that uses it shows that axiom in `#print axioms`: the demo pins it with `#print axioms claim_again`, under `#guard_msgs`, for a theorem built on `claim` ({{lesson 41-05}}).

Two more tactics in `demos/GoalListBookkeeping.lean` each skip a step. `look_only` reads the goal and fills nothing, so the goal is still open at the end; `split_forget` fills `True ∧ True` with `And.intro ?left ?right` but never puts the two new holes on the goal list, so the next tactic finds nothing to do:

```lean
/--
error: unsolved goals
⊢ True
-/
#guard_msgs in
example : True := by
  look_only
```

```lean
-- The two new holes of `split_forget`: can a later tactic reach them?
/-- error: No goals to be solved -/
#guard_msgs in
example : True ∧ True := by
  split_forget
  exact True.intro
```

A filled goal leaves the list by itself, so `replaceMainGoal []` after an `assign` is bookkeeping; for new holes it is the only way onto the list.
:::

:::reveal b
It stops on its own line, with its own message: "no hypothesis has type `p`", although the Infoview shows `hp : p`. The tactic searched the context it was started in. REASON, "When the tactic's message is wrong", reads the message line by line.
:::

## REASON

### A goal is a hole

If you picked "on the tactic line", you expected `assign` to check its term, as `mkAppM` checks its arguments. It does not, and the reason is in what a goal is.

When Lean starts a `by` block, the proof it needs does not exist yet. So it makes a placeholder for it: a **metavariable**, a named hole in the term under construction, written with a question mark, `?g`, and read "hole g". (A logician's metavariable is a letter that ranges over formulas in a rule schema; Lean's is a term not yet found, which a later step fills in.) The hole has a type, the statement still to prove, and a **local context**, the hypotheses in scope at that point. The goal the Infoview shows is exactly those two: the local context above the line and the hole's type below it, the target. Lean refers to a hole by its id, a value of type `MVarId`, read "metavariable id".

A tactic is a program that fills holes. It runs in `TacticM` ({{lesson 44-01}}), which keeps the list of goals: the ids of the holes still open, main goal first. Its life has three steps:

1. `getMainGoal` returns the id of the main goal.
2. `goal.assign e` fills that hole with the term `e`. The term may contain new holes: `And.intro ?left ?right` fills a hole and opens two.
3. `replaceMainGoal [..]` puts the new holes on the list in place of the old one. `[]` means none.

When every hole is filled, Lean puts the pieces together into one term and sends it, with the statement, to the kernel.

:::figure I128 caption="What you're looking at: one tactic's life. It reads the main goal's id, checks a term against the hole's type, fills the hole, and lists the new holes. Filled, the holes form one term for the kernel." misread="a tactic edits the proof text"

`assign` is the filling step and nothing more: it writes the term into Lean's table of holes without asking whether its type is the hole's. So `close_with_trivial` went through without a word, and the mistake surfaced at the declaration, where the kernel first looks at the whole term. The figure's check step is the tactic's own job ("Check, then assign", below).

:::fold Write something before opening: why does the kernel's error name the theorem, and not a line inside the proof?
The kernel receives one finished term and one statement, and it checks the declaration as a whole. It never sees your tactic lines: they are gone by then, and the term it checks would be the same if you had written it by hand. So it can only say which declaration failed. A message on a tactic line comes from a tactic or from the elaborator, while the proof is still being built.
:::

### `hyp`, line by line

Here is the first real tactic, from `examples/SplitAndHyp.lean`. It closes the main goal with a hypothesis whose type is the goal:

```lean
/-- Close the main goal with a hypothesis whose type is the goal, up to unfolding. -/
elab "hyp" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← goal.getType
  let found ← (← getLCtx).findDeclM? fun decl => do
    if decl.isImplementationDetail then return none
    if ← isDefEq decl.type target then return some decl.toExpr else return none
  match found with
  | some proof =>
    goal.assign proof
    replaceMainGoal []
  | none => throwError m!"hyp: no hypothesis has type{indentExpr target}"
```

- `elab "hyp" : tactic => …` declares the word `hyp` as a tactic with a program, as `elab … : term` did in {{lesson 44-02}}.
- `withMainContext do` runs the rest in the main goal's local context; commit b's version lacks it.
- `getLCtx` returns the local context: a declaration per hypothesis, and some hidden ones. `findDeclM?` runs a function on each declaration until one answers `some x` ("found, here is `x`") rather than `none`, and returns that answer, or `none`.
- `decl.isImplementationDetail` marks a hidden declaration, such as the theorem's own name, there so that a recursive proof can refer to itself. Unskipped, `hyp` on `theorem selfie : True := by hyp` proves `selfie` with itself and Lean refuses the recursion ("fail to show termination"); core's `assumption` skips them and fails instead (`demos/SelfInContext.lean`).
- `if ← isDefEq decl.type target then …`: `←` runs the test right there. `decl.toExpr` is the hypothesis as a term.
- `assign` fills the hole and `replaceMainGoal []` says no new holes are open; otherwise `throwError` stops the tactic with a message on the line where `hyp` was used.

`TacticM` functions read or change the goal list; `MetaM` functions work on terms and holes; the rest are plain functions on data. The signatures use the marks that {{lesson 44-02}}'s card key reads (`{…}` implicit, `[…]` found by instance search, `:= …` a default):

| Name | Plain reading | Type, shortened |
|---|---|---|
| `getMainGoal` | the id of the main goal | `TacticM MVarId` |
| `goal.getType` | the hole's type, the target | `MetaM Expr` |
| `goal.assign e` | write `e` into the hole, unchecked | `m Unit` |
| `replaceMainGoal gs` | the main goal's place on the list goes to `gs` | `List MVarId → TacticM Unit` |
| `withMainContext x` | run `x` in the main goal's local context | `TacticM α → TacticM α` |
| `mkFreshExprMVar t (userName := n)` | a new hole of type `t`, named `n`; Lean wraps a plain `t` as `some t` for you | `Option Expr → MetaM Expr` |
| `e.mvarId!` | the id of a hole given as a term | `Expr → MVarId` |
| `getLCtx` | the current local context | `m LocalContext` |
| `lctx.findDeclM? f` | the first `some` that `f` answers | `LocalContext → (LocalDecl → m (Option β)) → m (Option β)` |
| `decl.type`, `decl.toExpr` | a declaration's type; the declaration as a term | `LocalDecl → Expr` |
| `decl.isImplementationDetail` | is this a hidden declaration? | `LocalDecl → Bool` |
| `mkArrow a b` | the type `a → b` | `Expr → Expr → CoreM Expr` |

`mkArrow` runs in `CoreM`, the layer under `MetaM` ({{lesson 44-01}}'s deeper fold "The whole stack" names it), and a `MetaM` program calls it directly, by the lift of {{lesson 44-01}} (`demos/TacticApi.lean`):

```lean src=chapters/44-writing-tactics/demos/TacticApi.lean lines=67-71
```

The full cards are in the deeper fold at the end of the lesson.

### Splitting a goal, and splitting a gcd

A tactic that opens new holes, and one that builds a proof from a library lemma. Both read the goal as a tree ({{lesson 44-01}}) and check before they fill it.

:::two-handed code name="the split tactic"
`split_and` replaces a goal `A ∧ B` by two goals, `A` and `B` (`examples/SplitAndHyp.lean`):

```lean
/-- Replace a goal `A ∧ B` by the goals `A` (named `left`) and `B` (named `right`). -/
elab "split_and" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← whnf (← goal.getType)
  if target.isAppOfArity ``And 2 then
    let left ← mkFreshExprMVar (target.getArg! 0) (userName := `left)
    let right ← mkFreshExprMVar (target.getArg! 1) (userName := `right)
    goal.assign (← mkAppM ``And.intro #[left, right])
    replaceMainGoal [left.mvarId!, right.mvarId!]
  else
    throwError m!"split_and: the goal is not a conjunction:{indentExpr target}"
```

`whnf` unfolds a conjunction hidden behind a name such as `Both` ({{lesson 44-02}}); `isAppOfArity ``And 2` asks for `And` applied to two arguments, and `getArg!` reads them. `mkFreshExprMVar t (userName := `left)` makes a new hole of type `t` and returns it as a term. `` `left `` is read "the name left": a name literal, which, unlike ``` ``n ```, need not name a constant. The Infoview prints it after `case`. `left.mvarId!` is the hole's id. The check is the shape test: the tactic fills the goal only after it has seen `And` of two arguments, and `And.intro` of holes of those two types has exactly that type.
:::

:::two-handed math name="the gcd tactic"
`gcd_dvd` proves that the gcd of `a` and `b` divides `a`, read off the goal (`examples/GcdDvdTactic.lean`; `∣` is read "divides"; the full code is in the deeper fold "The gcd tactic in full"). `a ∣ b` is `Dvd.dvd` applied to four arguments: the type, how that type divides, then `a` and `b`. So `target.getArg! 2` is the left side. If it is `Nat.gcd a b`, the tactic builds the core lemma's proof `Nat.gcd_dvd_left a b` with `mkAppM`, asks `isDefEq` whether its type is the goal, and only then assigns it. On `Nat.gcd a b ∣ b`, true but not its shape, it says so on its own line (Lean prints `Nat.gcd a b` as `a.gcd b`):

```lean
/--
error: gcd_dvd: the lemma proves
  a.gcd b ∣ a
but the goal is
  a.gcd b ∣ b
-/
#guard_msgs in
example (a b : Nat) : Nat.gcd a b ∣ b := by
  gcd_dvd
```
:::

Here is pair_swap before and after `split_and`. The two new goals carry the names the tactic gave them:

:::state 44-writing-tactics/examples/SplitAndHyp@s1 both

### Check, then assign

`demos/CheckBeforeAssign.lean` repairs `close_with_trivial` the way the gcd tactic is written: ask first, fill second.

```lean
/-- Fill the main goal with `True.intro`, after checking that the goal is `True`. -/
elab "close_with_trivial" : tactic => withMainContext do
  let goal ← getMainGoal
  let proof := mkConst ``True.intro
  let target ← goal.getType
  if ← isDefEq (← inferType proof) target then
    goal.assign proof
    replaceMainGoal []
  else
    throwError m!"close_with_trivial: True.intro proves True, but the goal is{indentExpr target}"

/--
error: close_with_trivial: True.intro proves True, but the goal is
  p
-/
#guard_msgs in
example (p : Prop) (hp : p) : p := by
  close_with_trivial
```

Same mistake, different report: on the tactic's line, while the goal is still open, saying what was expected and what was found. The rule for every tactic in this course: **check, then assign.**

### When the tactic's message is wrong

If you picked "it finds `hp`", you expected the tactic to see what the Infoview shows. `demos/ForgotContext.lean` holds the `hyp` of this lesson with its first line, `withMainContext`, removed:

:::read-the-error 44-writing-tactics/demos/ForgotContext
- Lean underlines `hyp`, on line {{fact 44-writing-tactics/demos/ForgotContext first_error_line}}: the tactic stopped itself with `throwError`.
- The text is the tactic author's own sentence, "no hypothesis has type p", and it is false: put the cursor after `intro hp _hq` and the Infoview shows `hp : p`. A tactic's message is a claim made by whoever wrote the tactic.
- The cause is the missing first line. Every hole carries its own local context, and `intro` put `hp` into the context of the new goal. A tactic, though, runs in the local context it was started in, here the theorem's header, which holds `p` and `q` only. Without `withMainContext`, `getLCtx` returned that one.
- The fix is `withMainContext do` at the start, as in `examples/SplitAndHyp.lean`: it switches to the main goal's context before the search.
:::

:::figure I4403 caption="What you're looking at: the two local contexts of keep_first after intro. The tactic starts in the header's context; withMainContext switches it to the main goal's, where intro put hp." misread="a tactic sees the hypotheses the Infoview shows"

### The opening question, answered by search

The chapter began with `∀ p q : Prop, p ∧ q → q ∧ p`, which `decide` refused. After `intro h`, the only hypothesis is `h : p ∧ q`; `split_and` leaves the goals `q` and `p`, and `hyp` closes neither. A `hyp` that also looks inside conjunctions closes both: that is the Core exercise. Such a search succeeds when the proof can be assembled from the hypotheses and their parts.

Two limits are often confused. The first is the search's own: introducing, splitting and looking up never apply one hypothesis to another, so the search fails on modus ponens, `(p → q) → p → q`, which the rules of `→` prove in one step (`demos/LookupOnly.lean`: after `intro hpq hp`, `hyp` reports "no hypothesis has type q"). It is incomplete even for intuitionistic logic, the logic of {{lesson 05-01}}'s rules. The second belongs to the statement: Peirce's law, `((p → q) → p) → p`, is classically true and has no intuitionistic proof at all; intuitionistically it is equivalent to excluded middle ({{lesson 05-06}}), and the deeper fold "Peirce's law has no intuitionistic proof" gives the two-world argument. A search that fails on Peirce says nothing about Peirce if it also fails on modus ponens. {{lesson 44-04}} proves Peirce's law another way, at the price of a classical axiom.

:::paper
Claim: if p and q hold, then q ∧ p holds. Proof: to prove q ∧ p it suffices to prove q and to prove p. Both are hypotheses. ∎ In Lean's terms, "it suffices to prove q and to prove p" is `split_and`, which opens one hole for each side, and each "is a hypothesis" is a `hyp`.
:::

:::not-proved
Each theorem in this lesson was checked by the kernel; `pair_swap` uses {{fact 44-writing-tactics/examples/SplitAndHyp axioms}} and the gcd examples use {{fact 44-writing-tactics/examples/GcdDvdTactic axioms}}, from the core lemma. That covers the goals the tactics ran on, and nothing else. `hyp`, `split_and` and `gcd_dvd` are programs, tested on examples; on a goal nobody tried, they may fail or build a wrong term, which the kernel would then refuse. Their messages are their authors' claims, and `ForgotContext`'s was false. {{lesson 44-04}} shows the one way to prove a tactic right once for a whole family of goals: a soundness theorem.
:::

:::from-code
A metavariable is a typed placeholder that is filled later, like a future or a promise whose value arrives after the code that refers to it runs. The goal list is a work queue of unfilled placeholders. `assign` is a write without validation, like a database write that skips a constraint the database checks only at `COMMIT`: the bad row goes in at once, and the error appears at the commit, which here is the kernel's check of the finished declaration, far from the line that wrote it.
:::

:::from-math
A hole is the "it remains to show" of a written proof. `split_and` is the sentence "it suffices to prove A and B", and the two new goals are the two claims still owed. On paper the author and then a referee check that such a reduction is valid, as carefully as they can. Here the check is mechanical and complete: `mkAppM` checks the pieces, and the kernel checks the assembled proof.
:::

:::deeper `syntax` and `elab_rules`
In {{lesson 43-03}}, `macro` was `syntax` and `macro_rules` written at once. `elab` splits the same way: `syntax` declares the shape, and `elab_rules` gives it a program (`demos/HypRules.lean`):

```lean src=chapters/44-writing-tactics/demos/HypRules.lean lines=13-39
```

The second rule adds a meaning to the same shape. As with `macro_rules`, the rule declared last is tried first, and when it fails the older one runs. `tt : True` is proved by the newer rule:

```lean
/--
info: theorem HypRules.tt : True :=
True.intro
-/
#guard_msgs in
#print tt
```

When both fail, you see the older rule's message, the one tried last:

```lean
/--
error: hyp: no hypothesis has type
  q
-/
#guard_msgs in
example (p q : Prop) (hp : p) : q := by
  hyp
```

Macros come first: for one shape, every `macro_rules` is tried before any `elab_rules`, however old. Newest-first holds within each kind. In `demos/MacroBeforeElab.lean` an older macro and a newer elaborator both give `foo` a meaning, and the macro wins; the elaborator never ran:

```lean src=chapters/44-writing-tactics/demos/MacroBeforeElab.lean lines=17-39
```

So a later `elab_rules` for `decide` cannot repair a `macro_rules` override of `decide` ({{lesson 43-05}}): the same file's `still_sorry` is still a `sorry`.

Prefer `elab_rules` when one shape needs several programs, added over time, or when the syntax takes arguments that a quotation pattern such as `` `(tactic| hyp) `` takes apart. For a single program, `elab` is shorter. The Stretch, `44-03-ex3`, uses `syntax` and `elab_rules`.
:::

:::deeper The gcd tactic in full
```lean
/-- Close a goal `Nat.gcd a b ∣ a` with `Nat.gcd_dvd_left a b`, after checking that this proves it. -/
elab "gcd_dvd" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← goal.getType
  if target.isAppOfArity ``Dvd.dvd 4 then
    let g := target.getArg! 2
    if g.isAppOfArity ``Nat.gcd 2 then
      let proof ← mkAppM ``Nat.gcd_dvd_left #[g.getArg! 0, g.getArg! 1]
      let proved ← inferType proof
      if ← isDefEq proved target then
        goal.assign proof
        replaceMainGoal []
      else
        throwError m!"gcd_dvd: the lemma proves{indentExpr proved}\nbut the goal is{indentExpr target}"
    else
      throwError m!"gcd_dvd: the left side is not a gcd:{indentExpr g}"
  else
    throwError m!"gcd_dvd: the goal is not a divisibility:{indentExpr target}"
```
:::

:::deeper The full cards
The `#check` card of every name this lesson introduces, as Lean prints it (`demos/TacticApi.lean`):

```lean src=chapters/44-writing-tactics/demos/TacticApi.lean lines=12-65
```

```lean src=chapters/44-writing-tactics/demos/TacticApi.lean lines=73-79
```
:::

:::deeper Peirce's law has no intuitionistic proof
A Kripke model with two worlds shows it. Take a world `w0` and a later world `w1`, with `p` true at `w1` only and `q` true nowhere. At each world `p → q` fails, because at `w1` `p` holds and `q` does not, so `(p → q) → p` holds at both worlds, with nothing to check. At `w0`, though, `p` fails, so Peirce's law fails at `w0`, and since intuitionistic proofs hold at every world of every Kripke model, none proves it. (`CONCEPTS.md` of chapter 05 explains these models, after D. van Dalen, *Logic and Structure*, chapter 5.)
:::

## IN YOUR EDITOR

Open `chapters/44-writing-tactics/examples/SplitAndHyp.lean` and put the cursor at the end of line {{fact 44-writing-tactics/examples/SplitAndHyp#s1 line}}, the `split_and` of `pair_swap`. The Infoview shows:

:::state 44-writing-tactics/examples/SplitAndHyp@s1 after

Delete `withMainContext` from `hyp`, predict what the two `hyp` lines report, then undo the edit. Check this lesson's exercises:

```sh
./prove check 44-03
```

Each reports "starter state" until you fill its GAPs; the Warm-up, for example:

:::expected 44-writing-tactics/exercises/03-ex1-split-the-iff/SplitIff

## PRACTICE

The Warm-up and the Stretch ask for a tactic by name: write its declaration in a command GAP, in full, then use it in the proofs below. An `elab` whose body is `sorry` registers no program, so a proof that calls it fails with "has not been implemented" (`demos/SorryInElab.lean`). The Cores supply the tactic's skeleton, read only: the three steps of a tactic's life, `withMainContext` around them, and the check before `assign`. You write the one function the skeleton calls, the part that reads the goal or the hypotheses; until it is written, the supplied tactic is the one that "has not been implemented". Hidden checks use the tactic on goals the file does not state, and your code runs while Lean checks the file.

**Code you can write**, here and in Gate 44: `let x ← e`, `if … then … else`, `match`, `return` or `pure` inside `do`, recursion, and `throwError m!"…"`. Not every Mastery path has met `for`, `let mut` or `xs[i]`: recurse on a `List` and use `match` instead. Gate 44's README lists the other forms the grader refuses.

**Warm-up** (`44-03-ex1`, about 5 minutes): `split_iff`, the twin of `split_and` for `↔`: two new goals named `mp` and `mpr`, built with `mkArrow`.

**Core, code** (`44-03-ex2`, about 12 minutes): `fromHyp`, the search inside the supplied `hyp_and`, a `hyp` that also tries both halves of each conjunction among the hypotheses. With it you prove the chapter's opening statement.

**Core, math** (`44-03-ex2m`, about 12 minutes): `dvdCandidate`, the term the supplied `dvd_close` checks against a goal `a ∣ a * c`, with a hole that `isDefEq` fills with the `c`.

Do either Core variant; both count.

**Stretch** (`44-03-ex3`, off the clock): `glue`, one search tactic for goals built from `∧` and `→`, also behind names such as `Both`, declared with `syntax` and `elab_rules` (deeper fold). Then say why it fails on modus ponens and on Peirce's law.

**Read the proof state** (`44-03-st`, off the clock): count the goals and read their names after two uses of `split_and`, then finish the proof with `hyp`.

:::exercises

## EXPLAIN IT

Open `chapters/44-writing-tactics/NOTES.md` (run `./prove notes 44` first if it does not exist yet) and answer the three prompts under 44-03, about the theorems you proved with `hyp_and` in `44-03-ex2` (or with `dvd_close` in `44-03-ex2m`):

- **What I proved, and why the statement says what I meant.** Say what the locked theorems state, not what the tactic does.
- **Which hypothesis or definition, if changed, breaks it.** What if the conjunction in a hypothesis were hidden behind a name, `Both p q`?
- **What this proof does not establish.** Say what your tactic would do on a goal the hidden checks did not try.

Compare your answers with "44-03 check your explanation" in `chapters/44-writing-tactics/HINTS.md`.

## CARDS

```card
id: 44-03-a
q: Name the three steps of a tactic's life and the function for each, and what wraps them when the tactic reads hypotheses.
a: Get the main goal's id (`getMainGoal`), fill that hole with a term (`goal.assign e`), and put the new holes on the goal list (`replaceMainGoal`, `[]` for none). Around them, `withMainContext`, so that the local context is the main goal's. Check with `isDefEq` before `assign`, which checks nothing.
```

```card
id: 44-03-b
q: Checking `demos/AssignUnchecked.lean`, Lean reports a kernel "declaration type mismatch" for the theorem `claim`, on the line of `theorem claim`: the term the tactic built proves `p → True`, and the statement claims `p → p`. An assistant summarises: "Lean says the tactic close_with_trivial has a type error on its own line." Is the summary accurate?
a: No. The kernel refused the declaration `claim` and Lean underlined the theorem's name. `assign` checked nothing, so the tactic's line raised no error; the mistake only showed when the kernel checked the finished term.
```
