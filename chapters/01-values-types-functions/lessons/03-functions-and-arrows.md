---
id: 01-03
title: Functions and arrows
minutes: 36
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: [def, fun x => …, →, f x y, f(x, y), if … then … else, (· + 1)]
requires: []
lens: both
lab: evaluation-stepper
lab_model: 01-values-types-functions/demos/AverageFrames
figures: [I133, I194]
recall: [01-02-a, 01-01-b, 01-02-b]
skills: [reading-goals, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back from {{lesson 01-01}} and {{lesson 01-02}}: one about rewriting `double (1 + 2)`, and two about `Nat` arithmetic, subtraction that stops at zero and division that rounds down. Answer each one in your head before you turn it over. All three return today: a call is found by rewriting, `average` divides, and `absDiff` exists because subtraction stops at zero.

## COMMIT

So far you have read one-line definitions that someone else wrote, such as the `double` of lesson 01-01. From this lesson on, you write them. Here is the one both predictions use:

```lean
/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2
```

Read it aloud as: "`average` takes two natural numbers, `a` and `b`, and returns a natural number; it is defined as `a` plus `b`, divided by 2." Division on `Nat` rounds down, as lesson 01-02 showed.

In most programming languages you would call this function as `average(4, 7)`. Lean writes calls differently. Two predictions.

```commit
id: a
kind: choice
prompt: Given `def average (a b : Nat) : Nat := (a + b) / 2`, what does Lean do with `#eval average (4, 7)`, written with a space before the parenthesis?
choice: x | It prints 5: the average of 4 and 7, rounded down, as most languages would. | misc=M86
choice: z | It prints 4: `average` keeps the first number of the pair and drops the other. | misc=extra-args-dropped
choice: y | An error: `(4, 7)` is one value, a pair, and `average` wants a `Nat`. | correct
feedback: x | In most languages the parentheses and the comma make a list of arguments. In Lean they make one value, a pair, and a pair is not a natural number.
feedback: y | Right. Lean passes arguments one at a time, each after a space. `(4, 7)` is a single argument, and its type is not `Nat`.
feedback: z | Lean does not take a pair apart to find a number in it. The pair is one value of a different type, so Lean stops with an error instead of guessing which part you meant.
```

```commit
id: b
kind: choice
prompt: Lean is asked `#check average 4`, with only one of the two numbers. `#check` prints what kind of thing an expression is. What does it say `average 4` is?
choice: y | A function: `average 4` still waits for the second number. | correct
choice: x | An error: `average` needs both numbers at once, and one is missing. | misc=partial-app-error
choice: z | A number: the missing second number counts as 0, as in (4 + 0) / 2. | misc=missing-arg-zero
feedback: x | A missing last argument is not an error in Lean. Giving a function fewer arguments than it takes is allowed, and the result is a function that waits for the rest.
feedback: y | Right. A function of two numbers is a function that takes one number and returns a function of the other.
feedback: z | Lean never fills in a missing number. Nothing is computed yet: `average 4` is a function, and its type says so.
```

## LAB

### Run it

Open `chapters/01-values-types-functions/examples/Functions.lean` in your editor, or the browser version: {{live 01-values-types-functions/examples/Functions}}

```lean
/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

/-- The square of `n`. -/
def square (n : Nat) : Nat := n * n

/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2

/-- The distance between `a` and `b`: the larger minus the smaller. -/
def absDiff (a b : Nat) : Nat := if a < b then b - a else a - b

/-- Apply `f` two times: first to `x`, then to the result. -/
def twice (f : Nat → Nat) (x : Nat) : Nat := f (f x)

/-- Euler's polynomial from chapter 00: `n * n + n + 41`. -/
def euler (n : Nat) : Nat := n * n + n + 41

-- Two arguments, each after a space.
#eval average 4 7 -- @at avg

-- One argument only. What kind of thing is left?
#check average 4 -- @at avgOne

-- A function given to a function.
#eval twice double 5 -- @at twiceDouble

-- The same two numbers, with `if` and without it.
#eval absDiff 3 7 -- @at absDiff37
#eval 3 - 7 -- @at sub37
```

Six definitions, then lines that use them. Ignore the `-- @at` tags at the ends of lines; the course uses them to point at a line. For each line, write your prediction on paper first: a number, a type, or an error. Then put the cursor at the end of the line and read the Infoview.

1. `#eval average 4 7` (line {{fact 01-values-types-functions/examples/Functions#avg line}}). Two arguments, each after a space.
2. `#check average 4`. One argument only: is that commit b's error, a number, or something else?
3. `#eval twice double 5`. `twice` takes a function as its first argument. `twice double 5` is `double (double 5)`.
4. `#eval absDiff 3 7`, then `#eval 3 - 7` on the next line. Same two numbers; one line has `if`, the other does not.

Now test commit a yourself. In the browser version, add the line `#eval average (4, 7)` before `end Functions` and read what Lean says. Then try `#eval average(4, 7)`, with no space.

:::fold Write something before opening: the four values, after you have predicted them on paper
Lean's values: {{fact 01-values-types-functions/examples/Functions#avg eval}} for `average 4 7`, {{fact 01-values-types-functions/examples/Functions#twiceDouble eval}} for `twice double 5`, {{fact 01-values-types-functions/examples/Functions#absDiff37 eval}} for `absDiff 3 7`, and {{fact 01-values-types-functions/examples/Functions#sub37 eval}} for `3 - 7`. The distance between 3 and 7 is not 0: `Nat` subtraction stops at zero, and `absDiff` uses `if` to avoid that. REASON comes back to it.
:::

:::reveal a
Lean reports an error. Here it is, recorded in `demos/TupleCall.lean`; the comment holds what Lean printed, and `#guard_msgs` fails the build if that ever changes:

```lean
/--
error: Application type mismatch: The argument
  (4, 7)
has type
  ?m.4 × ?m.6
but is expected to have type
  Nat
in the application
  average (4, 7)
-/
#guard_msgs in
#eval average (4, 7)
```

Read it in three parts. "The argument `(4, 7)`": Lean saw one argument, the whole pair. "has type `?m.4 × ?m.6`": a pair's type is written with `×`, read "times" and typed `\x`; a name that starts with `?m` stands for a type Lean has not worked out yet, because it stopped before it settled what kind of numbers 4 and 7 are. "is expected to have type `Nat`": the first slot of `average` wants a natural number. On its own, the pair has a settled type:

```lean
/-- info: (4, 7) : Nat × Nat -/
#guard_msgs in
#check (4, 7)
```

:::

:::fold Write something before opening: what does `average(4, 7)`, with no space, do?
It is not a call at all (`demos/NoSpaceCall.lean`, where the line is `def middle : Nat := average(4, 7)`):

{{output 01-values-types-functions/demos/NoSpaceCall}}

Two errors. Lean needs a space before each argument, so it reads `average` alone as the whole value of `middle`. The first error says so: `average` is a function, of type `Nat → Nat → Nat` (REASON reads this arrow), where a `Nat` was expected. Then Lean meets `(` with nothing to attach it to, and stops with a parse error: it cannot read the rest of the line.
:::

:::misconception M86 src=chapters/01-values-types-functions/demos/TupleCall.lean
`f(x, y)` does not pass two arguments. With a space, `f (x, y)` passes one argument, a pair; with no space, Lean does not read a call at all. Lean applies a function by writing the arguments after it, each after a space: `average 4 7`.
:::

:::reveal b
Lean answers with a type, not an error and not a number. From `demos/FunctionTypes.lean`:

```lean
/-- info: average 4 : Nat → Nat -/
#guard_msgs in
#check average 4
```

`average 4` is a function. `Nat → Nat`, read "Nat to Nat" and typed `\to`, is the type of a function that takes a `Nat` and returns a `Nat`. `average 4` has its first number and waits for the second. Give it 7 and you get `average 4 7`, whose value is {{fact 01-values-types-functions/demos/FunctionTypes#average47 eval}}. REASON draws this as a box that returns a box.
:::

### A call, one frame at a time

Lesson 01-01 found a value by rewriting: each frame is equal to the one before it. A call works the same way. To **unfold** a call, replace it by the function's body, with each argument put in place of its parameter's name. Step through `average 4 7`, then `twice double 5`, where the first argument of `twice` is itself a function:

:::lab evaluation-stepper model=01-values-types-functions/demos/AverageFrames caption="What you're looking at: average 4 7 and twice double 5, one rewrite per frame: each call is replaced by the function's body with the arguments put in. Lean checked every pair of neighbouring frames."
Press **Next** and read each "why" before the next frame. In the second trace, watch which `double` is unfolded first.
:::

## REASON

### Reading a definition

If you picked "prints 5", you read `average (4, 7)` the way most languages read it: a name, then a list of arguments in parentheses. Lean reads it differently, and the reason starts with how a function is written down.

Take `def double (n : Nat) : Nat := n + n` apart:

- `def` starts a **definition**: it gives a name to a value or a function.
- `double` is the name.
- `(n : Nat)` is a **parameter**: a name for the input, with its type. Read `:` as "has type": `n` has type `Nat`.
- `: Nat`, after the parameters, is the type of the result.
- `:=` is read "is defined as".
- `n + n` is the **body**: the expression that gives the result, in terms of the parameter.

Read the whole line aloud: "double of n, where n is a natural number, is a natural number, defined as n plus n." A parameter is a name for whatever value a call supplies; nothing is stored in it, and it never changes. `average (a b : Nat)` declares two parameters of the same type at once, `a` and `b`.

:::familiar math
This is the definition you would write as double(n) = n + n for n ∈ ℕ (ℕ, written `Nat` in Lean), with the domain and the codomain stated: f : ℕ → ℕ.
:::

### One space, one argument

To **apply** a function, or call it, write its name, a space, and an **argument**, the value you give it: `double 21`. For two arguments, write both, each after a space: `average 4 7`. No parentheses and no commas. Parentheses only group, as in arithmetic: `double (2 + 1)` passes the one argument `2 + 1`.

Application binds tighter than any operator, as lesson 01-01 showed: `double 2 + 1` is `(double 2) + 1`, whose value is {{fact 01-values-types-functions/demos/ApplicationBinds#noParens eval}}, while `double (2 + 1)` is {{fact 01-values-types-functions/demos/ApplicationBinds#parens eval}}.

:::figure I194 caption="What you're looking at: f (x, y) puts one value, a pair, into f's one slot, which wants a number, so Lean reports a type mismatch; written with no space, f(x, y) is not a call at all." misread="a comma separates arguments, as in most languages"

So `average (4, 7)` is `average` applied to one argument, and that argument is `(4, 7)`, a **pair**: one value made of two parts. Its type, `Nat × Nat`, is not `Nat`, so the first slot rejects it. If you picked "prints 4", you expected Lean to take the pair apart and keep what fits. It does not: Lean reports a type mismatch instead of guessing which part you meant.

### The type of a function

A function has a type, as a number does. The type of `double` is `Nat → Nat`, read "Nat to Nat": it takes a `Nat` and returns a `Nat`. `#check` shows it in two forms (`demos/FunctionTypes.lean`):

```lean
/-- info: FunctionTypes.double (n : Nat) : Nat -/
#guard_msgs in
#check double

/-- info: double : Nat → Nat -/
#guard_msgs in
#check (double)
```

`#check double` prints the **signature**: the full name (the file's namespace, then the short name, as lesson 01-01 explained), the parameters with their types, and the result type. `#check (double)`, with parentheses, treats `double` as an expression and prints its type, the arrow.

### A function that returns a function

The arrow type of `average` is `Nat → Nat → Nat`. Where are the brackets? The arrow groups to the right, so it means `Nat → (Nat → Nat)`: `average` takes one `Nat` and returns a function of type `Nat → Nat`. Application groups the other way, to the left, and the two rules fit together:

| You write | It means | Why |
|---|---|---|
| `average 4 7` | `(average 4) 7` | application groups to the left: first 4, then 7 |
| `Nat → Nat → Nat` | `Nat → (Nat → Nat)` | the arrow groups to the right: one `Nat` in, a function out |

:::figure I133 caption="What you're looking at: average as a box with one input slot. Put 4 in, and out comes a new box, average 4, with one slot of its own; put 7 in, and out comes a number." misread="multi-argument functions are primitive"

If you picked "an error: `average` needs both numbers at once", you pictured a box with two slots that must be filled together. Lean has no such box. Every function takes one argument. A function of two numbers is a function that takes the first and returns a function that takes the second. `average 4` is that middle box. This is called **currying**; giving only some of the arguments is **partial application**. If you picked "the missing number is read as 0", notice that nothing is computed yet: `average 4` cannot divide anything until it has its second number.

:::fold Write something before opening: what is the type of average 4 7, and of average with no argument at all?
`average 4 7` is a `Nat`: both slots are filled, and its value is {{fact 01-values-types-functions/demos/FunctionTypes#average47 eval}}. `average` alone is `Nat → Nat → Nat`, the arrow type `#check (average)` prints.
:::

### Functions are values

A function is a value like a number, so you can write one without naming it. `fun x => x * x`, read "fun x maps to x times x", is the function that squares its input (`=>` is typed as two characters, `=` then `>`). Applied to 7 it gives {{fact 01-values-types-functions/examples/Functions#funSquare eval}}. For short functions there is a shorter form: `(· + 1)`, read "dot plus one" (type `\.`), is `fun x => x + 1`. The dot marks where the input goes.

:::familiar code
`fun x => x * x` is what other languages call a lambda or an anonymous function: `x => x * x` in JavaScript, `lambda x: x * x` in Python. `(· + 1)` is a shorter spelling of the same thing.
:::

Since functions are values, a function can take one as an argument. `twice (f : Nat → Nat) (x : Nat) : Nat := f (f x)` takes a function `f` and a number `x`, and applies `f` two times. With the dot, `twice (· + 3) 10` unfolds like `twice double 5` in the LAB:

1. `twice (· + 3) 10`: the call.
2. `(· + 3) ((· + 3) 10)`: unfold `twice`, with `f` replaced by `(· + 3)` and `x` by 10.
3. `(· + 3) (10 + 3)`: the inner call; `(· + 3)` applied to 10 is `10 + 3`.
4. `(· + 3) 13`, then `13 + 3`, then {{fact 01-values-types-functions/demos/AverageFrames#addThree eval}}.

Lean checked each pair of these frames in `demos/AverageFrames.lean`. Because `twice` given only `f` is a function waiting for `x`, a definition can be that function, with no parameter of its own (`examples/Functions.lean`):

```lean
/-- Four times `n`: `twice` given only its first argument is a function waiting for the number. -/
def quadruple : Nat → Nat := twice double
```

`quadruple 3` is {{fact 01-values-types-functions/examples/Functions#quadruple eval}}. The type of `twice` puts brackets where they are needed:

```lean
/-- info: twice : (Nat → Nat) → Nat → Nat -/
#guard_msgs in
#check (twice)
```

The brackets in `(Nat → Nat) → …` say that the first argument is itself a function. Without them, the type would group to the right and mean something else. Here are the types of this lesson, read aloud. Each argument you supply removes one arrow from the front.

| Type | Read it as | Expressions of this type |
|---|---|---|
| `Nat` | "Nat" | `average 4 7`, `double 21` |
| `Nat → Nat` | "Nat to Nat" | `double`, `average 4`, `(· + 1)`, `fun x => x * x` |
| `Nat → Nat → Nat` | "Nat to Nat to Nat" | `average`, `absDiff` |
| `(Nat → Nat) → Nat → Nat` | "(Nat to Nat) to Nat to Nat" | `twice` |

One thing a function value cannot do is print, so use `#check` to see what a function is.

:::fold Write something before opening: what does `#eval average 4` print?
An error. `#eval` needs a way to display its result, and Lean has none for functions (`demos/FunctionsHaveNoPrinter.lean`):

```lean
/--
error: could not synthesize a `Repr` or `ToString` instance for type
  Nat → Nat
-/
#guard_msgs in
#eval average 4
```

`Repr` and `ToString` are the two ways `#eval` knows to turn a value into text, and the core library defines neither for function types.
:::

### Choosing with if

`absDiff a b` is the distance between two numbers: the larger minus the smaller. It needs a choice, and `if c then x else y` makes one. The condition `a < b` (read "a less than b") is a yes-or-no question about two numbers. If the answer is yes, the value is `b - a`; if no, `a - b`. Both branches are `Nat`, so the whole `if` is a `Nat`. From `demos/IfChooses.lean`:

```lean
/-- info: 4 -/
#guard_msgs in
#eval absDiff 3 7

/-- info: 0 -/
#guard_msgs in
#eval 3 - 7
```

Plain `3 - 7` stops at zero. `absDiff` asks first, then subtracts in the order that cannot go below zero. The Core exercise uses the same move to repair lesson 01-02's quota check.

### Two examples, one idea

:::two-handed code name="the average function"
`average` has type `Nat → Nat → Nat`. `average 4 7` is {{fact 01-values-types-functions/examples/Functions#avg eval}}; `average 4` is a function waiting for its second number; `average (4, 7)` is a type mismatch, because the pair is one argument. When you port a call from another language, delete the commas and the outer parentheses and put a space before each argument. Inputs worth trying when you test it: a sum that is odd, where the half is dropped (`average 4 7` is {{fact 01-values-types-functions/examples/Functions#avg eval}}, not 5.5), and 0.
:::

:::two-handed math name="the square function"
The map x ↦ x² on ℕ is `fun x => x * x`, of type `Nat → Nat`; f : ℕ → ℕ is the same arrow. Euler's polynomial from chapter 00 is a function too, `euler n = n * n + n + 41`, and `euler 40` is {{fact 01-values-types-functions/examples/Functions#euler40 eval}}. Composing the square with itself gives x ↦ x⁴: `twice square 3` is {{fact 01-values-types-functions/demos/CurryTwice#squareTwice eval}}, which is 3⁴.
:::

:::from-code
Currying is the reason Lean has no argument lists: `average 4` is partial application with no extra syntax, and `(· + 3)` is a lambda. A closure, a function that keeps values from where it was made, is what `average 4` is: it keeps the 4. Lean functions are **pure**: the same arguments always give the same result, and calling one changes nothing else.
:::

:::from-math
Lean writes application by juxtaposition, `f x`, as logic does, without brackets. Currying is the bijection between maps A × B → C and maps A → (B → C), described by Moses Schönfinkel ("Über die Bausteine der mathematischen Logik", Mathematische Annalen 92, 1924) and named after Haskell Curry, who used it throughout his work. Every function you define with `def` in this course is total: it has a value at every input of its type. That is why `Nat` subtraction needed a value at 5 − 7, and gives {{fact 01-values-types-functions/demos/NatTruncates#natSub eval}}.
:::

:::deeper
`fun` is the λ (lambda) of Alonzo Church's lambda calculus, a theory of functions from the early 1930s that Lean's core descends from: λx. x · x is `fun x => x * x`. Lean 3, the previous version of the language, wrote `λ x, x * x`; you will meet that form in older code and papers, and {{lesson 00-05}} showed what Lean 4 does with Lean 3 text.
:::

:::not-proved
Every value in this lesson is one evaluation of a function at the inputs written down. `average 4 7` being {{fact 01-values-types-functions/examples/Functions#avg eval}} says nothing about `average 4 8`, and `absDiff 3 7` being {{fact 01-values-types-functions/examples/Functions#absDiff37 eval}} says nothing about whether `absDiff a b` equals `absDiff b a` for every `a` and `b`. Nothing here is a proof, and no kernel checked a claim: `#eval` runs the code through Lean's compiler and evaluator. Lesson 01-05 turns one evaluation into a theorem about one input.
:::

## IN YOUR EDITOR

Open `chapters/01-values-types-functions/examples/Functions.lean` and put the cursor at the end of line {{fact 01-values-types-functions/examples/Functions#avg line}}, the `#eval average 4 7` line. The Infoview shows {{fact 01-values-types-functions/examples/Functions#avg eval}}. Change the line to `#eval average 4`, read the error, and change it to `#check average 4`. Then undo your changes.

Check this lesson's exercises from the repository root:

```sh
./prove check 01-03
```

Before you fill any GAP, each exercise reports "starter state": the file is as shipped. To check the worked file on its own, run `./prove check chapters/01-values-types-functions/examples/Functions.lean`. You should see:

:::expected 01-values-types-functions/examples/Functions

## PRACTICE

**Warm-up** (`01-03-ex1`, about five minutes): build three functions out of `double`, `square`, `average` and `twice`, with no arithmetic of your own. Each body is a function, so think "what do I give, and what is still missing?". In the browser: {{live 01-values-types-functions/exercises/03-ex1-functions-from-functions/BuildFunctions}}

**Core**, in two variants of the same skill, writing a function body that computes the right value at every input the checks try. Do either; both count.

- Code (`01-03-ex2`): repair the quota check of lesson 01-02. Write `canCharge`, which compares before anything is subtracted, and `charge`, which subtracts only when the request is allowed. In the browser: {{live 01-values-types-functions/exercises/03-ex2-fix-the-quota-check/QuotaFix}}
- Math (`01-03-ex2m`): write the closed form of 0 + 1 + … + n as a function, and let the hidden checks compare it with the sum at 101 inputs. In the browser: {{live 01-values-types-functions/exercises/03-ex2m-gauss-closed-form/TriangleForm}}

Write only inside the GAP regions. The code variant compares with the supplied `atMost`, which asks whether one number is at most another (`≤`, typed `\le`, from {{lesson 01-02}}), before it subtracts. The math variant builds the formula from two supplied helpers, `mul` (times) and `next` (plus one), and cannot call `sumTo`, because the point is the shortcut.

:::exercises

## EXPLAIN IT

Open `chapters/01-values-types-functions/NOTES.md` (run `./prove notes 01` first if it does not exist yet) and answer the three prompts under 01-03, about `average`:

1. What this code computes, in my own words.
2. On which inputs it might surprise me.
3. What a test of it can and cannot tell me.

Compare your answers with "01-03 check your explanation" in `chapters/01-values-types-functions/HINTS.md`.

## CARDS

```card
id: 01-03-a
q: What does `average (4, 7)` pass to `average`, and how do you pass two numbers?
a: One argument, the pair (4, 7); write `average 4 7`.
```

```card
id: 01-03-b
q: What is the type of `average 4`, if `average : Nat → Nat → Nat`?
a: `Nat → Nat`: a function waiting for the second number.
```
