---
id: 02-06
title: Effects as values: `Option`, `Except`, `State` and `do`
minutes: 39
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: [do, ←, return, let, Id.run, Except, StateM, StateT σ (Except ε), ">>=", "(a, b)", pure, Option.bind, Except.ok, Except.error, get, set, modify, throw]
requires: []
lens: both
lab: none
figures: [I134, I148]
recall: [02-05-a, 02-03-a|02-00-a, 02-02-b|02-00-b]
skills: [abstraction, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back, from {{lesson 02-05}}, {{lesson 02-03}} and {{lesson 02-02}}; on the math fast lane, {{lesson 02-00}} taught the last two. This lesson leans on all three: a class gives many types one interface, a `match` takes a value apart constructor by constructor, and `Option` is an inductive type with two constructors, `some` and `none`. Recall is never required; the site shows only the cards that are due for you.

## COMMIT

A **config file** is a text file of settings that a program reads when it starts. This one holds lines such as `port=8080`: a **port** is the number a network program listens on. The program must **parse** each line, that is, turn its text into data: a key and a port number, or a message that says what is wrong. Two helper functions do one step each, and each step can fail:

- `splitKV line` cuts the line at `=`. With exactly one `=`, it returns `Except.ok (key, value)`. Otherwise it returns {{name Except.error}} with the message `"expected key=value: "` followed by the line.
- `parsePort s` reads the text `s` as a number. If it is a number below 65536, it returns {{name Except.ok}} with that number. Otherwise it returns {{name Except.error}} with `"not a number: "` followed by `s`, or with a message that the port is out of range.

How to read the type `Except String Nat`: `Except` takes two types, the type of the explanation (`String`) and the type of the result (`Nat`). A value of it is one of two things: `Except.ok n`, a result `n : Nat`, or `Except.error msg`, no result and a message `msg : String` that says why. The function below chains the two steps. Read `←` as "from" (type it as `\l`), and `×` as "times": `String × Nat` is the type of pairs of a string and a number (type it as `\x`).

```lean
def parseLine (line : String) : Except String (String × Nat) := do
  let (k, v) ← splitKV line
  let n ← parsePort v
  return (k, n)
```

```commit
id: a
kind: choice
prompt: The line has one `=`, so `splitKV "port=80x"` succeeds, with the key `"port"` and the value `"80x"`. What does `parseLine "port=80x"` return?
choice: x | `Except.ok ("port", 0)`, because the number that could not be read becomes 0, and the chain goes on. | misc=null-default
choice: y | Nothing, because `parsePort` raises an exception, which jumps out of `parseLine` before any value comes back. | misc=except-unwinds
choice: z | `Except.error "not a number: 80x"`, because the failed step's value becomes the value of the whole block. | correct
choice: w | An error that lists two problems, because the `return` line also fails, having no number to put in the pair. | misc=do-runs-later-steps
feedback: x | Nothing in `parseLine` mentions 0. A failed step has no number in it to pass on, and Lean will not invent one. If you want a default, you write it yourself, and the type shows it.
feedback: y | Your model gets two things right: the steps after the failure are skipped, and the first error is what the caller gets. The differences are in how. `Except.error` is a constructor, as `none` is: `parsePort` returns an ordinary value, named in its type, and `parseLine` receives it and hands it on as its own value. No stack unwinds, and the caller must handle the error, because the type says one can come back.
feedback: z | Right. The first step succeeded, the second returned an error, and the `do` block returned that error as its own value. The `return` line never ran.
feedback: w | After a failed step the rest of the block does not run, so the `return` line never gets the chance to fail. The block's value is the first error, unchanged.
```

Now a computation that keeps a count, with no variable that changes. First by hand. `Unit` is the type with one value, written `()` and read "unit": the result of a step that has nothing to report. A step that adds one to a count is a function from the count before to a pair, (result, count after), from `demos/StateCounter.lean`:

```lean
/-- By hand: a step is a function from the count before to a pair, (result, count after). -/
def tickByHand (n : Nat) : Unit × Nat := ((), n + 1)
```

Running three such steps in a row means taking the count out of each pair and handing it to the next step, by hand. That chore is what `StateM` does for you. How to read `StateM Nat Nat`: a computation that carries a state of type `Nat` (the first `Nat`, here the count) from step to step and ends with a result of type `Nat` (the second). `modify f` replaces the count by `f` applied to it, and `get` reads the count:

```lean
/-- One step: add one to the count. -/
def tick : StateM Nat Unit := modify (fun n => n + 1)

/-- Three steps, then read the count. -/
def countThree : StateM Nat Nat := do
  tick
  tick
  tick
  let n ← get
  return n
```

```commit
id: b
kind: choice
prompt: `countThree.run 0` runs the block from the count 0 and returns a pair: the block's result, then the final count. Which pair?
choice: x | `(0, 0)`, because nothing can change without a variable that changes, so the count stays where it started. | misc=M90
choice: y | `(3, 3)`, because each `tick` hands the next count to the step after it, and `get` reads the last one. | correct
choice: z | An error, because keeping a count from one step to the next needs memory outside the function, which means input and output. | misc=M90
choice: w | `(3, 0)`, because `get` sees the ticks, but the count itself lives in hidden memory and is reset when the block ends. | misc=M90
feedback: x | Each `tick` does not change a variable. It hands the next count to the step after it, as `tickByHand` returns a new number. Three ticks hand on three new counts.
feedback: y | Right. The result is the count that `get` read, and the final count is the same 3.
feedback: z | Nothing here reads a file, a screen or a clock. The count travels as an ordinary value from each step to the next, inside Lean, and Lean accepts the file as it is.
feedback: w | There is no hidden memory to reset. The count is part of the value each step hands on, and `run` returns the last one next to the result.
```

## LAB

Open the lesson's two files in the Lean playground, with nothing installed. The config parser:

{{live 02-data-you-define/examples/ConfigParser}}

and the number theory, which the math half of REASON reads:

{{live 02-data-you-define/examples/EuclidLog}}

`ConfigParser.lean` writes `parseLine` twice: once with `do`, and once by hand, with a `match` after every step (`parseLineByHand`). Predict each line, then run them:

| Line | Your prediction |
|---|---|
| `#eval parseLine "port=8080"` | |
| `#eval parseLine "port8080"` | |
| `#eval parseLine "port=80x"` | |
| `#eval parseLine "port=70000"` | |
| `#eval parseLineByHand "port=8080"` | |
| `#eval parseLineByHand "port=80x"` | |

:::fold Write something before opening: your predictions, then compare with what Lean printed
| Line | Lean prints |
|---|---|
| `#eval parseLine "port=8080"` | {{fact 02-data-you-define/examples/ConfigParser#good eval}} |
| `#eval parseLine "port8080"` | {{fact 02-data-you-define/examples/ConfigParser#noEquals eval}} |
| `#eval parseLine "port=80x"` | {{fact 02-data-you-define/examples/ConfigParser#badNumber eval}} |
| `#eval parseLine "port=70000"` | {{fact 02-data-you-define/examples/ConfigParser#tooBig eval}} |
| `#eval parseLineByHand "port=8080"` | {{fact 02-data-you-define/examples/ConfigParser#handGood eval}} |
| `#eval parseLineByHand "port=80x"` | {{fact 02-data-you-define/examples/ConfigParser#handBadNumber eval}} |

Every line comes back with a value, and every failure comes back with the message of the step that failed.
:::

The course also pins these answers in demo files, where `#guard_msgs` fails the build if Lean ever prints something else. From `demos/OptionExcept.lean`:

```lean
/-- info: Except.error "not a number: 80x" -/
#guard_msgs in
#eval parseLine "port=80x"
```

Now follow the count of commit b. `demos/StateCounter.lean` runs each step of `countThree` on its own, from the count it receives. The block starts from the count 0. Fill in the count each later step receives, and the pair each step returns, before you open the fold:

| Step | Count in | Your prediction: (result, count out) |
|---|---|---|
| 1. `tick` | 0 | |
| 2. `tick` | | |
| 3. `tick` | | |
| 4. `let n ← get` | | |
| 5. `return n` | | |

:::fold Write something before opening: your five pairs, then compare with what Lean printed
| Step | Count in | (result, count out) |
|---|---|---|
| 1. `tick` | 0 | {{fact 02-data-you-define/demos/StateCounter#tick0 eval}} |
| 2. `tick` | 1 | {{fact 02-data-you-define/demos/StateCounter#tick1 eval}} |
| 3. `tick` | 2 | {{fact 02-data-you-define/demos/StateCounter#tick2 eval}} |
| 4. `let n ← get` | 3 | {{fact 02-data-you-define/demos/StateCounter#get3 eval}} |
| 5. `return n` | 3 | {{fact 02-data-you-define/demos/StateCounter#return3 eval}} |

Each row's count out is the next row's count in; that hand-off is what the `do` block does for you. The whole block, run from 0: {{fact 02-data-you-define/demos/StateCounter#countThree0 eval}}.
:::

The same demo pins the whole block, started at 0 and at 10:

```lean
/-- info: (3, 3) -/
#guard_msgs in
#eval countThree.run 0

/-- info: (13, 13) -/
#guard_msgs in
#eval countThree.run 10
```

:::reveal a
"`Except.error "not a number: 80x"`" is right, as the pinned line shows. `splitKV "port=80x"` returned {{fact 02-data-you-define/examples/ConfigParser#splitBadNumber eval}}, so the chain went on to `parsePort "80x"`. That returned an {{name Except.error}}, and the block's value is that error. The `return` line did not run, so no pair was built. If you expected an exception, half of your picture holds: the later steps were skipped, and the first error is what came back. What differs is that the error is an ordinary value, named in the type of `parseLine`, that the caller receives and must handle; nothing jumped out of anything.
:::

:::reveal b
"`(3, 3)`" is right. The fold's table shows the count handed from step to step, and the second pin runs the same block from a larger start. The first number is what the block returned with `return n`, after `get` read the count. The second is the count at the end, which `run` hands back too.
:::

:::preview how splitKV and parsePort are written
Read, do not write yet. These two helpers, from `demos/OptionExcept.lean`, use three library tools for text that the course has not taught:

```lean
/-- Read a port number, or say why it is not one. -/
def parsePort (s : String) : Except String Nat :=
  match s.toNat? with
  | some n => if n < 65536 then Except.ok n else Except.error s!"port {n} is out of range"
  | none => Except.error s!"not a number: {s}"

/-- Split `key=value` into its two sides, or say why the line has another shape. -/
def splitKV (line : String) : Except String (String × String) :=
  match line.splitOn "=" with
  | [k, v] => Except.ok (k, v)
  | _ => Except.error s!"expected key=value: {line}"
```

`s.toNat?` reads text as a number and returns an `Option Nat`: `none` when the text is not a number. `s!"…"` builds a string with the values in braces filled in. `line.splitOn "="` cuts the line at every `=` into a list of pieces; the row `[k, v]` matches a list of exactly two pieces, and the row `_` (read "anything") matches every other list. In the exercises these helpers are supplied; you only chain them.
:::

## REASON

:::misconception M90 src=chapters/02-data-you-define/demos/StateCounter.lean
If you picked `(0, 0)`, `(3, 0)` or "an error" in commit b, you read `do` as imperative code: a list of commands that change memory, so a count needs a variable that changes, or input and output. In Lean a `do` block is an expression whose value is built from the values of its steps. `StateM` keeps a count with no memory at all: each step receives the count and hands on the next one. Nothing in this lesson reads or writes anything outside Lean.
:::

### Failure is a value

Some computations have no answer for some inputs. Division by zero is the classic one. In many languages it crashes the program or throws an **exception**: a signal that stops the current function and jumps to whatever code was set up to handle it. Lean's `/` on natural numbers picks an answer instead: `7 / 0` is {{fact 01-values-types-functions/demos/FloorDivision#divZero eval}} (chapter 01 pins it in `demos/FloorDivision.lean`). That keeps `/` total, and it hides the problem from the caller. A division that wants the caller to notice says so in its type:

```lean
/-- Divide, or give `none` when the divisor is zero. Division of natural numbers rounds down. -/
def safeDiv (a b : Nat) : Option Nat := if b == 0 then none else some (a / b)
```

`safeDiv 100 5` is {{fact 02-data-you-define/examples/DivideTwice#divides eval}} and `safeDiv 100 0` is {{fact 02-data-you-define/examples/DivideTwice#byZero eval}}. Both are ordinary values of type `Option Nat`. `Option α` says "a result, or none". `Except ε α` says "a result, or none, and here is why": `Except.ok a` holds a result of type `α`, and `Except.error e` holds an explanation of type `ε`, often a `String`.

:::figure I134 caption="What you're looking at: a chain of three steps. Each step forks into a result, which goes on to the next step, or an error, which goes straight to the end as the chain's value." misread="errors need exceptions"

:::familiar code
If you know nullable references, `none` looks like `null`, the "no object here" value that many languages allow in any variable, and that crashes a program that uses it. The difference is in the type. An `Option Nat` is not a `Nat`, so you cannot reach the number inside without saying what happens when there is none: a `match` with a row for each constructor. The check you forget in other languages is one Lean makes you write.
:::

Chaining two such steps by hand means looking at each result before the next step. `DivideTwice.lean` divides twice and adds the two quotients:

```lean
/-- Two divisions in a row, by hand: look at each result before the next step. -/
def twoStepsByHand (a b c : Nat) : Option Nat :=
  match safeDiv a b with
  | none => none
  | some x =>
    match safeDiv x c with
    | none => none
    | some y => some (x + y)
```

Each row starts with `|`, read "the case", and `=>` is read "gives". After each step comes a `match` with the same two rows: `none` gives `none`, and `some x` gives "go on with `x`". A third step would add a third copy. When a shape repeats, name it. The library calls it {{name Option.bind}}: give it a first result and a function for the rest of the chain, and it does the looking.

```lean
/-- info: Option.bind : Option Nat → (Nat → Option Nat) → Option Nat -/
#guard_msgs in
#check (Option.bind : Option Nat → (Nat → Option Nat) → Option Nat)
```

Read the type from left to right: a first result that may be missing, a function that turns a number into the next result, and the result of the whole chain. With it, the two divisions read as one chain:

```lean
/-- The same chain with `Option.bind`: it does the looking for you. -/
def twoStepsBind (a b c : Nat) : Option Nat :=
  Option.bind (safeDiv a b) (fun x =>
    Option.bind (safeDiv x c) (fun y =>
      some (x + y)))
```

`twoStepsBind 100 5 2` is {{fact 02-data-you-define/examples/DivideTwice#bindOk eval}}, the same as `twoStepsByHand 100 5 2`, which is {{fact 02-data-you-define/examples/DivideTwice#handOk eval}}.

:::fold Write something before opening: in twoStepsByHand, where exactly is the second division skipped when the first one fails?
In the row `| none => none` of the outer `match`. That row gives its answer without mentioning `safeDiv x c`, so the second division is never computed. There is not even an `x` to divide: `x` exists only in the row `some x`. "The later steps never run" is not a rule someone added; it is what this `match` does. {{name Option.bind}} contains the same `match`.
:::

### `do` is notation for the chain

Nested {{name Option.bind}} calls are correct and hard to read. `do` writes the same chain as a list of steps:

```lean
/-- Two divisions in a row; the second needs the first's result. -/
def twoSteps (a b c : Nat) : Option Nat := do
  let x ← safeDiv a b
  let y ← safeDiv x c
  return x + y
```

Read `let x ← safeDiv a b` as "let x be the result from `safeDiv a b`". A pattern can stand where `x` stands: in `parseLine`, `let (k, v) ← splitKV line` names both parts of the pair at once. If there is a result, the block goes on with `x` naming it. If there is none, the whole block's value is that failure, and the later lines never run. `return v` ends the block with `v` as a success: `some v` here, `Except.ok v` for `Except`. The demo pins all three cases:

```lean
/-- info: some 30 -/
#guard_msgs in
#eval twoSteps 100 5 2

/-- info: none -/
#guard_msgs in
#eval twoSteps 100 0 2

/-- info: none -/
#guard_msgs in
#eval twoSteps 100 5 0
```

The two `none` lines look the same, but their stories differ: in the first, the second division never ran; in the second, it ran and failed.

Lean reads each `←` in a `do` block as a call of bind, with the rest of the block as the function; the Lean reference describes the translation in [Functors, Monads and `do`-Notation](https://lean-lang.org/doc/reference/4.36.0/Functors___-Monads-and--do--Notation/).

:::deeper bind as an operator: >>=
Lean also writes bind as an operator: `m >>= f`, read "m bind f", passes the result of `m` to `f`. `demos/OptionExcept.lean` writes the config chain twice, with `do` and with `>>=`, and the two give the same answers on the lines it tries:

```lean
/-- The same chain, written with `>>=` instead of `do`. -/
def parseLineBind (line : String) : Except String (String × Nat) :=
  splitKV line >>= fun (k, v) => parsePort v >>= fun n => pure (k, n)
```

```lean
/-- info: Except.error "not a number: 80x" -/
#guard_msgs in
#eval parseLineBind "port=80x"
```

`fun (k, v) => …` names both parts of the pair at once, as `let (k, v) ← …` does in `parseLine`, and `pure (k, n)` is what `return (k, n)` stands for.
:::

Why does `do` work for both `Option` and `Except`? Because of {{lesson 02-05}}: `Monad` is a class, an interface with two operations. `pure v` wraps a value as a success with no effect, which is what `return` uses. `bind` passes a result on, or stops. Each type supplies its own instance.

:::deeper which instances: #synth Monad
`#synth`, from {{lesson 02-05}}, names the instance Lean finds for each type (from `demos/OptionExcept.lean`):

```lean
/-- info: instMonadOption -/
#guard_msgs in
#synth Monad Option

/-- info: Except.instMonad -/
#guard_msgs in
#synth Monad (Except String)
```
:::

:::figure I148 caption="What you're looking at: what bind does with one step's value. A result goes on to the rest of the chain; a stop skips the rest and becomes the chain's value. A state rides along with each result." misread="monads are about input and output"

So a "monad" is something you have now used with `Option` and with `Except`: a type with `pure` and `bind`. One more word for `Except`: `throw e` is the error `e` as a step, so a `do` block can stop on purpose. Inside `do`, an `if` with no `else` runs its step only when the test holds, and otherwise the block goes on (from `demos/OptionExcept.lean`):

```lean
/-- `throw e` is a step that stops the chain on purpose, with the error `e`. Inside `do`, an `if`
with no `else` runs its step only when the test holds; otherwise the block goes on. -/
def needPositive (n : Nat) : Except String Nat := do
  if n == 0 then throw "zero is not allowed"
  return n

/-- info: Except.error "zero is not allowed" -/
#guard_msgs in
#eval needPositive 0

/-- info: Except.ok 7 -/
#guard_msgs in
#eval needPositive 7
```

### State is a value too

`StateM σ α` is the monad of a computation that carries a state of type `σ` (read "sigma") from step to step and ends with a result of type `α`. Picture a value of it as `tickByHand` was: a function from a starting state to a pair, the result and the final state. `run` supplies the starting state, which is why commit b came back as a pair. Here are the three ticks of `countThree` written by hand, with the count passed along explicitly, from `demos/StateCounter.lean`:

```lean
/-- Three steps by hand: each step's count goes into the next step. -/
def countThreeByHand (n0 : Nat) : Nat × Nat :=
  let (_, n1) := tickByHand n0
  let (_, n2) := tickByHand n1
  let (_, n3) := tickByHand n2
  (n3, n3)
```

The `bind` of `StateM` does what `countThreeByHand` does with `n1`, `n2` and `n3`: it passes on a step's result, and the state that step handed back, to the next step. `modify` makes a new state from the old one, `get` reads it, and `set s` replaces it. The LAB's table followed `countThree.run 0` step by step. No step changed anything; each built a new pair and passed it on.

:::deeper a budget that can run out: two ways to stack the layers
`StateT Nat (Except String)` carries a count, as `StateM Nat` does, and each step can also fail, as in `Except String`. `ExceptT String (StateM Nat)` stacks the same two layers the other way round. The order of the layers decides what an error leaves you with. `demos/BudgetLayers.lean` unfolds both types and runs the same four-step budget in each. `≥` is read "is at least" (typed `\ge`), so `step` throws once the count reaches 3:

```lean
/-- One step that may fail: at most three steps are allowed. -/
def step : StateT Nat (Except String) Unit := do
  let n ← get
  if n ≥ 3 then throw "budget exhausted"
  set (n + 1)

/-- Four steps. -/
def four : StateT Nat (Except String) Unit := do
  step
  step
  step
  step

/-- The same step with the layers the other way round. -/
def stepKeepCount : ExceptT String (StateM Nat) Unit := do
  let n ← get
  if n ≥ 3 then throw "budget exhausted"
  set (n + 1)

/-- Four steps, layers the other way round. -/
def fourKeepCount : ExceptT String (StateM Nat) Unit := do
  stepKeepCount
  stepKeepCount
  stepKeepCount
  stepKeepCount
```

The types unfold to plain functions, and the two runs from the count 0 give:

```lean
-- A state over failure: a function from the count to either an error, or a (result, count) pair.
example : StateT Nat (Except String) Unit = (Nat → Except String (Unit × Nat)) := rfl

-- Failure over a state: a function from the count to a pair (either an error or a result, count).
example : ExceptT String (StateM Nat) Unit = (Nat → Except String Unit × Nat) := rfl
```

```lean
/-- info: Except.error "budget exhausted" -/
#guard_msgs in
#eval four.run 0

/-- info: (Except.error "budget exhausted", 3) -/
#guard_msgs in
#eval fourKeepCount.run.run 0
```

Read the first type: from the count to an `Except` whose success case is the (result, count) pair. The error case has no slot for the count, so an error replaces the whole pair, and the count is lost. With the layers the other way round, the pair is on the outside, and the count comes back next to the error.
:::

:::deeper the smallest monad: Id.run
`Id` has no effect: its bind passes the value on. {{name Id.run}}, followed by `do`, runs a block of named steps, where `let x := e` (no arrow) names a value that cannot fail:

```lean
/-- A `do` block with no effect at all, run with `Id.run`. -/
def noEffects : Nat := Id.run do
  let x := 3
  let y := x * 2
  return x + y
```

`noEffects` evaluates to {{fact 02-data-you-define/demos/OptionExcept#noEffects eval}} in `demos/OptionExcept.lean`. It looks like imperative code, and it is an expression. Two forms that look even more imperative, `let mut` and `for` loops, are notation too, and chapter 20 shows what they stand for.
:::

### Two chains, side by side

:::two-handed math name="the Euclid log"
Euclid's algorithm computes the greatest common divisor: if b = 0 the answer is a; otherwise it is the answer for (b, a mod b), where `a % b` is the remainder of a divided by b. The remainder is not a piece of `b` in the sense of {{lesson 02-03}} (or {{lesson 02-00}}), so the recursion is not structural. A step budget `fuel` makes it structural: each call has one less step left. `EuclidLog.lean` keeps a count of the steps in a `StateM`:

```lean
def gcdCount (fuel a b : Nat) : StateM Nat Nat :=
  match fuel with
  | 0 => pure a
  | k + 1 => do
    modify (fun n => n + 1)
    if b == 0 then return a else gcdCount k b (a % b)
```

The pattern `k + 1` fits every natural number above 0 and names the one before it `k`: it is the constructor `Nat.succ k` of {{lesson 02-02}} (or {{lesson 02-00}}) written as a sum, so `| 0 => … | k + 1 => …` is a match on `Nat`'s two constructors (`demos/NatPatterns.lean` checks `k + 1 = Nat.succ k` by `rfl`). `(gcdCount 20 252 105).run 0` is {{fact 02-data-you-define/examples/EuclidLog#count252 eval}}: the gcd, then the count, well inside the budget.

Fuel has a cost, and it contradicts this lesson's thesis that failure is a value. With fuel 0 the first row returns `a` as if it were the answer: a junk value, with no sign that the budget ran out. With too little fuel, Euclid from (252, 105) stops early:

| Call | fuel | (a, b) | What happens |
|---|---|---|---|
| 1 | 2 | (252, 105) | b is not 0, so go on with (105, 42) |
| 2 | 1 | (105, 42) | b is not 0, so go on with (42, 21) and fuel 0 |

and the call with fuel 0 returns 42: `(gcdCount 2 252 105).run 0` is {{fact 02-data-you-define/examples/EuclidLog#shortFuel eval}}, a wrong gcd. Fuel b + 1 is always enough, because b strictly decreases at each step and the calls stop at b = 0; Lamé's theorem gives a far smaller bound, logarithmic in b (at most five division steps per decimal digit of b), so 20 is enough for every b below 1000. An `Option` or `Except` result for "out of fuel" would make the failure visible; chapter 09 replaces fuel with a proof that the recursion ends. In the exercise `02-06-ex2m` the state is a log of the pairs instead, and Euclid from (252, 105) leaves this trail (`demos/GcdTrace.lean`):

```lean
/-- info: (21, [(252, 105), (105, 42), (42, 21), (21, 0)]) -/
#guard_msgs in
#eval (gcdSteps 20 252 105).run []
```
:::

:::two-handed code name="the config parser"
`parseLineByHand` in `ConfigParser.lean` is the config chain with a `match` after every step:

```lean
def parseLineByHand (line : String) : Except String (String × Nat) :=
  match splitKV line with
  | Except.error e => Except.error e
  | Except.ok (k, v) =>
    match parsePort v with
    | Except.error e => Except.error e
    | Except.ok n => Except.ok (k, n)
```

It is `twoStepsByHand` again, with `Except.error e` where `none` was. The `do` version, `parseLine`, gives the same answers on the lines the file tries. Now look at three lines nobody planned for:

| Line | Lean prints |
|---|---|
| `#eval parseLine "=80"` | {{fact 02-data-you-define/examples/ConfigParser#emptyKey eval}} |
| `#eval parseLine "port==80"` | {{fact 02-data-you-define/examples/ConfigParser#doubleEquals eval}} |
| `#eval parseLine "port = 80"` | {{fact 02-data-you-define/examples/ConfigParser#spaces eval}} |

An empty key is accepted. Two `=` make three pieces, so the line is refused. Spaces stay part of the text, so `" 80"` is not a number. Each answer follows from the code; whether it is what the service wants is a decision the type cannot make. The code exercise, `02-06-ex2`, adds a check for the empty key.
:::

Both chains have the same shape: steps that may stop, joined by bind, with the reason for a stop carried as a value to the end.

:::deeper a search that can come back empty
A search can fail too. Chapter 00's polynomial n² + n + 41 gives primes for a long run of inputs. In `EuclidLog.lean`, `euler n` computes it and `isPrime` tests a number by trying every divisor. `searchFrom` tries inputs in order and returns the first one whose value is not prime, or `none` when its budget runs out first:

```lean
def searchFrom (fuel n : Nat) : Option Nat :=
  match fuel with
  | 0 => none
  | k + 1 => if isPrime (euler n) then searchFrom k (n + 1) else some n
```

Below 40 the search returns {{fact 02-data-you-define/examples/EuclidLog#below40 eval}}; below 50, {{fact 02-data-you-define/examples/EuclidLog#below50 eval}}. Chained in a `do` block with a second search, for the smallest factor, the answer below 50 is {{fact 02-data-you-define/examples/EuclidLog#factor50 eval}}: 40 ⋅ 40 + 40 + 41 = 41 ⋅ 41. Below 40 the chain is {{fact 02-data-you-define/examples/EuclidLog#factor40 eval}}, because its first search found nothing. That `none` is not a proof that no witness exists: it says nothing about inputs beyond the bound. Here, unlike `gcdCount`, running out of fuel gives `none`, a visible failure.
:::

:::from-code
`Except String α` is the `Result` type of Rust, Swift or Kotlin, and Haskell's `Either`. Rust's `?` operator is close to `←` on `Except`: `let n = parse_port(v)?;` returns the error early or binds the number. Where the analogy with exceptions breaks: no control leaves the expression. There is no stack to unwind and no handler to find; the error is the returned value, and its type is in the signature, so a caller cannot forget that a function can fail.
:::

:::from-math
`safeDiv` is a partial function, division undefined at 0, made total by enlarging its codomain from `Nat` to `Option Nat`: the new value `none` stands for "undefined". Bind is then how such functions compose: `g` after `f` is defined at `x` when `f x` is defined and `g` is defined at its value. `Except` adds a reason to "undefined", and `StateM σ` turns a function `α → β` into one that also threads a state, `α × σ → β × σ`.
:::

:::deeper Composition of partial functions, and the monad laws
Write `f : α → Option β` and `g : β → Option γ`. Their composite is `fun a => f a >>= g`, of type `α → Option γ`. This is called Kleisli composition, and for `Option` it is exactly composition of partial functions. The function `pure : α → Option α` (here, `some`) plays the identity. Three laws make the composition behave like ordinary composition: `pure` is a left and a right identity, and the composition is associative. For `Option` each law is a short case analysis on `some` and `none`, a proof by cases of the kind chapter 05 starts. Monads in this sense came to programming from category theory through Moggi's "Notions of computation and monads" (1991) and Wadler's "Monads for functional programming" (1995). Lean does not check the laws when an instance is declared. The core library states them as a separate class, `LawfulMonad`, and proves them for its own monads, `Option`, `Except` and `StateT` among them.
:::

What does all this tell you about a function such as `parseLine`? The table in LAB, and every hidden check in today's exercises, are tests: each covers the input it tries and nothing else. The lines `"=80"` and `"port = 80"` were found by asking which input nobody planned for, not by any test that already existed. The types tell you more than tests do in one respect: every caller of `parseLine` must handle {{name Except.error}}, for every input, because the type says a failure can come back. Real input and output, such as reading the line from a file, needs one more monad, `IO`, which {{lesson 09-06}} uses with the same `do`.

:::not-proved
The exercises end in a green check from hidden `#guard` checks, which establish the behaviour of your function on the inputs they try, and on no others: they say nothing about the next config line, and nothing about whether the function does what the service intends. The axiom list that `./prove check` prints for `ConfigParser.lean`, {{fact 02-data-you-define/examples/ConfigParser axioms}}, comes from the library's string functions `splitOn` and `toNat?`, whose proofs use these standard axioms. They do not change what the program computes, and this file proves no theorem that could depend on them.
:::

## IN YOUR EDITOR

Open `chapters/02-data-you-define/examples/ConfigParser.lean` and put the cursor at the end of the line `#eval parseLine "port=80x"` (line {{fact 02-data-you-define/examples/ConfigParser#badNumber line}}). The Infoview shows {{fact 02-data-you-define/examples/ConfigParser#badNumber eval}}. Change `80x` to `8x0`, predict the answer, and look; then undo the change.

From the repository root, check this lesson's exercises:

```sh
./prove check 02-06
```

All three start in starter state: each `sorry` is a placeholder for the body you write. To check the lesson's example file on its own, run `./prove check chapters/02-data-you-define/examples/ConfigParser.lean`. You should see:

:::expected 02-data-you-define/examples/ConfigParser

The list of axioms at the end belongs to a file that proves no theorem; REASON's last box says where it comes from, and {{lesson 03-03}} explains what such a list records.

## PRACTICE

**Warm-up** (`02-06-ex1`, about 5 minutes): chain three divisions with `do` and `←`, so that any division by zero gives `none`.

**Core**, one of two (about 8 minutes each):

- `02-06-ex2` (code): write `parseLine` with `do`, and add the check this lesson's version lacks: an empty key is an error.
- `02-06-ex2m` (math): write Euclid's algorithm with a log of every pair it visits, kept in a `StateM`. Logging a pair is a `modify` that adds it to the end of the list with `++`, read "append".

Each file supplies the helpers; you write the body of one function. Write each constructor with its type's name, {{name Except.error}}, as this lesson does.

:::exercises

## EXPLAIN IT

Open `chapters/02-data-you-define/NOTES.md` (run `./prove notes 02` first if it does not exist yet) and answer the three prompts under 02-06, about `parseLine` in `examples/ConfigParser.lean`, in the order of the prompts:

1. What this code computes, in my own words.
2. On which inputs it might surprise me. (Try `"port==80"` and `"=80"` before you answer.)
3. What a test of it can and cannot tell me.

Then open "02-06 check your explanation" in `chapters/02-data-you-define/HINTS.md`.

## CARDS

```card
id: 02-06-a
q: A do block over Option has a step that returns none. What does the block return?
a: none; the later steps never run.
```

```card
id: 02-06-b
q: Where does StateM keep its state?
a: In the values passed from step to step; run returns the result with the final state.
```
