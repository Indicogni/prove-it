---
id: 22-01
title: A tiny language and what its programs mean
minutes: 41
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: evaluation-stepper
lab_model: 22-hoare-triples/examples/ChargeRun
figures: [I2201, I2201b]
recall: [09-04-b, 02-01-a, 09-03-a]
skills: [intent, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `none` hid in a fuel function ({{lesson 09-04}}), how many values a structure has ({{lesson 02-01}}), and what a measure must do at every recursive call ({{lesson 09-03}}). All three return today. A structure becomes the memory of a program, fuel becomes the price of running it, and a recursive call that does not get smaller is the reason the price exists.

## COMMIT

Most card payments carry a fee. Here is a rule you may have met: the fee is 3 percent of the amount, rounded down, and never more than 500 cents; the customer pays the amount plus the fee. Amounts are in cents, so 50000 is a payment of 500 dollars. In any language this is three lines of code. What would it take for Lean to say anything about those three lines?

First, Lean needs the program as something it can hold. This chapter defines a small programming language inside Lean, and the payment rule written in it looks like this (from `demos/TinyLang.lean`):

```lean
def charge : Cmd Payment :=
  Cmd.seq (Cmd.assign fun s => { s with fee := s.amount * 3 / 100 })
    (Cmd.seq
      (Cmd.ite (fun s => s.fee > 500) (Cmd.assign fun s => { s with fee := 500 }) Cmd.skip)
      (Cmd.assign fun s => { s with total := s.amount + s.fee }))
```

Read `Cmd.assign` as "set some variables", `Cmd.seq` as "do this, then that", `Cmd.ite` as "if … then … else", and `Cmd.skip` as "do nothing". `s` is the program's memory, a structure with one field per variable ({{lesson 02-01}}):

```lean
/-- A card payment, in cents. -/
structure Payment where
  amount : Nat
  fee : Nat
  total : Nat
  deriving Repr, DecidableEq
```

Second, Lean needs a way to run it. The function `exec` takes a budget first, as the fuel functions of {{lesson 09-04}} did, then the program, then a start state. It returns an `Option`: `some` state, or `none`.

```commit
id: a
kind: choice
prompt: `exec 3 charge { amount := 50000, fee := 0, total := 0 }` runs the payment from that start state with a budget of 3. What comes back?
choice: x | `none`: some statement in the program gets no budget of its own. | correct
choice: y | A `some` state, fee capped and total set: three statements, one unit each. | misc=fuel-counts-statements
choice: z | A `some` state, fee capped and total set: with no loop, nothing can run out. | misc=fuel-counts-loops-only
choice: w | A `some` state with the total still 0: the run stops where the budget ends. | misc=budget-returns-partial
feedback: x | Right. The budget is handed down the tree of the program, and one branch of it is deeper than 3. The lab follows the three units, and REASON draws where they go.
feedback: y | Three statements, three units is how a step counter works, and `exec` is not one. Each statement keeps one unit and hands the rest to each of its parts, so what matters is how deep the program nests. The assignment inside the cap sits four levels down; with a budget of 3 it receives nothing.
feedback: z | The budget is not only for loops. In `exec` every statement keeps one unit, the `seq` and the `ite` included, so a program with no loop can run out too, when it nests deeper than its budget.
feedback: w | `exec` never hands back a half-finished state. If the budget runs out anywhere inside the program, the whole answer is `none`, so a `some` always holds the state at the end of the program. That is what makes a `some` worth trusting.
```

A teammate opens a review of this file.

```commit
id: b
kind: choice
prompt: The doc comment above `charge` says the fee is never more than 500 cents. The file builds with no error, and two `#eval` runs, a small payment and a large one, print fees on both sides of the cap. The teammate writes: "the cap is verified." Is it?
choice: x | Yes: Lean reads each doc comment and checks the definition under it. | misc=M75
choice: y | Yes: one run is below the cap and one above, so both branches ran. | misc=M2
choice: z | No: the build checked only that `charge` is a well-formed `Cmd Payment`. | correct
choice: w | No, and it never can be: Lean runs program text but cannot look inside. | misc=program-is-text
feedback: x | A doc comment is a sentence for people. Lean stores it and shows it when you hover over the name, but never reads it as a claim. For Lean to check something about `charge`, someone has to write it as a statement, and nobody has.
feedback: y | Two runs check two amounts. The cap is a claim about every amount, including the ones nobody tried. Both branches ran, but that shows the branches run, not that every amount ends below the cap.
feedback: z | Right. The build checked that every piece of `charge` has the type it needs. The runs checked two inputs. The claim "for every start state, the fee after `charge` is at most 500" is not written anywhere yet.
feedback: w | `charge` is a value: a tree that Lean can take apart, one case per kind of statement. REASON draws the tree. The next lesson writes the cap as a statement about that tree and proves it.
```

## LAB

:::lab evaluation-stepper model=22-hoare-triples/examples/ChargeRun caption="What you're looking at: exec running charge on a payment of 50000 cents, one unfolding of exec per frame, first with a budget of 10, then with a budget of 3. Lean checked every pair of neighbouring frames by rfl."
Start with the trace for a budget of 10. Before each Next, say whether a field changes, which one and to what, or which budget each part receives. Then go through the trace for a budget of 3: at each `seq`, write down the budget each part receives, and find the statement that receives none.
:::

`big` is the name the worked file gives the start state `{ amount := 50000, fee := 0, total := 0 }`, and `feeStep`, `capStep` and `totalStep` are the three statements of `charge`, named one by one (`examples/ChargeRun.lean`).

:::reveal a
`none`: `exec 3 charge big` is {{fact 22-hoare-triples/examples/ChargeRun#fuel3 eval}}. Follow the units in the second trace, or in figure I2201b in REASON. The outer `seq` keeps one unit and hands 2 to each of its parts. The first part, an assignment, needs only one, so the fee is set. The inner `seq` keeps one of its 2 and hands 1 to the cap. The cap is an `ite`: it keeps that last unit, and the assignment inside it gets 0, so it answers `none`, and every statement above it passes the `none` on. With a budget of 10, the same call gives {{fact 22-hoare-triples/examples/ChargeRun#run10 eval}}.

In {{lesson 09-04}}, a bounded search that returned `none` could mean two things, "there is nothing to find" or "the budget ran out", so the course gave running out its own name. Here there is nothing to find: a run that finishes always ends in a state. So `none` from `exec` has one meaning, and it is the budget.
:::

:::reveal b
No. The build checked one thing about `charge`: it is a well-formed value of type `Cmd Payment`. The two runs checked two amounts. The claim "for every start state, the fee after `charge` is at most 500 cents" is not written anywhere, so nothing has checked it. {{lesson 22-02}} writes it and proves it.
:::

:::misconception M75 src=chapters/22-hoare-triples/demos/TinyLang.lean
If you picked "Lean checks each definition against its doc comment", you expected a contract to check the code against what you meant. A contract checks the code against what you wrote, and so far nothing is written: the doc comment is a sentence for people. The next lesson writes the cap as a contract, and it also shows a contract that Lean accepts while it says almost nothing.
:::

## REASON

### A program you can take apart

If you picked "program text" in commit b, you pictured `charge` as text that some machine runs later. In this chapter it is a value Lean can hold, take apart and reason about. That is the first of two moves.

The **semantics** of a programming language is the rule that says what each program means; here, which state a run ends in. To give a language a semantics inside Lean, first make its programs into Lean values. `Cmd σ` is the type of programs whose memory has type `σ` (`σ` is read "sigma" and typed `\sigma`). That memory is the **state**: a structure with one field per variable of the program. For the payment it is `Payment`, with the fields `amount`, `fee` and `total`. A **statement** is a value of type `Cmd σ`, built by one of five constructors:

```lean
inductive Cmd (σ : Type) where
  | skip
  | assign (f : σ → σ)
  | seq (c₁ c₂ : Cmd σ)
  | ite (t : σ → Bool) (c₁ c₂ : Cmd σ)
  | loop (t : σ → Bool) (body : Cmd σ)
```

`skip` does nothing. `assign f` replaces the state `s` by `f s`; with `f` written as `fun s => { s with fee := 500 }`, the update notation of {{lesson 02-01}}, it is the assignment `fee := 500`. `seq c₁ c₂` runs `c₁`, then `c₂`. `ite t c₁ c₂` runs `c₁` when the test `t` gives `true`, and `c₂` otherwise. `loop t body` is the while loop: "while `t`, run `body`".

Three of the five constructors hold other statements, so a program is a tree:

:::figure I2201 caption="What you're looking at: charge twice, as four lines of pseudocode and as the tree of Cmd constructors it is in Lean. Solid cards are statements; dashed boxes are Lean functions of the state." misread="a `Cmd` value does something when it is defined"

Defining `charge` builds this tree and runs nothing, the way defining a list runs nothing. A tree can be taken apart one constructor at a time, which is what every proof in this chapter will do.

:::familiar code
If you have written a parser or an interpreter, `Cmd` is an abstract syntax tree (AST): the data a parser produces and an interpreter walks. It has five node kinds, and the next section writes its interpreter.
:::

:::familiar math
If you have met formal languages in logic, `Cmd σ` is the set of terms built by five formation rules. Its meaning will be given by recursion on terms, the way the truth of a formula is defined by recursion on formulas.
:::

Look again at the dashed boxes at the leaves. The statements are data, but the expressions inside them, `s.amount * 3 / 100` or `s.fee > 500`, are ordinary Lean functions of the state. That split is deliberate. The statements are what this chapter reasons about: order, branches, loops. The arithmetic is Lean's own, so every fact you know about `Nat` keeps working inside a program.

A test must give a `Bool`, yet `s.fee > 500` is a proposition. Lean closes the gap by inserting `decide` ({{lesson 03-01}}), which turns a decidable proposition into a `Bool`.

The split has a name, deep and shallow embedding; `CONCEPTS.md` explains it.

### Meaning is a function

The second move says what each program does. Here is `exec`, the semantics of `Cmd`:

```lean
def exec {σ : Type} : Nat → Cmd σ → σ → Option σ
  | 0, _, _ => none
  | _ + 1, Cmd.skip, s => some s
  | _ + 1, Cmd.assign f, s => some (f s)
  | fuel + 1, Cmd.seq c₁ c₂, s =>
    match exec fuel c₁ s with
    | some s₁ => exec fuel c₂ s₁
    | none => none
  | fuel + 1, Cmd.ite t c₁ c₂, s => if t s then exec fuel c₁ s else exec fuel c₂ s
  | fuel + 1, Cmd.loop t c, s =>
    if t s then
      match exec fuel c s with
      | some s₁ => exec fuel (Cmd.loop t c) s₁
      | none => none
    else some s
```

Read it row by row. With a budget of 0, the answer is `none`, whatever the program. Every other row needs a budget of the form `fuel + 1` and keeps `fuel` for what comes after. `skip` gives back the state; `assign f` gives `f s`. `seq` runs its first part; if that gives `some s₁`, it runs the second part from `s₁`, and if it gives `none`, so does the whole. `ite` evaluates the test and runs one branch. `loop` evaluates the test: if it holds, it runs the body and then the whole loop again from the new state; if not, it stops with `some s`.

`exec` is a function defined by recursion, so a run is a computation, like `average 4 7` in {{lesson 01-03}}. The stepper in LAB unfolded these rows on `charge`, one frame per row. From the start state `big`, the first statement gives {{fact 22-hoare-triples/examples/ChargeRun#fee1 eval}}; from there the cap gives {{fact 22-hoare-triples/examples/ChargeRun#cap1 eval}}, and the total then gives {{fact 22-hoare-triples/examples/ChargeRun#total1 eval}}.

### Why a budget

If you picked "with no loop, nothing can run out" in commit a, you expected fuel to matter only for loops. It matters for every program, because `exec` has to handle every program, and some never stop. `demos/RunWithoutFuel.lean` has the same five statements and this function:

```lean
def run {σ : Type} : Cmd σ → σ → σ
  | Cmd.skip, s => s
  | Cmd.assign f, s => f s
  | Cmd.seq c₁ c₂, s => run c₂ (run c₁ s)
  | Cmd.ite t c₁ c₂, s => if t s then run c₁ s else run c₂ s
  | Cmd.loop t c, s => if t s then run (Cmd.loop t c) (run c s) else s
```

The cause, in one sentence: the loop row calls `run` on `Cmd.loop t c`, the very command it was given, so nothing gets smaller. Every other row calls `run` on a part of its command. Drawn as calls:

```text
run (Cmd.loop t c) s  →  run (Cmd.loop t c) (run c s)  →  run (Cmd.loop t c) …
     same command            same command again              and again
```

:::read-the-error 22-hoare-triples/demos/RunWithoutFuel
- Lean underlines the name `run` on line {{fact 22-hoare-triples/demos/RunWithoutFuel first_error_line}}: it refuses the whole definition, not one row.
- The message is the one from {{lesson 09-03}}: Lean could not show that the recursion ends. The line it quotes, `run (Cmd.loop t c) (run c s)`, is the loop row's call on the same command.
- `x✝` in the list of hypotheses is the function `run` itself, as Lean sees it while it checks the definition: a version you may call only on arguments that are smaller. Its long type spells out "smaller"; you can skip it. `h✝ : t s = true` says this is the branch where the test holds.
- The fix is the one from {{lesson 09-04}}: an extra argument that gets smaller at every call, the budget. The other way out from that lesson, `partial`, gives a function Lean can run but knows no equation for: you could run programs and prove nothing about them.
:::

:::fold Write something before opening: the message tries three arguments, one after another. Why does each one fail?
Lean first tries **structural recursion**: every call must be on a piece of one argument, the way a list function calls itself on the tail. `σ`, the state's type, never changes from call to call. The state `s` has a type that is not an inductive type, so it has no pieces. The command has pieces, but the loop row calls `run` on the whole command. Lean then tries a measure, the size of the command, and the goal at the end of the message, `False`, is what the needed decrease came to: a command smaller than itself.
:::

A program such as "while true, skip" has no final state, so no total function can return one for every program. `exec` returns `none` instead, when the budget is gone.

If you picked "three statements, one unit each", here is the catch. The **fuel** of `exec` is its first argument, a budget. Each statement keeps one unit and hands the rest to each of its parts, so the budget bounds how deep a run nests (for a loop, the number of passes), not time or cost. "To each" matters. A `seq` given 10 units keeps one and gives 9 to each part, so the budget is not a count of statements. Figure I2201b writes the budgets on the tree of `charge`:

:::figure I2201b caption="What you're looking at: the tree of charge with the budget each statement receives from a budget n, the deepest path marked; below, a loop whose every pass sits one level deeper." misread="the budget counts the statements a run executes"

In `charge`, the deepest path is `seq`, `seq`, `ite`, `assign`. On the large payment, `exec 3 charge big` gives {{fact 22-hoare-triples/examples/ChargeRun#fuel3 eval}} and `exec 4 charge big` gives {{fact 22-hoare-triples/examples/ChargeRun#fuel4 eval}}. A loop is different: its row calls itself with what it did not keep, one level deeper on each pass, so for a loop the budget bounds the number of passes.

More budget never changes an answer. `exec_mono` in `demos/TinyLang.lean` proves that a run that finishes with some budget finishes, in the same state, with every larger budget. So a program's final state does not depend on the budget you happened to pick, and `none` says only that this budget was too small.

:::lean src=chapters/22-hoare-triples/examples/ChargeRun.lean
`exec` is structurally recursive on the budget, so `decide` can run a closed program inside a proof: one with no variables left in it. It accepts the claim that a budget of 4 finishes the large payment, and refutes the claim that a budget of 2 does:

```lean
example : exec 4 charge big = some { amount := 50000, fee := 500, total := 50500 } := by
  decide
```

```lean
/--
error: Tactic `decide` proved that the proposition
  exec 2 charge big = some { amount := 50000, fee := 500, total := 50500 }
is false
-/
#guard_msgs in
example : exec 2 charge big = some { amount := 50000, fee := 500, total := 50500 } := by
  decide
```
:::

### A loop

The chapter's second program searches a batch of request IDs for a key, one cell at a time:

```lean
def search : Cmd SearchState :=
  Cmd.seq (Cmd.assign fun s => { s with i := 0, found := false })
    (Cmd.loop (fun s => s.i < s.arr.length ∧ s.found = false)
      (Cmd.ite (fun s => readAt s.arr s.i = s.key)
        (Cmd.assign fun s => { s with found := true })
        (Cmd.assign fun s => { s with i := s.i + 1 })))
```

The state has four fields: the list `arr`, the `key`, an index `i` and a flag `found`. The batch the runs search:

```lean
/-- A batch of request IDs. -/
def batch : List Nat := [4, 8, 15, 16, 23, 42]
```

`readAt arr i` reads cell `i`, counting from 0. Past the end it reads `0`, the default that `xs[i]!` returns there ({{lesson 12-03}}), without the panic message `xs[i]!` prints. In `batch`, cell 2 is {{fact 22-hoare-triples/examples/SearchRun#cell2 eval}} and the cell past the end reads {{fact 22-hoare-triples/examples/SearchRun#cell6 eval}}. The loop's test stops before `i` reaches the end, so the junk is never read here. The pinned runs, from `demos/TinyLang.lean`:

```lean
/-- info: some { arr := [4, 8, 15, 16, 23, 42], key := 16, i := 3, found := true } -/
#guard_msgs in
#eval exec 100 search { arr := batch, key := 16, i := 0, found := false }

/-- info: some { arr := [4, 8, 15, 16, 23, 42], key := 5, i := 6, found := false } -/
#guard_msgs in
#eval exec 100 search { arr := batch, key := 5, i := 0, found := false }
```

:::deeper Where `decide` goes
The loop's test, `s.i < s.arr.length ∧ s.found = false`, is a proposition too, and Lean inserts `decide` there as it did for the cap. `demos/TinyLang.lean` states that `search` equals the same tree with each test written as `decide (…)`, and `rfl` proves it (`search_loop_shape`): the two are one value.
:::

When the key is missing, the loop passes over every cell, and the budget has to pay for every pass. A budget of 5 gives {{fact 22-hoare-triples/demos/TinyLang#find3 eval}}; 8 gives {{fact 22-hoare-triples/examples/SearchRun#miss8 eval}}; 9 gives {{fact 22-hoare-triples/examples/SearchRun#miss9 eval}}. A longer batch needs a larger budget, which is why the pinned runs use 100.

:::fold Write something before opening: where does the 9 come from?
Count the levels on the deepest path of the run for key 5, from the top:

| Level | Statement on the path |
|---|---|
| 1 | the `seq` at the top, which hands the rest to the loop |
| 2–7 | the loop row that starts each of the six passes, one per cell of `batch` |
| 8 | the body of the sixth pass, an `ite` |
| 9 | the assignment `i := i + 1` inside it |

The row that finally finds the test false sits at level 8, beside the sixth pass's body, not below it. So 9 is the smallest budget that gives every leaf at least one unit. With a budget of 8, the assignment in the sixth pass is handed nothing, and the whole run is `none`.
:::

### Two programs, one meaning

Both halves below are the same move: write the program as a `Cmd`, let `exec` give its meaning, and compare that meaning with what you expected.

:::two-handed code name="the payment"
The small payment of 2000 cents runs through the `else` branch of the cap: the fee is 2000 * 3 / 100, below 500, so `skip` leaves it alone. `exec 10 charge` on it gives {{fact 22-hoare-triples/examples/ChargeRun#small eval}}. The rule in words predicted a fee of 3 percent and a total of the amount plus the fee; the run agrees, for this amount.
:::

:::two-handed math name="Euclid's loop"
Euclid's algorithm ({{lesson 09-03}}) as a loop: while `b ≠ 0`, replace the pair `(a, b)` by `(b, a % b)` (from `examples/EuclidLoop.lean`):

```lean
def euclid : Cmd Euclid :=
  Cmd.loop (fun s => s.b ≠ 0)
    (Cmd.assign fun s => { s with a := s.b, b := s.a % s.b })
```

The update reads every field from the old `s`, so this one assignment is `(a, b) := (b, a % b)`.

From `a = 1071` and `b = 462`, the run gives {{fact 22-hoare-triples/examples/EuclidLoop#run eval}}, and `Nat.gcd 1071 462` is {{fact 22-hoare-triples/examples/EuclidLoop#gcd eval}}. The loop agrees with the library on this pair. A claim about every pair needs another tool, the loop invariant of {{lesson 22-03}}: here it would be "the gcd of `a` and `b` never changes".
:::

Neither half is a proof. Each is a run, and a run tells you about the input it ran on.

:::paper
Why `exec 3 charge big` is `none`, by depth. The outer `seq` receives 3, keeps one unit, and hands 2 to each part. The fee assignment needs one unit, so it runs. The inner `seq` receives 2, keeps one, and hands 1 to the cap and 1 to the total. The cap is an `ite`: it keeps its unit, and the branch it runs receives 0. The fee is above 500 on this payment, so that branch is the assignment `fee := 500`, and with 0 units `exec` answers `none`. The inner `seq` passes the `none` on without running the total, and so does the outer one. Nothing in this argument counted statements; one path four levels deep was enough.
:::

:::not-proved
Nothing about `charge`, `search` or `euclid` is proved here. Every value in this lesson is a run: `#eval` and `decide` checked the start states written in the files, and say nothing about other amounts, batches or pairs. In the evidence table of {{lesson 12-05}}, they are the `#eval` row. `exec` is a model of running a program: its budget bounds nesting depth, a modelling choice, not time or memory on a real machine. And `charge` is a Lean value, not the code a payment service runs; nothing here checks that the two agree.
:::

:::from-code
`exec` is a tree-walking interpreter with a depth limit, like a recursion-depth guard. The difference is where it lives: it is a function in the logic, so the same definition you run with `#eval` is the one you will prove things about.
:::

:::from-math
`exec` is a big-step operational semantics with a step index (here the index bounds nesting depth). The meaning of a command is a partial function from states to states, undefined where the run never stops; Lean's functions are total, so the budget turns that one partial function into a family of total ones, one per budget, each answering `none` where its budget does not reach.
:::

## IN YOUR EDITOR

Open `chapters/22-hoare-triples/examples/ChargeRun.lean` and put the cursor at the end of line {{fact 22-hoare-triples/examples/ChargeRun#fuel3 line}}, the run of `charge` with a budget of 3. The Infoview shows {{fact 22-hoare-triples/examples/ChargeRun#fuel3 eval}}. Move to the next `#eval` line, with a budget of 4, and compare. Then change the `4` to `40`, predict what changes, look, and undo the change. There is no proof state to read in this lesson: its proofs are single `decide` steps.

Every exercise file of this chapter starts with a copy of the language, `Cmd`, `exec` and, from {{lesson 22-02}} on, `Triple`, `wp` and their rules, so that the file builds on its own. You can skip that part: your task starts at the first definition after it.

From the repository root, check this lesson's exercises:

```sh
./prove check 22-01
```

Every item starts in starter state: each `sorry` is a placeholder for what you write. The warm-up, for example, shows:

:::expected 22-hoare-triples/exercises/01-ex1-free-shipping/FreeShipping

## PRACTICE

**Warm-up** (`22-01-ex1`, about 5 minutes): write a checkout program in which shipping is free from 5000 cents up, then prove two runs of it with `decide`.

**Core, code** (`22-01-ex2`, about 8 minutes): write a loop that counts the requests in a batch whose latency is above a limit, and prove four runs, one of which must run out of budget.

**Core, math** (`22-01-ex2m`, about 8 minutes): write a loop that computes two to the power `n` by doubling, and prove four runs. Do either Core variant; both count.

**Read the state** (`22-01-st`, off the clock): read three runs of `charge` and `search` in the Infoview, answer three questions with numbers, and prove that a budget of 3 is too small for the small payment.

:::exercises

## EXPLAIN IT

Open `chapters/22-hoare-triples/NOTES.md` (run `./prove notes 22` first if it does not exist yet) and answer the three prompts under 22-01, about the runs you proved in the Core exercise (`countSlow` or `doubling`):

1. What I proved, and why the statement says what I meant.
2. Which hypothesis or definition, if changed, breaks it. (Think about the budget before you answer.)
3. What this proof does not establish.

Compare your answers with "22-01 check your explanation" in `chapters/22-hoare-triples/HINTS.md`.

## CARDS

```card
id: 22-01-a
q: What does `none` from `exec` mean, and why can it mean only that here?
a: The budget ran out before the program finished. A run that finishes always ends in a state, so there is no "nothing found" for `none` to stand for, unlike the bounded search of 09-04.
```

```card
id: 22-01-b
q: Why does Lean refuse an evaluator for while loops with no budget?
a: Its loop row calls itself on the same loop command, which is not smaller, so Lean finds no measure that decreases; and a loop that never stops has no final state to return. A budget that shrinks at every call makes the recursion structural.
```
