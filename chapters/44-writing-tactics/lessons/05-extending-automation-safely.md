---
id: 44-05
title: Extending automation safely
minutes: 42
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [simproc, grind_pattern, Lean.Meta.Simp.Step, Lean.Meta.Simp.Step.done, Lean.Meta.Simp.Step.continue, Lean.Expr.appArg!, Lean.Expr.nat?, Lean.MVarId.admit]
requires: [10-03]
lens: both
lab: none
figures: [I4405, I4406]
recall: [44-04-a, 10-01-b, 12-05-b]
skills: [evidence, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: which parts of a proof by reflection the kernel checks ({{lesson 44-04}}); why two `@[simp]` lemmas about `double` that undo each other make `simp` fail ({{lesson 10-01}}); and what you trusted when `native_decide` closed a goal ({{lesson 12-05}}). The first sets today's question: which parts of an extension does the kernel check? The last two return in new places. `double` gets a program of its own inside `simp`, and the axiom list, which `native_decide` made longer, becomes something you test.

## COMMIT

You have written tactics ({{lesson 44-03}}) and a decision procedure ({{lesson 44-04}}). Code that others will use needs tests. For a tactic, the usual test is a theorem proved by it, wrapped in `#guard_msgs`, the command this course uses to pin every message it quotes: `#guard_msgs in` checks that the next command prints exactly the messages written in the doc comment above it, and nothing else. With `(drop warning)` it first throws all warnings away, so only errors and information are compared.

```commit
id: a
kind: choice
prompt: Your new tactic closes every goal in your test file. Each test is `#guard_msgs (drop warning) in theorem … := by your_tactic`, and the file shows no error. Has the tactic proved those theorems?
choice: x | Yes: a tactic that fails to prove its goal prints an error, and the tests would catch that. | misc=M8
choice: y | Not shown yet: these tests look only for errors, and an admitted goal is not one. | correct
choice: z | Yes: the kernel checked every theorem in the file, so every one of them is proved. | misc=tests-check-axioms
feedback: x | A tactic can do worse than fail. It can admit the goal, as `sorry` does, and carry on. Admitting a goal gives a warning, not an error, and `(drop warning)` throws warnings away. The reveal shows such a tactic passing such a test.
feedback: y | Right. An admitted goal leaves a warning, which these tests drop, and an axiom in the proof, which they never look at. The reveal shows the one test that notices.
feedback: z | The kernel did check every theorem. It also accepts `sorryAx`, the axiom behind `sorry`, like any other axiom: a term that uses an axiom is well typed. Only the axiom list says which axioms a proof rests on. The reveal prints it.
```

The second question is about `simp`. Besides lemmas, `simp` can call programs: a **simproc** (read "simp procedure") is a program that `simp` calls on each subterm of a given shape. It answers with a new term, and it may attach a proof that the new term equals the old one, or attach none and claim that the two compute to the same value.

```commit
id: b
kind: choice
prompt: `simp` uses a simproc that says `double 21` is `43`, with no proof attached (`double n` is `n + n`). Is `theorem double_21_lie : double 21 = 43 := by simp only [lyingDouble]` accepted?
choice: x | No: `simp` checks the step and stops with an error on the `simp` line. | misc=simp-checks-steps
choice: y | Yes: `simp` trusts its simprocs, and this one closed the goal. | misc=simproc-trusted
choice: z | No: the kernel refuses it. | correct
feedback: x | `simp` does not check a step that comes without a proof. It records the step as holding by computation, as `MVarId.assign` records a term without a check ({{lesson 44-03}}). So the `simp` line raises no error. The error appears somewhere else; the reveal says where.
feedback: y | `simp` does use the claim: it rewrites `double 21` to `43` and closes `43 = 43`. But `simp` does not have the last word. The finished proof goes to the kernel, which computes `double 21` for itself. The reveal shows what it finds.
feedback: z | Right. `simp` took the claim without a check; the kernel did not. The reveal says which line Lean underlines.
```

## LAB

**What you're looking at:** small files under `chapters/44-writing-tactics/demos/`, each an extension of Lean's automation at work: a simproc, a lemma that `grind` does or does not use, and a tactic with its tests. In each, cover the doc comments above `#guard_msgs` (they hold the answers) and predict before you read. Ignore the last advice line that `./prove check` prints for files that import `Lean`; {{lesson 44-01}} explains it.

1. **`Simprocs.lean`.** The simproc `reduceDouble` turns `double 21` into `42`, with no proof. Does `simp only [reduceDouble]` close `double 21 = 42`, and which axioms does the theorem rest on? Then run `./prove check chapters/44-writing-tactics/demos/LyingSimproc.lean`, the simproc of commit b: which line does Lean underline?
2. **`GrindNoPattern.lean`, then `GrindPattern.lean`.** Both prove `size_le`: a push never makes a stack smaller. Does `grind` prove `four_le` in the first file, where nothing tells it about `size_le`? In the second, one line tells it when to use the lemma. Does it prove `four_le` there?
3. **`TacticTests.lean`.** The tactic `hyp_or_admit` closes a goal with a matching hypothesis, and admits the goal when there is none. Two tests follow. Which one notices that `looks_fine` was not proved?

:::reveal a
Not shown. The two tests of `demos/TacticTests.lean`:

```lean
-- Test 1: no error printed (warnings dropped).
#guard_msgs (drop warning) in
theorem looks_fine (p q : Prop) (hp : p) : q := by
  hyp_or_admit

-- Test 2: the axioms of the same theorem.
/-- info: 'TacticTests.looks_fine' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms looks_fine
```

`looks_fine` claims that any `q` follows from any `p`, which is false. The first test passes: no hypothesis has type `q`, so `hyp_or_admit` admitted the goal, Lean warned that the declaration uses `sorry`, and `(drop warning)` threw the warning away. The second test prints the axiom list, and `sorryAx` is on it.
:::

:::misconception M8 src=chapters/44-writing-tactics/demos/TacticTests.lean
A tactic does not decide whether a proof is right. Tactics build terms, and the kernel checks each finished term. A tactic that admits a goal is not stopped by the kernel, because `sorryAx` is an axiom and a term that uses an axiom is well typed; the axiom list is what shows it. So correctness is decided by the kernel together with the axioms you allow, never by the tactic, and never by the absence of an error.
:::

:::reveal b
No. Lean reports one error, from the kernel, at the name of the theorem on line {{fact 44-writing-tactics/demos/LyingSimproc first_error_line}}, not at the `simp` line below it. REASON reads the message.
:::

## REASON

### What a test of a tactic shows

If you picked "a tactic that fails to prove its goal prints an error", you pictured two outcomes for a tactic: it closes the goal or it complains. There is a third. Here is `hyp_or_admit` (`demos/TacticTests.lean`):

```lean
/-- Close the goal with a hypothesis of the same type; if there is none, admit the goal. -/
elab "hyp_or_admit" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← goal.getType
  let found ← (← getLCtx).findDeclM? fun decl => do
    if decl.isImplementationDetail then return none
    if ← isDefEq decl.type target then return some decl.toExpr else return none
  match found with
  | some proof => goal.assign proof
  | none => goal.admit
  replaceMainGoal []
```

The first half is the `hyp` of {{lesson 44-03}}: search the local context for a hypothesis whose type is definitionally equal to the target. The difference is the `none` branch. `goal.admit` fills the goal with `sorry`, the term built from the axiom `sorryAx`, so that the rest of a file keeps checking.

The kernel accepts `looks_fine`. It checks that the term has the stated type, and a term that uses an axiom does: an axiom is a constant whose type is taken as given. So the kernel is not where an admitted goal shows. Two places show it: the `sorry` warning, which `(drop warning)` removed, and the axiom list.

:::figure I4405 caption="What you're looking at: three kinds of extension each propose a term or a step; the kernel checks the finished declaration and either refuses it or accepts it with an axiom list, the record of what was trusted." misread="an extension that runs without errors has proved its goals"

A tactic you ship needs three kinds of test:

1. **What it closes, and what the result rests on.** For a theorem it proved, pin the axiom list, as the second test of `TacticTests` does: `#guard_msgs in #print axioms t`. A message test alone is the test that passed `looks_fine`.
2. **How it fails.** Pin the message it gives on a goal it must refuse. `demos/ReflectAxioms.lean` does this for the `decide_prop` of {{lesson 44-04}}:

```lean
-- A goal that is not a tautology.
/--
error: decide_prop: the formula read from this goal (only ∧ and → are taken apart) is false for some truth values of its atoms:
  p → q
atoms: [p, q]
-/
#guard_msgs in
example (p q : Prop) : p → q := by
  decide_prop
```

3. **Goals you did not write it for.** A tactic tuned to its own test file can fail on the next goal. The hidden checks of this chapter's exercises and of its gate apply your code to goals your file does not state, for this reason.

### A simproc: a program inside `simp`

`simp` rewrites with lemmas, each a proved equation used left to right ({{lesson 10-01}}): `double n = 2 * n` turns one shape into another. Turning `double 21` into the numeral `42` is a different kind of step, a computation, and computations are what simprocs are for; Lean's own simprocs compute `2 * 21`. Here is one for `double` (`demos/Simprocs.lean`):

```lean
/-- `double k` for a numeral `k` becomes the numeral `2 * k`; anything else is left alone. -/
simproc reduceDouble (double _) := fun e => do
  if e.isAppOfArity ``double 1 then
    match e.appArg!.nat? with
    | some k => return Simp.Step.done { expr := mkNatLit (2 * k) }
    | none => return Simp.Step.continue
  else
    return Simp.Step.continue

theorem double_21 : double 21 = 42 := by
  simp only [reduceDouble]
```

`rfl` proves `double 21 = 42` too, since both sides compute to `42`. A simproc pays off where computation alone does not close the goal. In `x + double 21 = 42 + x` the two sides differ in the order of the sum, and `rfl` refuses (`demos/Simprocs.lean`):

```lean
-- A larger goal: the call sits on the other side of the sum. Does `rfl` close it?
/--
error: Tactic `rfl` failed: The left-hand side
  x + double 21
is not definitionally equal to the right-hand side
  42 + x

x : Nat
⊢ x + double 21 = 42 + x
-/
#guard_msgs in
example (x : Nat) : x + double 21 = 42 + x := by
  rfl

-- The simproc computes the numeral while `simp` also rewrites with a lemma.
theorem double_21_plus (x : Nat) : x + double 21 = 42 + x := by
  simp only [reduceDouble, Nat.add_comm]
```

The simproc lets `simp` normalise the numeral inside a call while it is also rewriting with other lemmas: `reduceDouble` turns `double 21` into `42`, `Nat.add_comm` puts both sums in one order, and the two sides meet.

:::figure I4406 caption="What you're looking at: where a simproc's answer goes. A step with no proof leaves no trace in the term, so the kernel repeats the computation; a step with a proof hands that proof to the kernel." misread="a simproc's step is checked when simp uses it"

Line by line:

- `simproc reduceDouble (double _)` declares a simproc named `reduceDouble`, with the **pattern** `double _`: `double` applied to any one term. `simp` keeps an index of patterns and calls the simproc on each subterm that matches. `simp only [reduceDouble]` names it, and `simp only` uses only what it names.
- `fun e => do` receives the subterm `e`, an `Expr` ({{lesson 44-01}}).
- `e.isAppOfArity ``double 1` checks the shape again before the next line takes the term apart. The index is approximate, and the documentation of `simproc` says that a simproc must not assume its term matches the pattern exactly; Lean's own simprocs start with this check.
- `e.appArg!` is `21` in `double 21`; the `!` says it fails on a term that is not an application, which the check rules out. `.nat?` answers `none` for a variable `n`, say: a `?` ending a name means "the answer may be missing".
- `Simp.Step.done { expr := … }` replaces the subterm, built here with `mkNatLit` ({{lesson 44-02}}); `Simp.Step.continue` leaves it alone.

| Name | Plain reading | Type, shortened |
|---|---|---|
| `simproc name (pattern) := f` | declare `f` as a simproc that `simp` calls on subterms matching `pattern` | a command |
| `Simp.Step.done r` | replace the subterm by `r.expr`, simplify it no further | `Simp.Result → Simp.Step` |
| `Simp.Step.continue` | leave the subterm alone | `Simp.Step` |
| `e.appArg!` | the last argument of the application `e` | `Expr → Expr` |
| `e.nat?` | `some k` if `e` is the numeral `k`, else `none` | `Expr → Option Nat` |

The braces build a `Simp.Result`, and the field this simproc leaves out is the important one. The cards, from `demos/SimprocCards.lean`:

```lean src=chapters/44-writing-tactics/demos/SimprocCards.lean lines=14-43
```

`proof?` defaults to `none`: no proof. A step without a proof claims that the old term and the new one are **definitionally equal**, the same value after computation, as `rfl` and `isDefEq` check ({{lesson 44-02}}). Nothing checks the claim when `simp` uses it. Look at the term `simp` built (`demos/SimprocTerm.lean`):

```lean
/--
info: theorem SimprocTerm.double_21 : double 21 = 42 :=
of_eq_true (eq_self 42)
-/
#guard_msgs in
#print double_21
```

`eq_self 42` proves `(42 = 42) = True`, an equation between propositions, which is where `propext` comes from; `of_eq_true` turns it into a proof of `42 = 42` (`demos/SimprocCards.lean`):

```lean
/-- info: @eq_self : ∀ {α : Sort u_1} (a : α), (a = a) = True -/
#guard_msgs in
#check @eq_self
```

The simproc's step appears nowhere in this term. The kernel is handed a proof of `42 = 42` as a proof of `double 21 = 42`, and accepts it because it computes `double 21` to `42` itself. `propext` (the axiom that equivalent propositions are equal) is the theorem's only axiom:

```lean
/-- info: 'Simprocs.double_21' depends on axioms: [propext] -/
#guard_msgs in
#print axioms double_21
```

:::lean src=chapters/44-writing-tactics/demos/SimprocTerm.lean
A simproc step without a proof leaves no trace in the proof term. The kernel accepts the term only if the two sides of the step compute to the same value.
:::

### When a simproc lies

`demos/LyingSimproc.lean` changes one line of `reduceDouble`:

```lean
    | some k => return Simp.Step.done { expr := mkNatLit (2 * k + 1) }
```

and uses it:

```lean
theorem double_21_lie : double 21 = 43 := by
  simp only [lyingDouble]
```

:::read-the-error 44-writing-tactics/demos/LyingSimproc
- Lean underlines the theorem's name, on line {{fact 44-writing-tactics/demos/LyingSimproc first_error_line}}, not the `simp` line. The `simp` call ran without complaint.
- "(kernel)" says who refused: the kernel, checking the finished declaration. "declaration type mismatch" means the proof term does not have the type the theorem states.
- "has type `43 = 43`" is the type of the term `simp` built: the lie turned `double 21` into `43`, and `simp` closed `43 = 43`. "expected to have type `double 21 = 43`" is the statement. The two would be the same only if `double 21` computed to `43`. The kernel computes it to `42`.
- The fix: return `2 * k`. A simproc whose step does not hold by computation must attach a proof in `proof?`, and no proof of a false step exists. As with `MVarId.assign` ({{lesson 44-03}}), the error shows at the declaration, far from the faulty line.
:::

An extension proposes; the kernel disposes. This is M8 again, from the other side: the simproc decided nothing.

### Patterns for `grind`

{{lesson 10-03}} showed how `grind` uses a fact with a "for all" in it: **e-matching**. It takes a term from the fact as a pattern, and each time a term of that shape appears among the facts it collects, it adds the instance. `@[grind]` on a lemma asks Lean to choose the patterns. `grind_pattern` (read "grind pattern") lets you choose them yourself. A lemma that is neither tagged, nor given a pattern, nor named in the call (`grind [size_le]`) is not used at all, proved or not. `demos/GrindNoPattern.lean` proves `size_le` and then asks `grind` for `four_le`:

:::expected 44-writing-tactics/demos/GrindNoPattern

Read the report in three steps:

- **`grind` argues by contradiction.** It assumes the goal is false and looks for a contradiction, so the goal it shows is `False`.
- **`size (a :: xs) ≤ 3` is the negated goal.** On natural numbers, "not `4 ≤ size (a :: xs)`" is "`size (a :: xs) ≤ 3`". It sits among the asserted facts next to the hypothesis `h`.
- **The cutsat assignment is a countermodel.** `cutsat`, `grind`'s solver for linear arithmetic, found numbers that satisfy every fact it has, with `size (a :: xs)` smaller than `size xs`. To `grind`, `size (a :: xs)` and `size xs` are two unrelated numbers, because nothing links them: `size_le` is absent, since nothing told `grind` to use it.

`demos/GrindPattern.lean` adds one line:

```lean
-- `grind` may use `size_le` wherever a term `size (x :: xs)` appears.
grind_pattern size_le => size (x :: xs)

theorem four_le (a : Nat) (xs : List Nat) (h : 4 ≤ size xs) : 4 ≤ size (a :: xs) := by
  grind
```

`=>` is read "fires on". The goal mentions `size (a :: xs)`, which matches with `x := a`, so `grind` adds `size xs ≤ size (a :: xs)`, and arithmetic finishes.

A pattern must mention every variable of the lemma, because a match is what fixes them. `demos/PatternMissesVariable.lean` tries `size xs`:

```lean
-- A pattern that does not mention `x`.
/--
error: invalid pattern(s) for `size_le`
  [size #0]
the following theorem parameters cannot be instantiated:
  x : Nat
-/
#guard_msgs in
grind_pattern size_le => size xs
```

`#0` is the pattern's hole for `xs`. Within that rule the choice is yours: a pattern can be any term built from the lemma's variables, not only one side of the lemma. It costs in both directions. A pattern that matches often makes `grind` add an instance for every match, wanted or not. A pattern that names a term which never appears never fires.

:::fold Write something before opening: `demos/GrindTooSpecific.lean` uses `size (x :: xs) ≤ 4` as the pattern. Does `grind` prove `four_le`?
No. The pattern asks for an inequality `size (… :: …) ≤ 4`, and no fact has that shape: the hypothesis and the goal say `4 ≤ …`, and `grind` turned the negated goal into a bound of its own. The report lists the pattern under e-matching, and nothing fired:

{{output 44-writing-tactics/demos/GrindTooSpecific}}
:::

### Extensions reach every later proof

A pattern is not local to one proof. It changes what `grind` does in every later proof of the file and in every file that imports it, as `@[simp]` tags do ({{lesson 42-02}}). The same holds for a simproc declared as `reduceDouble` is, with no simp set named: it joins the set that every plain `simp` uses (`demos/SimprocEverywhere.lean`, where `double` and `reduceDouble` are those of `Simprocs`):

```lean
-- Before the simproc exists.
/-- error: `simp` made no progress -/
#guard_msgs in
example : double 21 = 42 := by
  simp
```

```lean
-- After it: a plain `simp`, which names no simproc.
theorem by_plain_simp : double 21 = 42 := by
  simp
```

The same `simp` line, before and after the declaration. `simp only []` still makes no progress after it, because `simp only` runs only what it names. So a simproc or a pattern is part of a library's interface: every client's `simp` and `grind` change when you add one. Choose it as carefully as a lemma's name, and test it as you test a tactic.

:::two-handed code name="the double simproc"
`reduceDouble` turns a function applied to a numeral into the numeral it computes. Every step it takes is "by computation", so the kernel checks each use by computing `double` on that numeral, and a wrong answer cannot pass: `LyingSimproc` showed the refusal.
:::

:::two-handed math name="the gcd simproc"
Lean's own simprocs are how `simp` evaluates numerals. `Nat.reduceGcd` computes a greatest common divisor (`demos/GcdSimproc.lean`):

```lean
-- No lemmas and no simprocs named.
/-- error: `simp` made no progress -/
#guard_msgs in
example : Nat.gcd 12 18 = 6 := by
  simp only []

-- The same goal, with Lean's gcd simproc named.
theorem gcd_12_18 : Nat.gcd 12 18 = 6 := by
  simp only [Nat.reduceGcd]

/-- info: 'GcdSimproc.gcd_12_18' depends on axioms: [propext] -/
#guard_msgs in
#print axioms gcd_12_18
```

The simproc did the work: without it, `simp only` makes no progress. Its card, from `demos/SimprocCards.lean`:

```lean
/-- info: Nat.reduceGcd : Simp.DSimproc -/
#guard_msgs in
#check Nat.reduceGcd
```

A `Simp.DSimproc` (read "definitional simproc") promises that every step holds by computation, with no proof attached, so `dsimp`, which allows only such steps, can use it too; a plain simproc may attach a proof. A library simproc is checked as yours is: the kernel computes the gcd itself. `Nat.gcd` is well-founded, so {{lesson 41-04}}'s rule predicts that it will not compute; it does, because the kernel has built-in implementations of the `Nat` operations on numerals (add, sub, mul, div, mod, gcd, beq, ble, pow, land, lor, xor, the shifts and log2), part of what you trust when you trust the kernel.
:::

:::paper
Claim: `double 21 = 42`. By definition, double of n is n + n, so double of 21 is 21 + 21, which is 42 by the addition of numerals. Each step is a computation, which is why a simproc may claim it without a proof: the kernel repeats the computation. No sequence of computations takes double of 21 to 43, because the computation has one result, 42, and 42 is not 43. Put differently, n + n is even for every n, and 43 is odd, so the lying step can never be justified, by computation or by any proof.
:::

:::not-proved
The kernel accepted each use of `reduceDouble` and of `size_le` in these files: `double_21` rests on `propext`, as pinned above, and `four_le` on {{fact 44-writing-tactics/demos/GrindPattern axioms}}. Not established: that the simproc is right on inputs nobody used (each use is checked only when it happens), that `simp` still terminates with the simproc in its set, and that `grind` stays fast with the new pattern in every file that imports it. Tests, not proofs, cover those.
:::

:::from-code
A simproc is a plugin with a contract: it may return a new term only if the two compute to the same value, or else hand over a proof. Lean does not trust the plugin; it re-checks the claim when the kernel checks the declaration, much as a server re-validates what a client sends. A grind pattern is closer to a database index: it decides when a rule is looked at, and a wrong index makes things slow or makes a rule invisible, never wrong.
:::

:::from-math
A simproc is a family of lemmas, one for each numeral, that is never written down: each instance is computed when it is needed and checked by the kernel when it is used. A grind pattern answers a question every reader of a proof answers silently: when is this lemma worth applying? A pattern that mentions all the lemma's variables fixes the instance, as a choice of a, b and c fixes a use of transitivity.
:::

:::deeper
A simproc that cannot justify its step by computation returns a proof. `Simp.Step.done { expr := e', proof? := some p }` claims `e = e'` and supplies `p : e = e'`; `simp` then uses `p` in the term it builds, so the kernel checks `p` like any other proof. Lean's own simprocs for `Nat` arithmetic, such as `Nat.reduceAdd` and `Nat.reduceGcd`, are dsimprocs ([`BuiltinSimprocs/Nat.lean` at the v4.36.0 tag](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Meta/Tactic/Simp/BuiltinSimprocs/Nat.lean)), because the kernel checks numeral arithmetic by computing. A third answer, `Simp.Step.visit`, hands the new term back to `simp` to simplify further. Both commands accept `local` or `scoped` in front, as an attribute does, to limit where they apply ([`Init/Simproc.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Init/Simproc.lean#L16-L39) and [`Grind/Main.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Elab/Tactic/Grind/Main.lean#L26-L28) at the same tag). The Lean reference manual (`/doc/reference/4.36.0/`) describes simprocs under the `simp` tactic, and patterns under `grind`.
:::

:::deeper A command of your own: `#axioms_of`
A tactic is an `elab` of category `tactic`; a **command** is an `elab` of category `command`, a line of its own such as `#print axioms`. `demos/AxiomsOfCommand.lean` (read-only) writes one that prints what a proof rests on:

```lean src=chapters/44-writing-tactics/demos/AxiomsOfCommand.lean lines=16-24
```

- `n:ident` names the argument and its kind, an identifier, as `h:term:max` did for `swap%` ({{lesson 44-02}}).
- The body runs in `CommandElabM`, which holds the file being read, not a goal. It is not built on the four monads of {{lesson 44-01}}, so Lean does not lift a `CoreM` program into it: `liftCoreM` does, and `liftTermElabM` runs a `TermElabM` (and so a `MetaM`) one.
- `realizeGlobalConstNoOverloadWithInfo n` turns what the user typed into the full name of one constant, as `open` and namespaces resolve it.
- `collectAxioms` walks every constant the proof uses, the walk behind `#print axioms` and `./prove axioms` ({{lesson 41-05}}). `throwError` stops the command with an error; `logInfo` sends information.

Its tests, with the same `#guard_msgs` as a tactic's:

```lean src=chapters/44-writing-tactics/demos/AxiomsOfCommand.lean lines=34-44
```

Lean's own `#print axioms` is a command written the same way, in [`Elab/Print.lean` at the v4.36.0 tag](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Elab/Print.lean). The audit-tool capstone's `#audit` starts from this pattern.
:::

## IN YOUR EDITOR

Open `chapters/44-writing-tactics/demos/TacticTests.lean` and put the cursor at the end of the line `#print axioms looks_fine`. While a pin matches, `#guard_msgs` keeps the message out of the Infoview: silence is a pass. Make each test show what it sees:

1. In the first test, delete `(drop warning)`. The test fails, and its complaint lists the warnings it had been throwing away, the `sorry` warning among them. Undo the edit.
2. Add the hypothesis `(hq : q)` to `looks_fine`. Now `hyp_or_admit` finds a hypothesis, and the second test fails: its complaint shows the new axiom list, without `sorryAx`. Undo the edit.

Check this lesson's exercises from the repository root:

```sh
./prove check 44-05
```

Each item reports its starter state until you fill its GAPs. The Core exercise on the code lens, for example:

:::expected 44-writing-tactics/exercises/05-ex2-patterns-for-a-stack/StackPatterns

## PRACTICE

Your simprocs and patterns run while Lean checks your file, during your check too. The course's hidden checks then use them on goals your file does not state.

**Warm-up** (`44-05-ex1`): the body of `reduceTriple`, the simproc for `triple n = n + n + n`, then two proofs that use it. Its starter stops on the `simproc` line itself with "cannot evaluate code": declaring a simproc needs its code, and Lean refuses to run code that uses `sorry`.

**Core, code** (`44-05-ex2`): `grind_pattern` lines for two stack lemmas, so that `grind` proves facts about `push`, `pop` and `size`.

**Core, math** (`44-05-ex2m`): `grind_pattern` lines for two lemmas about divisibility, defined from scratch; one of them needs a pattern of two terms.

Do either Core variant; both count.

**Read the proof state** (`44-05-st`, off the clock): from pinned axiom lines, say which theorem rests on `sorryAx`, which on `Classical.choice`, which on none, which test catches the admitted goal, and where the kernel error of `LyingSimproc` points; then prove `double 21 = 42` by computation alone.

**Mixed** (`44-mx`, off the clock): `kdecide`, a tactic for closed facts about fixed tables, such as a greatest common divisor or a list membership. It draws on more than this chapter, and its README does not say which lessons; working that out is part of the task.

:::exercises

## EXPLAIN IT

Open `chapters/44-writing-tactics/NOTES.md` (run `./prove notes 44` first if it does not exist yet) and answer the three prompts under 44-05, about the Warm-up or the Core exercise you did:

- **What I proved, and why the statement says what I meant.** Say what the locked theorems state, and what your simproc or patterns contributed to their proofs.
- **Which hypothesis or definition, if changed, breaks it.** Consider changing the supplied definition (`triple`, `pop` or `Divides`): which of your answers would then be refused, and by whom?
- **What this proof does not establish.** Say what your extension would do on a goal the hidden checks did not try, and what you would test next.

Compare your answers with "44-05 check your explanation" in `chapters/44-writing-tactics/HINTS.md`.

## CARDS

```card
id: 44-05-a
q: A simproc returns a new term with no proof. Who checks the step, and when?
a: The kernel, when it checks the finished declaration: the step is a claim that the two terms compute to the same value, and the kernel computes them. A false step is refused there, with Lean underlining the theorem's name, not the `simp` line.
```

```card
id: 44-05-b
q: Name the tests a tactic needs besides "it printed no error".
a: The axioms of a theorem it proved (`#guard_msgs in #print axioms t`), its failure messages on goals it must refuse, and goals it was not written for. An admitted goal passes a test that only looks for errors.
```
