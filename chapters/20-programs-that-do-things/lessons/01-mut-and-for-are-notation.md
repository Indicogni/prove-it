---
id: 20-01
title: "`mut` and `for` are notation"
minutes: 40
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: ["let mut", "for … in … do", forIn, ForIn, ForInStep, ForInStep.yield, ForInStep.done, List.forM, s!]
requires: []
lens: both
lab: evaluation-stepper
lab_model: 20-programs-that-do-things/examples/LoopSteps
figures: [I70, I148]
recall: [02-06-b, 02-06-a, 09-06-a]
skills: [abstraction, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: where `StateM` keeps its state ({{lesson 02-06}}), what a `do` block over `Option` does when a step gives `none` (also {{lesson 02-06}}), and how to read an element of an array ({{lesson 09-06}}). The first is today's whole idea. `StateM` kept a count with no variable that changes: each step received the count and handed on the next one. A loop with `let mut` works the same way, and this lesson shows it.

## COMMIT

This lesson runs on the operations side of a small web service. Every request the service answers is a line in its **access log**, with the size of the response in bytes. The chapter's hook adds those sizes up with two forms you have not written yet:

```lean
def sumArr (a : Array Nat) : Nat := Id.run do
  let mut s := 0
  for x in a do s := s + x
  return s
```

Here is the question this lesson answers. A proof talks about values, and a value never changes: `3 + 4` is 7 now and later. Yet this loop seems to change `s` on every pass. How can a proof say anything about a variable that changes? Before you can prove a loop correct, you need to know what Lean made of it.

`let mut s := 0` is read "let mutable s be 0": it declares a name you may assign again in the same `do` block. Inside that block, `s := s + x` is read "s becomes s plus x". `for x in a do …` is read "for each x in a, do …": it runs the code after `do` once for each element of the array `a`, first to last. One run of that code is a **pass**. `#[3, 4, 5]` is an array literal, and `sumArr #[3, 4, 5]` is {{fact 20-programs-that-do-things/examples/LoopSteps#hook eval}}.

The first question is about a function that reads a `let mut` name. It is from `demos/MutIsRebinding.lean`. `fun (_ : Unit) => x` is a function that takes the unit value `()` and returns `x`, so `readX ()` calls it:

```lean
def captured : Nat := Id.run do
  let mut x := 1
  let readX := fun (_ : Unit) => x
  x := 100
  return readX ()
```

```commit
id: a
kind: choice
prompt: `captured` builds a function `readX` that reads `x`, then assigns 100 to `x`, then calls `readX`. What does `#eval captured` print?
choice: x | 100: the function reads x when it is called, and x is 100 by then. | misc=M58
choice: z | An error: once a function has read a mutable variable, Lean refuses to assign to it. | misc=closure-blocks-mut
choice: y | 1: the function holds the value x had when the function was built. | correct
feedback: x | You pictured `x` as one box: `x := 100` puts a new number in it, and `readX` looks into the box when it is called. Python and JavaScript work that way, because there a function built inside another one shares the variable itself. Lean's `x := 100` makes a new value under the old name; `readX` was built from the value before it.
feedback: y | Right. `readX` was built from the value 1. The line `x := 100` introduces a new value named `x` for the lines after it, and `readX` does not mention those lines.
feedback: z | Some languages do refuse this; Rust, for one, rejects an assignment while a closure still borrows the variable. Lean refuses an assignment only when the name was not declared with `let mut`, or when the assignment sits outside the `do` block that declared it (`demos/CannotMutate.lean`). Here `x` was declared with `let mut`, and `x := 100` is one of the block's own steps, so it compiles.
```

The second question is about an early `return` inside a loop. `firstOver lim xs` returns the first response size in `xs` above the limit `lim`, from `demos/LoopExits.lean`:

```lean
def firstOver (lim : Nat) (xs : Array Nat) : Option Nat := Id.run do
  for x in xs do
    if x > lim then return some x
  return none
```

```commit
id: b
kind: number
prompt: `firstOver 100 #[3, 250, 7, 400]` returns `some n`. What is `n`?
answer: {{fact 20-programs-that-do-things/examples/LoopSteps#first eval}}
band: exact | Right: the first size above 100. The `return` ends the whole function at that element.
band: close | Close, but the answer is one of the array's elements, unchanged. Look for the first one above 100.
band: low | Too small. 3 and 7 are not above 100. If you thought of 0 or `none`, you let the loop finish and the line after it answer; `return` inside the loop ends the whole function. | misc=return-leaves-loop-only
band: high | Too large: no single element is that big. If you added up the sizes above 100, you let the loop visit every element; the `return` stops it at the first match. | misc=loop-visits-every-element
band: other | If you said 400, you kept looking after the first match, as if the loop ran to the end and kept the last one. `return` stops the loop at the first size above 100. | misc=loop-visits-every-element
```

## LAB

:::lab evaluation-stepper model=20-programs-that-do-things/examples/LoopSteps caption="What you're looking at: sumArr #[3, 4] and firstOver 100 #[3, 250, 7], one unfolding or one pass of the loop per frame, from a short form of what #print shows to the value. Lean checked neighbouring frames by rfl."
Step through the sum first. At each frame, say what the loop's state is before you press Next. Then step through the search, and find the frame where the loop stops. In the search, `overBody 100` is the loop body of `firstOver 100`, written out by hand in `examples/LoopSteps.lean` so that the frames stay short.
:::

Each frame is one unfolding or pass, written by the course. Lean checked by `rfl` that neighbouring frames have the same value; it did not check that compiled code goes through these frames. Two pieces of shorthand: `.1` is `.fst`, the first part of a pair, and in `Id`, `pure r` is `r` itself. The frames that drop the first element of an array (`#[250, 7]` after 3) are the course's reading of the loop through the array's list, `toList`, which {{lesson 20-05}} makes exact.

:::reveal a
"1: the function holds the value x had when the function was built" is right. `demos/MutIsRebinding.lean` pins it:

```lean
/-- info: 1 -/
#guard_msgs in
#eval captured
```

`readX` was built while `x` named 1. The line `x := 100` made a new value with the old name for the lines below it; it did not reach into `readX`.
:::

:::reveal b
{{fact 20-programs-that-do-things/examples/LoopSteps#first eval}}. In the search trace the body hands back `ForInStep.done` at 250, and `forIn` never takes the branch that would visit 7.
:::

## REASON

:::misconception M58 src=chapters/20-programs-that-do-things/demos/MutIsRebinding.lean
If you picked 100, you read `let mut x` as a memory cell that `x := 100` overwrites, a cell the function also reads. In Lean's logic there are no cells. `x := 100` is **rebinding**: a new value under the same name, visible to the lines after it. Anything built earlier, such as `readX`, still holds the old value.
:::

### What Lean made of the hook

A proof never sees the loop as you typed it. It sees what Lean made of it, and {{lesson 20-05}} proves loops correct by working on exactly that form.

As the COMMIT said, a value never changes, so `let mut` and `for` must be notation for something else. The hook runs inside `Id.run do`, which lets a `do` block compute a plain value, here a `Nat`. In printed definitions, ignore `@[…]` and `.{u}`: neither changes what a value computes.

`#print sumArr`, from `demos/SumArrHook.lean`, with Lean's answer pinned above it:

```lean
/--
info: def SumArrHook.sumArr : Array Nat → Nat :=
fun a =>
  (have s := 0;
    do
    let __s ←
      forIn a s fun x __s =>
          have s := __s;
          have s := s + x;
          pure (ForInStep.yield s)
    have s : Nat := __s
    pure s).run
-/
#guard_msgs in
#print sumArr
```

Figure I70 puts each line you wrote beside the line `#print` shows. `have s := 0` names a value, as `let` does: here `have` names a value, not a proof. `forIn a s body` is a library function: it runs `body` on each element of `a` in turn, starting from the state `s`. The body takes an element `x` and the current state `__s` (a name Lean made up) and ends in `pure (ForInStep.yield s)`, which hands on the next state. `let __s ← …` takes the last state, and `pure s` returns it.

`←` and `pure` are the two operations of a **monad** ({{lesson 02-06}}): a function from types to types, such as `Option`, with `pure`, which wraps a value, and **bind**, which runs one step, takes its value and passes it to the rest. Bind is written `←` in a `do` block, and `m >>= f` outside one. What a step can do besides hand on a value depends on the monad:

| Monad | How a step stops the rest | Example |
|---|---|---|
| `Option` | it gives `none` | a lookup that misses ({{lesson 02-06}}) |
| `Except ε` | it throws an error of type `ε` | `checkPorts`, later in this lesson |
| `Id` | it cannot: every step goes on | the hook |

The `do` that is left in the hook has no loop and no `mut`, only `←` and `pure`: it is the `do` of {{lesson 02-06}}, in `Id`.

The value carried from pass to pass is the **loop's state**: the `let mut` names declared before the loop that the body reassigns, plus a slot for a pending return when the loop can `return`.

:::figure I70 caption="What you're looking at: each line of the hook beside the line #print shows for it, then the passes of forIn. A body that yields hands on a new state; done skips the later passes." misread="`mut` is mutation"

:::deeper the types of `forIn` and `ForInStep`
`demos/ForInCards.lean` fixes the types to the hook's:

```lean
/--
info: forIn : Array Nat → Nat → (Nat → Nat → Id (ForInStep Nat)) → Id Nat
-/
#guard_msgs in
#check (forIn : Array Nat → Nat → (Nat → Nat → Id (ForInStep Nat)) → Id Nat)
```

and prints `ForInStep`, the type of what the body hands back:

```lean
/--
info: inductive ForInStep.{u} : Type u → Type u
number of parameters: 1
constructors:
ForInStep.done : {α : Type u} → α → ForInStep α
ForInStep.yield : {α : Type u} → α → ForInStep α
-/
#guard_msgs in
#print ForInStep
```
:::

`ForInStep` (printed in the fold "the types of `forIn` and `ForInStep`") has two constructors, and each carries a state. `ForInStep.yield s` says "go on to the next element, starting from `s`". `ForInStep.done s` says "stop now; `s` is the final state". Two library equations describe `forIn` on a list, and they are all a proof will need: `List.forIn_nil` (no element left: the state comes back) and `List.forIn_cons` (run the body on the first element; on `done`, stop; on `yield`, loop over the rest). `forIn` is a method of a class, `ForIn`, so each collection has its own instance; for an array, `Array.forIn_toList` ({{lesson 20-05}}) turns the loop into the same loop over its list, where these two equations apply.

:::deeper the two equations of `forIn` on a list
`demos/ForInCards.lean` pins both. The one for a list with a first element:

```lean
/--
info: List.forIn_cons.{u_1, u_2, u_3} {m : Type u_1 → Type u_2} {α : Type u_3} {β : Type u_1} [Monad m]
  (f : α → β → m (ForInStep β)) (a : α) (as : List α) (b : β) :
  forIn (a :: as) b f = do
    let x ← f a b
    match x with
      | ForInStep.done b => pure b
      | ForInStep.yield b => forIn as b f
-/
#guard_msgs in
#check List.forIn_cons
```

Read it aloud: to loop over a list with first element `a`, run the body `f a b` on `a` and the state `b`; on `done b`, stop with `b`; on `yield b`, loop over the rest from `b`. Its partner `List.forIn_nil` says `forIn [] b f = pure b`. The same file's `#check forIn` shows the class: `forIn` is `ForIn.forIn`, with an instance argument `[self : ForIn m ρ α]` for the collection type `ρ`.
:::

### `Id` has no effects

`demos/IdIsPure.lean` shows what `Id` is:

```lean
/--
info: @[implicit_reducible] def Id.{u} : Type u → Type u :=
fun type => type
-/
#guard_msgs in
#print Id
```

:::lean src=chapters/20-programs-that-do-things/demos/IdIsPure.lean
`Id` is defined as `fun type => type`, and {{name Id.run}} as `fun {α} x => x`. A `do` block in `Id` can name values, loop and return early; it cannot print, read a file or change memory.
:::

:::misconception M90 src=chapters/20-programs-that-do-things/demos/IdIsPure.lean
{{lesson 02-06}} showed that a `do` block need not do input or output. The loop is the same: `let mut`, `for` and `x := e` look like commands that change memory, and in `Id` they build one value from others.
:::

:::deeper what Lean says without `Id.run`
`do` needs a monad in the result type, and `Nat` is not one. `demos/NeedsIdRun.lean` pins the message, which suggests the fix:

```lean
/--
error: invalid `do` notation, expected type is not a monad application
  Nat
You can use the `do` notation in pure code by writing `Id.run do` instead of `do`, where `Id` is
the identity monad.
-/
#guard_msgs (whitespace := lax) in
def sumNoRun (a : Array Nat) : Nat := do
  let mut s := 0
  for x in a do s := s + x
  return s
```
:::

### What flows out of a loop

The loop body is a function, so its local names end with it. Only the `let mut` names declared before the loop that the body reassigns flow out, as the loop's state (plus a slot for a pending return). `demos/LoopBodyScope.lean` breaks this rule:

```lean
def lastTotal (a : Array Nat) : Nat := Id.run do
  let mut s := 0
  for x in a do
    let t := s + x
    s := t
  return t
```

:::read-the-error 20-programs-that-do-things/demos/LoopBodyScope
- Lean underlines `t` in `return t`, on line {{fact 20-programs-that-do-things/demos/LoopBodyScope first_error_line}}: the line after the loop.
- "Unknown identifier `t`" means that no name `t` is in scope at that point.
- The cause is a line earlier: `let t := s + x` sits inside the loop body, the function passed to `forIn`, and `t` ends with that function.
- The fix is `return s`. `s` was declared with `let mut` before the loop, so it is the loop's state, and the loop hands its last value out.
:::

The rule has a second side. A `:=` works only on a `let mut` name, and only among the `do` block's own steps, because only those steps thread the state. A `:=` inside a function passed to another library function, such as `xs.forM`, is refused; the fold "a reassignment inside `forM`" reads Lean's message.

:::deeper a reassignment inside `forM`
`xs.forM f` runs the action `f x` for each element `x` of `xs`, in order, and carries no state from one to the next. `demos/CannotMutate.lean` pins Lean's refusal of a reassignment inside the function passed to it:

```lean
/--
error: Variable `s` cannot be mutated. Only variables declared using `let mut` can be mutated.
      If you did not intend to mutate but define `s`, consider using `let s` instead
-/
#guard_msgs in
def sumWithForM (xs : List Nat) : Nat := Id.run do
  let mut s := 0
  xs.forM (fun x => do s := s + x)
  return s
```

Read this message as you would read any error:

- It is about the step `s := s + x` inside the `fun`.
- The wording misleads. It says that only `let mut` variables can be mutated, yet `s` was declared with `let mut`. The `:=` sits inside a new `do`, the one after `fun x =>`, and that `do` declares no `s` of its own. Its steps cannot hand a new `s` back to the outer block, so to that inner block `s` is not mutable.
- The fix is a `for` loop, `for x in xs do s := s + x`: its body belongs to the outer `do` block, which threads `s`.
:::

### Early exits are values

`firstOver` returns from inside the loop. `demos/LoopExits.lean` prints what Lean made of it:

```lean
/--
info: def LoopExits.firstOver : Nat → Array Nat → Option Nat :=
fun lim xs =>
  (do
      let __s ←
        forIn xs (none, ()) fun x __s =>
            if x > lim then pure (ForInStep.done (some (some x), ())) else pure (ForInStep.yield (none, ()))
      have __r : Option (Option Nat) × Unit := __s
      match __r.fst with
        | some r => pure r
        | none => pure none).run
-/
#guard_msgs in
#print firstOver
```

The state is a pair, of type `Option (Option Nat) × Unit`. The outer `Option` records a pending `return` (`none`: no return yet; `some v`: return `v`), the inner `Option Nat` is the function's own result type, and `()`, the one value of `Unit`, stands for the `let mut` names the loop reassigns, of which `firstOver` has none. The state starts as `(none, ())`. Here is `firstOver 100 #[3, 250, 7]`, pass by pass, with the body's value from `examples/LoopSteps.lean`:

| Pass | Element `x` | Is `x > 100`? | The body hands back |
|---|---|---|---|
| 1 | 3 | no | {{fact 20-programs-that-do-things/examples/LoopSteps#pass1 eval}} |
| 2 | 250 | yes | {{fact 20-programs-that-do-things/examples/LoopSteps#pass2 eval}} |
| (3) | 7 | not reached | no pass runs: `forIn` stopped at the `done` |

After the loop, a `match` on the first part decides: a recorded `some r` becomes the answer, and `none` falls through to `return none`. Here `r` is `some 250`, and `firstOver 100 #[3, 250, 7]` is {{fact 20-programs-that-do-things/examples/LoopSteps#found eval}}. An early `return` is a value in the state. `CONCEPTS.md` ("More from the lesson") shows the state of two loops whose `let mut` names fill the second part.

`throw` stops a loop in `Except` in a different way. `checkPorts`, from the same file, checks config fields such as `"443"` as **port** numbers: the number, from 1 to 65535, that a network program listens on. `s.toNat?` reads a string as a number, giving `some p` or `none` ({{lesson 09-06}}), and the `match` takes the two cases apart inside the loop body. `≥` is read "at least" (typed `\ge`), and `++` joins two strings:

```lean
def checkPorts (fields : List String) : Except String Unit := do
  for s in fields do
    match s.toNat? with
    | some p =>
      if p = 0 ∨ p ≥ 65536 then throw ("port out of range: " ++ s)
    | none => throw ("not a number: " ++ s)
  return ()

/-- info: Except.error "port out of range: 70000" -/
#guard_msgs in
#eval checkPorts ["80", "443", "70000", "x1"]
```

Indentation carries the structure inside `do`: the lines of the loop body sit further right than `for`, and each `match` arm's step sits further right than its `|`. The body now returns an `Except` value, and `forIn` chains the passes with the bind of `Except`. The bind stops at the first failed pass, so the message names 70000, and `"x1"` is never read.

:::figure I148 caption="What you're looking at: bind gets one step's value. A result goes on to the rest of the chain; a stop, such as an error, skips the rest and becomes the chain's value." misread="monads are about input and output"

In a loop, "the rest of the chain" is the remaining passes: a `throw` in one pass skips them all.

### Two loops, side by side

:::two-handed code name="the byte total"
`sumArr`, the Stepper's first trace. Its state is the running total: 0, then `0 + 3`, then `(0 + 3) + 4`, and the answer is the last state, {{fact 20-programs-that-do-things/examples/LoopSteps#total eval}} for `#[3, 4]`.
:::

:::two-handed math name="Horner's rule"
A polynomial given by its coefficients, the highest power first: `[1, 2, 3]` stands for x² + 2x + 3. From `examples/HornerLoop.lean`:

```lean
def evalPoly (coeffs : List Nat) (x : Nat) : Nat := Id.run do
  let mut acc := 0
  for c in coeffs do
    acc := acc * x + c
  return acc
```

`evalPoly [1, 2, 3] 10` is {{fact 20-programs-that-do-things/examples/HornerLoop#tens eval}}, and `evalPoly [2, 0, 1] 3` is {{fact 20-programs-that-do-things/examples/HornerLoop#three eval}}, the value of 2x² + 1 at 3.
:::

:::familiar math
Read `acc` as the current term of a sequence. The coefficients c₀, c₁, …, cₙ₋₁ are listed highest power first, so c₀ multiplies xⁿ⁻¹. Then acc₀ = 0 and accₖ₊₁ = accₖ · x + cₖ, and the loop returns accₙ. Each `acc := …` names the next term; the earlier terms are not erased, they are earlier terms. By induction on k, accₖ = c₀ · xᵏ⁻¹ + c₁ · xᵏ⁻² + … + cₖ₋₁: the polynomial of the first k coefficients, evaluated at x. For `[1, 2, 3]` at 10, the passes give:

| k | Coefficients so far | accₖ |
|---|---|---|
| 1 | `[1]` | {{fact 20-programs-that-do-things/examples/HornerLoop#acc1 eval}} |
| 2 | `[1, 2]` | {{fact 20-programs-that-do-things/examples/HornerLoop#acc2 eval}} |
| 3 | `[1, 2, 3]` | {{fact 20-programs-that-do-things/examples/HornerLoop#tens eval}} |
:::

In both, each pass computes the next state from the last one and one element.

:::from-code
In Python and JavaScript, a function defined inside another one reads the variables of the outer function when it runs, not when it is defined, which is why `captured` would give 100 there. Lean's `do` notation and its translation of `let mut`, `for` and early `return` are described by Sebastian Ullrich and Leonardo de Moura, "'do' Unchained: Embracing Local Imperativity in a Purely Functional Language" (ICFP 2022).
:::

:::from-math
A recursively defined sequence, a₀ = c and aₖ₊₁ = f(aₖ, xₖ), has one value per index, and none of them changes. A `for` loop with no early exit computes the last term aₙ of such a sequence; `let mut` names the current term, and `:=` names the next one. With several `let mut` names the term is a tuple of their values, and a loop that can exit early carries a flag in the term, the pending return, and stops at the first index that sets it.
:::

:::not-proved
This lesson's exercises end green from hidden `#guard` checks, which cover only the inputs they try. `#print` shows what a definition means in Lean's logic. The program that runs is machine code that the compiler made from that definition; that it computes the same values is trusted, not proved here. `./prove check` lists {{fact 20-programs-that-do-things/examples/LoopSteps axioms}} for `examples/LoopSteps.lean`: a standard axiom that the library's loop over an array rests on (`demos/ForInCards.lean`). It does not change what the loops compute.
:::

## IN YOUR EDITOR

Open `chapters/20-programs-that-do-things/examples/LoopSteps.lean` and put the cursor at the end of line {{fact 20-programs-that-do-things/examples/LoopSteps#found line}}, the `#eval` of `firstOver 100 #[3, 250, 7]`. The Infoview shows {{fact 20-programs-that-do-things/examples/LoopSteps#found eval}}. Change 100 to 300, so that no size is above the limit. Predict what `firstOver` returns now, then look; then undo the change.

From the repository root, check this lesson's exercises:

```sh
./prove check 20-01
```

All three start in starter state: each `sorry` is a placeholder for what you write. The warm-up, for example, shows:

:::expected 20-programs-that-do-things/exercises/01-ex1-peak-load/PeakLoad

## PRACTICE

**Warm-up** (`20-01-ex1`, about 5 minutes): write the one line of a loop body that keeps the highest load sample seen so far.

**Core** (`20-01-ex2`, about 10 minutes): read a list of config fields as port numbers, and report every field that is not a valid port, not only the first.

**Read the state** (`20-01-st`, off the clock): read the `#print` of a loop with an early `return`, answer three questions, then write a loop that returns the last client error instead of the first.

:::exercises

## EXPLAIN IT

Open `chapters/20-programs-that-do-things/NOTES.md` (run `./prove notes 20` first if it does not exist yet) and answer the three prompts under 20-01, about the Core exercise `20-01-ex2`. For the second prompt, try the fields `" 80"` and `"8_0"` before you answer.

Compare your answers with "20-01 check your explanation" in `chapters/20-programs-that-do-things/HINTS.md`.

## CARDS

```card
id: 20-01-a
q: What does `s := s + x` inside a for loop become in Lean's logic?
a: A new binding of `s`, handed to the next pass: the loop is a call of forIn whose body returns ForInStep.yield with the new state; no memory cell changes.
```

```card
id: 20-01-b
q: Why can the line after a loop not read a `let` from the loop body?
a: The body is a function, and its local names end with it; only the `let mut` names declared before the loop that the body reassigns flow out, as the loop's state (plus a slot for a pending return).
```
