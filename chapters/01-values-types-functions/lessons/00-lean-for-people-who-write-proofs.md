---
id: 01-00
title: Lean for people who write proofs, part 1
minutes: 40
track: core
branch: spine
lane: math-fast
for_paths: []
experimental: false
explain: proof
introduces: [rfl, decide (plain)]
constructs: [+, "*", <, ≤, ≥, true, false, -x]
requires: []
lens: math
lab: evaluation-stepper
lab_model: 01-values-types-functions/demos/SumToFrames
figures: [I5, I19, I133, I195]
recall: [00-01-a, 00-03-a, 00-04-a]
skills: [reading-goals, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

This lesson is for readers who write proofs: mathematicians, and students who have taken an introduction to proofs, with little or no programming behind them. In one sitting it covers what lessons 01-01 to 01-05 teach slowly: how Lean computes, what its numbers are, how it writes functions, which arguments it fills in, and how a test becomes a theorem. 01-06 is on every path; chapter 02 has its own fast-lane lesson, 02-00.

First, a placement check: three questions you can reason out from proof-writing alone. Answer each on paper.

1. `double n` is defined as n + n. To compute `double (1 + 2)`, Lean may add 1 + 2 first, or replace `double` by its definition first. Can the two orders give different values?
2. Let sumTo n be 0 + 1 + … + n. A computer checks sumTo n = n(n + 1)/2 for every n from 0 to 100, and every check passes. Has it proved the equation for every natural number n?
3. In Lean, every function takes one argument. So a function f of two numbers x and y takes x and returns something. What does it return?

:::fold Write something before opening: what are your three answers?
1. No. Each step replaces a piece by an equal piece, so every order that ends at a value ends at the same value; for `double (1 + 2)` it is {{fact 01-values-types-functions/demos/RewriteOrder#doubleValue eval}}.
2. No. It has checked 101 instances. The claim for every n needs a proof, by induction on n. Lean's `decide`, which proves a claim by computing it, refuses the claim for every n outright; REASON shows its message.
3. A function that takes y and returns the value. Given only its first number, `average 4` is such a function; REASON shows its type.

If you missed two or more, take lessons 01-01 to 01-05 instead. The two predictions of COMMIT are not part of this check. They test the two places where Lean parts from paper, subtraction on ℕ and the way a call is written, which this lesson exists to teach, so missing them is expected.
:::

Three cards come back from chapter 00: what forty evaluations say about the input 40 ({{lesson 00-01}}), how to read `⊢` ({{lesson 00-03}}), and what to look for before you say "Lean accepted it" ({{lesson 00-04}}). The first one matters most today: this lesson ends with tests again.

## COMMIT

A **type** is the kind of value an expression has. Lean writes ℕ as `Nat` and ℤ as `Int`. `(5 : Nat)` is read "5, as a `Nat`"; the colon is read "has type". `#eval` asks Lean to compute an expression and print its value.

```commit
id: a
kind: choice
prompt: Lean evaluates `(5 : Nat) - 7` and `(7 : Nat) / 2`. What does it print?
choice: y | 0 and 3 | correct
choice: x | -2 and 3.5 | misc=M51
choice: z | 0 and 3.5 | misc=M67
choice: w | an error, then 3 | misc=nat-sub-errors
feedback: x | Both answers leave ℕ. A `Nat` has no negative values and no fractions, and an operation on two `Nat`s returns a `Nat`. So subtraction must pick some natural number for 5 − 7, and division some natural number for 7 / 2.
feedback: y | Right: subtraction stops at zero, and division rounds down. The reveal shows Lean's output and the `Int` contrast.
feedback: z | 0 for the subtraction is right. But 3.5 is not a natural number, and `Nat` division returns a `Nat`: it rounds down, and the half is gone.
feedback: w | Nothing here is an error. A Lean function returns a value at every input of its type, so `Nat` subtraction must pick a natural number for 5 − 7, the same way division picks one for 7 / 2.
```

`def` gives a name to a function. Below, `average` takes two natural numbers `a` and `b` and returns `(a + b) / 2`. Lean applies a function by writing its arguments after it, separated by spaces: `average 4 7`.

```commit
id: b
kind: choice
prompt: With `def average (a b : Nat) : Nat := (a + b) / 2`, what does Lean do with `#eval average (4, 7)`?
choice: x | It prints 5: the parentheses hold the two arguments, as in average(4, 7) on paper. | misc=M86
choice: z | It prints 4: it keeps the first number of the pair and drops the second one. | misc=extra-args-dropped
choice: y | An error: `(4, 7)` is one value, a pair, and `average` wants a `Nat`. | correct
feedback: x | On paper the parentheses group the arguments. In Lean, parentheses only group, and `(4, 7)` with a comma inside is a single value, an ordered pair. `average` receives one argument, and it is not a `Nat`.
feedback: y | Right. `(4, 7)` is an element of ℕ × ℕ, and `average` expects an element of ℕ. The reveal shows the message.
feedback: z | Lean does not take a pair apart on its own. `(4, 7)` is one argument, an element of ℕ × ℕ, and `average` wants an element of ℕ in that place, so the call fails before anything is computed.
```

## LAB

Open the course's file for this lesson in your browser; you install nothing:

{{live 01-values-types-functions/examples/FastLane}}

The file defines the chapter's running examples, then asks Lean for values. Each `#eval` line prints its value beside the line, and the value follows every edit you make. Try these, in order:

1. Find `#eval (5 : Nat) - 7` and `#eval (7 : Nat) / 2`, the two expressions of commit a, and read their values. Change `Nat` to `Int` in the first one.
2. Add commit b's line, `#eval average (4, 7)`, above the last line of the file, `end FastLane`, and read the message. Then change it to `#eval average 4 7`.
3. Answer the fold below before you try its line.
4. Change 40 in `#eval euler 40` to 39, then to 41. `euler n` is n² + n + 41, from chapter 00.
5. Change 4 in `#eval sumTo 4` and in `#eval triangle 4`. `sumTo n` is 0 + 1 + … + n, added one number at a time, and `triangle n` is n(n + 1)/2. Keep a note of what you see: REASON ends with it.

:::fold Write something before opening: the values, if you stay on this page
Here are the values the course's Lean printed. `twice f x` applies `f` two times, so `twice square 3` is (3²)².

| Line in the file | Value |
|---|---|
| `#eval (5 : Nat) - 7` | {{fact 01-values-types-functions/examples/FastLane#natSub eval}} |
| `#eval (5 : Int) - 7` | {{fact 01-values-types-functions/examples/FastLane#intSub eval}} |
| `#eval (7 : Nat) / 2` | {{fact 01-values-types-functions/examples/FastLane#natDiv eval}} |
| `#eval double (1 + 2)` | {{fact 01-values-types-functions/examples/FastLane#double3 eval}} |
| `#eval euler 40` | {{fact 01-values-types-functions/examples/FastLane#euler40 eval}} |
| `#eval average 4 7` | {{fact 01-values-types-functions/examples/FastLane#average47 eval}} |
| `#eval twice square 3` | {{fact 01-values-types-functions/examples/FastLane#fourth eval}} |
| `#eval sumTo 4` | {{fact 01-values-types-functions/examples/FastLane#sum4 eval}} |
| `#eval triangle 4` | {{fact 01-values-types-functions/examples/FastLane#tri4 eval}} |
| the gcd line, the greatest common divisor of 12 and 18 | {{fact 01-values-types-functions/examples/FastLane#gcd eval}} |
:::

:::fold Write something before opening: `def twice {α : Type} (f : α → α) (x : α) : α := f (f x)` applies `f` two times, for any type `α` (read "alpha"); the curly braces mark an argument Lean fills in itself. With no argument that could say what `α` is, what can `#check (twice)` say about `α`?
A type with an unknown in it, from `demos/ImplicitTwice.lean`:

```lean
/-- info: twice : (?m.1 → ?m.1) → ?m.1 → ?m.1 -/
#guard_msgs in
#check (twice)
```

`?m.1` is Lean's placeholder for the `α` it has not filled. If you expected `α` to be `Nat`, you gave the braces a default; they have none (REASON, "Arguments Lean fills in"). Add `#check (twice)` to the file, then change it to `#check twice square`: the placeholder becomes `Nat`.
:::

**How Lean reached a value.** `sumTo` is defined by two lines: one for zero, and one for each number after it, which uses the line before. Chapter 02 teaches this way of writing a definition. Lean evaluates by **rewriting**: it replaces an expression by an equal one until a value is left. Step through `sumTo 3`, then try the same with a variable `n`:

:::lab evaluation-stepper model=01-values-types-functions/demos/SumToFrames caption="What you're looking at: sumTo 3 rewritten one line of the definition at a time until a number is left, and sumTo n, where no line applies because n is unknown. Lean checked every pair of neighbouring frames."
Press **Next** and read each "why" before the next frame. Then open the second trace.
:::

:::reveal a
"0 and 3". `(5 : Nat) - 7` is {{fact 01-values-types-functions/demos/NatTruncates#natSub eval}}, and `(7 : Nat) / 2` is {{fact 01-values-types-functions/demos/FloorDivision#natDiv eval}}. The same subtraction on `Int` gives {{fact 01-values-types-functions/demos/NatTruncates#intSub eval}}. On `Nat`, subtraction stops at zero and division rounds down, and neither is an error: every Lean function returns a value at every input.
:::

:::misconception M51 src=chapters/01-values-types-functions/demos/NatTruncates.lean
"Subtraction on ℕ" sounds like the subtraction of ℤ, used on natural numbers. It is a different function. Where the ℤ answer is negative, `Nat` answers zero, with no error and no warning. Every `Nat` expression with a minus sign is a place where your paper value and Lean's value can part.
:::

:::misconception M67 src=chapters/01-values-types-functions/demos/FloorDivision.lean
`Nat` division is not the rational quotient, to be rounded later. It is the floor, exactly, and the remainder is gone before anything else sees the result: `average 4 7` is the floor of 11/2.
:::

:::reveal b
"An error". `(4, 7)` is one value, an ordered pair, and `average` expects a `Nat` as its first argument. The comment above the line is Lean's message:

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

`×` is read "times" (typed `\x`): `A × B` is the type of pairs, the product A × B. `?m.4` and `?m.6` are unknowns Lean had not settled when it stopped. Write `average 4 7`; its value is {{fact 01-values-types-functions/demos/FunctionTypes#average47 eval}}.
:::

:::misconception M86 src=chapters/01-values-types-functions/demos/TupleCall.lean
f(x, y) on paper is `f x y` in Lean. A comma inside parentheses builds a pair, and a pair is one argument. REASON shows why Lean has no functions of two arguments at all.
:::

## REASON

<!-- lint-allow: lens reason=math fast lane for proof writers; 01-01 to 01-05 carry the code halves -->

### Lean computes

If you picked "-2 and 3.5", you computed in ℤ and in ℚ, as a page of mathematics would. Lean computed in `Nat`. First, three habits for reading Lean.

**The loop.** A Lean file is a list of commands. `#eval e` computes the value of `e`, `#check e` prints its type, and the output sits beside the line. `namespace FastLane` … `end FastLane` makes `square` there `FastLane.square` elsewhere ({{lesson 01-06}}). Symbols are typed with a backslash:

| Symbol | Read | Keys |
|---|---|---|
| `→` | "to" | `\to` |
| `∧` | "and" | `\and` |
| `α` | "alpha" | `\a` |
| `≤` | "at most" | `\le` |
| `·` | "dot" | `\.` |

**One expression, one type.** A numeral with nothing to fix its type is a `Nat`. In each fence, the comment above a line is what Lean printed, and `#guard_msgs` fails the course's build if that ever changes:

```lean
/-- info: 5 : Nat -/
#guard_msgs in
#check 5

/-- info: 5 : Int -/
#guard_msgs in
#check (5 : Int)

/-- info: -5 : Int -/
#guard_msgs in
#check -5
```

The last line is the surprise: `Nat` has no negation, so a negated numeral defaults to `Int`. A type ascription `(e : T)`, read "e, of type T", fixes the type by hand.

:::familiar math
A type behaves like a set, with three differences. Every term has exactly one type, so the natural number 5 and the integer 5 are different terms. `x : α` is not a proposition that could be false, as x ∈ S is; it is checked when Lean reads the line. And types are terms, with types of their own:

```lean
/-- info: Nat : Type -/
#guard_msgs in
#check Nat
```

`Type` has a type as well; the hierarchy is called the universes (lesson 41-01).
:::

**Evaluation is rewriting.** Lean replaces a name by its definition and `1 + 2` by its value, one step at a time. `double (1 + 2)` can start by adding or by unfolding `double`. Each step replaces a piece by an equal piece, so every order that ends at a value ends at the same one, here {{fact 01-values-types-functions/examples/FastLane#double3 eval}}. That two different steps can always be continued until they meet is a further fact, confluence: the Church–Rosser theorem for the lambda calculus, which Lean's core descends from. The machine that runs `#eval` computes arguments first; rewriting is the specification it agrees with. Precedence is the school one: `2 + 3 * 4` is {{fact 01-values-types-functions/demos/EvalArithmetic#noParens eval}}.

:::figure I5 caption="What you're looking at: double (1 + 2), where double n is n + n, rewritten two ways, adding first or unfolding double first; each arrow replaces one piece by an equal piece, and both paths reach the same value." misread="the order Lean computes in decides the value"

### ℕ in Lean is not the ℕ inside ℤ

On paper ℕ sits inside ℤ, and 5 − 7 = −2 is a fact about ℤ. Lean's `Nat` is a type of its own, and every function on it is **total**: it returns a `Nat` at every input. So `Nat` subtraction must answer at 5 − 7, and it answers 0. This is **truncated subtraction**: a − b when a ≥ b, and 0 otherwise.

:::familiar math
Recursion theory calls this monus, a ∸ b. `Nat` division is the floor ⌊a/b⌋, and `%`, read "mod", is the remainder: 7 = 2 · {{fact 01-values-types-functions/demos/FloorDivision#natDiv eval}} + {{fact 01-values-types-functions/demos/FloorDivision#natMod eval}}.
:::

| On paper | In Lean | Lean's value |
|---|---|---|
| 5 − 7 in ℤ | `(5 : Int) - 7` | {{fact 01-values-types-functions/demos/NatTruncates#intSub eval}} |
| 5 ∸ 7 | `(5 : Nat) - 7` | {{fact 01-values-types-functions/demos/NatTruncates#natSub eval}} |
| ⌊7/2⌋ | `7 / 2` | {{fact 01-values-types-functions/demos/FloorDivision#natDiv eval}} |
| 7 mod 2 | `7 % 2` | {{fact 01-values-types-functions/demos/FloorDivision#natMod eval}} |
| ⌊−7/2⌋ | `(-7 : Int) / 2` | {{fact 01-values-types-functions/demos/FloorDivision#intDivNeg eval}} |
| 7 divided by −2 | `(7 : Int) / (-2)` | {{fact 01-values-types-functions/demos/FloorDivision#intDivNegDivisor eval}} |
| 7/0, undefined | `7 / 0` | {{fact 01-values-types-functions/demos/FloorDivision#divZero eval}} |

<!-- lint-allow: number reason=the misread is the figures.json register text for I19; 0 is a point on the number line, not a count -->
:::figure I19 caption="What you're looking at: the same subtraction, 5 − 7, on the integer line and on the natural-number line. On the integers it lands on −2; the naturals have nothing below zero, so it stops at zero." misread="ℕ subtraction is an error at 0"

With a positive divisor, division on `Int` also rounds down. In general Lean's `Int` division is Euclidean: the remainder is never negative, so `(7 : Int) / (-2)` is {{fact 01-values-types-functions/demos/FloorDivision#intDivNegDivisor eval}}, with remainder {{fact 01-values-types-functions/demos/FloorDivision#intModNegDivisor eval}}. Division by zero gives 0, a **junk value**: a total function must return something where the mathematics has none. So in Lean the law `x / x = 1` needs the hypothesis x ≠ 0.

**Where the subtraction happens.** On paper ↑(a ∸ b), the cast into ℤ of a natural difference, and ↑a − ↑b, the difference of the casts, differ whenever b > a. In Lean the type of the whole expression decides which one you get. `↑`, read "cast", marks a conversion Lean inserted from `Nat` to `Int`:

```lean
/-- info: ↑5 - 7 : Int -/
#guard_msgs in
#check ((5 : Nat) - 7 : Int)
```

The outer `Int` cast the 5 before the subtraction, so the value is {{fact 01-values-types-functions/demos/CastArrow#castSub eval}}, not 0. Two refunds that look alike, from `demos/CastArrow.lean`:

```lean
/-- The refund written directly: the result is an `Int`. -/
def refundDirect (paid fee : Nat) : Int := paid - fee

/-- The difference of two natural numbers, as a natural number. -/
def diff (paid fee : Nat) : Nat := paid - fee

/-- The same refund, with the difference first given a name. -/
def refundNamed (paid fee : Nat) : Int := diff paid fee
```

`refundDirect 30 50` is {{fact 01-values-types-functions/demos/CastArrow#refundDirect eval}}: ↑a − ↑b. `refundNamed 30 50` is {{fact 01-values-types-functions/demos/CastArrow#refundNamed eval}}: ↑(a ∸ b), because `diff` subtracted on `Nat` before anything was cast.

:::from-math
Mathlib, the library of mathematics for Lean, writes ℕ for this same `Nat`, so truncated subtraction and floor division hold there too. People who formalize mathematics either cast to ℤ before they subtract, as `refundDirect` does, or carry a hypothesis b ≤ a beside every a − b.
:::

### Functions are terms

`def square (n : Nat) : Nat := n * n` reads "`square` of `n`, a `Nat`, is a `Nat`, defined as n times n"; `:=` is read "is defined as". A function needs no name: `fun x => x * x`, read "fun x maps to x times x", is the map x ↦ x², and `(· + 1)`, read "dot plus one", is `fun x => x + 1`. `if c then a else b` chooses between two values, as a definition by cases does on paper.

f(x) is written `f x`, and f(x, y) is written `f x y`. Application binds tighter than any operator: `double 2 + 1` is (double 2) + 1 = {{fact 01-values-types-functions/demos/ApplicationBinds#noParens eval}}, and `double (2 + 1)` is {{fact 01-values-types-functions/demos/ApplicationBinds#parens eval}}.

:::fold Write something before opening: what is the type of a function of two arguments, and what is `average 4`?
Lean's answer, from `demos/FunctionTypes.lean`:

```lean
/-- info: average : Nat → Nat → Nat -/
#guard_msgs in
#check (average)

/-- info: average 4 : Nat → Nat -/
#guard_msgs in
#check average 4
```

Read `Nat → Nat → Nat` as "Nat to Nat to Nat".
:::

The arrow groups to the right: `Nat → Nat → Nat` is `Nat → (Nat → Nat)`. Application groups to the left: `average 4 7` is `(average 4) 7`. `average` takes one `Nat` and returns a function that waits for the second; `average 4` is that function, of type `Nat → Nat`. Lean has no functions of two arguments. This is **currying**.

:::figure I133 caption="What you're looking at: average as a box with one input slot. Put 4 in, and out comes a new box, average 4, with one slot of its own; put 7 in, and out comes a number." misread="multi-argument functions are primitive"

:::from-math
Currying is the bijection Hom(A × B, C) ≅ Hom(A, Hom(B, C)) that sends f to a ↦ (b ↦ f(a, b)). Schönfinkel used it in 1924 to reduce many-place functions to one-place ones; Curry built on it, and it carries his name.
:::

Functions are values, and a function may take one: `twice f x := f (f x)` applies `f` two times, and `twice square 3` is (3²)² = {{fact 01-values-types-functions/demos/CurryTwice#squareTwice eval}}. Commit b's call fails because `(4, 7)` fills the first slot with a pair.

:::fold Write something before opening: what does `average(4, 7)` do, with no space?
It fails differently from commit b's call. In `demos/NoSpaceCall.lean` the line is `def middle : Nat := average(4, 7)`. Lean reads `average` alone, a function where a `Nat` was expected, then stops at the parenthesis:

{{output 01-values-types-functions/demos/NoSpaceCall}}
:::

### Arguments Lean fills in

In `twice {α : Type} (f : α → α) (x : α)`, the curly braces make the type variable `α` an **implicit argument**: you never write it, and Lean fills it by matching the types it sees, which is called **unification**. In `twice square 3`, `square : Nat → Nat` forces α = `Nat`, as the types of f and g fix the sets in g ∘ f that you never write. With nothing to match, the LAB's `#check (twice)` showed `?m.1`. By hand, `(α := Nat)` names the argument, and `@twice`, read "at twice", makes every implicit argument explicit:

```lean
/-- info: twice : (Nat → Nat) → Nat → Nat -/
#guard_msgs in
#check twice (α := Nat)

/-- info: 20 -/
#guard_msgs in
#eval @twice Nat (· * 2) 5
```

An implicit argument is not a default. `always` is the constant function: `always n` takes one more argument of type `α` (named `_`, since the body never uses it) and returns `n`. Nothing in `always 5` fixes `α`, so the definition fails:

```lean
def always {α : Type} (n : Nat) : α → Nat := fun _ => n
```

```lean
/--
error: don't know how to synthesize implicit argument `α`
  @always ?m.3 5
context:
⊢ Type
---
error: Failed to infer type of definition `five`
-/
#guard_msgs in
def five := always 5
```

Plain Lean can also make arguments up. With its option `autoImplicit` on, a typo in a theorem statement becomes a new variable, and you prove a different theorem without a word from Lean. The course turns the option off in every file, so an unknown name in a signature is an error:

```lean
/--
error: Unknown identifier `a`

Note: It is not possible to treat `a` as an implicitly bound variable here because the `autoImplicit` option is set to `false`.
-/
#guard_msgs in
def firstOf {α : Type} (x : α) (_ : a) : α := x
```

The slip is `a` for `α`. With the option on, the same line is accepted, with one more implicit argument, placed first:

:::preview the slip with autoImplicit on
From `demos/AutoImplicitOn.lean`, the only course file that turns the option on:

```lean
set_option autoImplicit true in
/-- Meant: the first of two values of the same type. The slip: `a` where `α` was meant. -/
def firstOf {α : Type} (x : α) (_ : a) : α := x

/-- info: @firstOf : {a : Sort u_1} → {α : Type} → α → a → α -/
#guard_msgs in
#check @firstOf
```

`a` became an implicit argument of its own, ahead of `α`, and `Sort u_1` says it may be any type at all, propositions included.
:::

### A test is a theorem about one input

`#guard e` evaluates a yes-or-no expression and stops the build unless it is `true`. A test can also be a theorem: `example : double 3 = 6 := by decide` states the equation and proves it. Read its colon as "has type": the statement is a type, and the proof is a value of that type. `example` is a theorem with no name; `theorem double_three : … := …` names one. `by` starts a tactic proof, a list of steps that build the proof.

Lean has two equalities, and they have different types (`demos/EqualsTwoWays.lean`):

```lean
/-- info: double 3 = 6 : Prop -/
#guard_msgs in
#check double 3 = 6

/-- info: double 3 == 6 : Bool -/
#guard_msgs in
#check double 3 == 6
```

`=` builds a **proposition**, a `Prop`: a claim, which needs a proof. `==`, read "test-equals", computes a `Bool`. `#eval` and `#guard` run either one, deciding the claim when they can, and build no proof. Two tactics are new:

- `rfl` proves an equation whose two sides compute to the same value. Its name is short for reflexivity, a = a.
- `decide` proves a yes-or-no statement by evaluating it, and the kernel, Lean's small trusted checker ({{lesson 00-04}}), checks that computation again. Treat it as a black box with a territory.

```lean
example : double 3 = 6 := rfl

example : double 3 = 6 := by rfl

example : double 3 = 6 := by decide
```

`rfl` works after `:=` or after `by`. A false test is not a warning. It is an error, and the file does not check:

```lean
/--
error: Tactic `decide` proved that the proposition
  double 3 = 7
is false
-/
#guard_msgs in
example : double 3 = 7 := by decide
```

`decide`'s territory has three borders. **No free variables, and an algorithm:** a free variable stops it, though a bounded one, as in `∀ n, n < 5 → n * n < 25`, is fine; and Lean must have an algorithm for the statement, which it calls `Decidable` (lesson 10-02). With a free `n`, it refuses at once:

```lean
/--
error: Expected type must not contain free variables
  sumTo n = triangle n

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
example (n : Nat) : sumTo n = triangle n := by decide
```

The `+revert` hint is not the fix: no finite computation settles every `n`. **Small enough:** the computation must fit Lean's recursion limit. **Unfoldable:** some definitions, such as Euclid's subtraction algorithm in the fold below, are sealed: Lean will not unfold them while it elaborates. In the last two cases `#guard` still answers, by running the code, but builds no proof.

:::figure I195 caption="What you're looking at: three ways to check a computation. #guard runs code and yields no proof; rfl and decide each build a proof the kernel checks; none of them settles sumTo n = triangle n for every n." misread="`decide` can prove any true statement about numbers"

:::preview how far decide reaches
From `demos/DecideLimits.lean`. `#guard` checks the sum, `decide` stops at Lean's recursion limit, and a bounded `∀` is within reach:

```lean
#guard sumTo 1000 == 500500

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : sumTo 1000 = 500500 := by decide
```

```lean
-- A variable is fine when it is bounded: `decide` checks each `n` below 5 in turn.
example : ∀ n, n < 5 → n * n < 25 := by decide
```
:::

:::deeper Why decide stops at some definitions
`gcdSub` in `demos/DecideLimits.lean` computes a greatest common divisor by repeated subtraction. It does not call itself on n − 1 or on a smaller piece of its input, so Lean justifies the recursion by a measure that decreases (well-founded recursion). Lean seals definitions by well-founded recursion (marks them irreducible), so `decide`'s own evaluation stops at `gcdSub` and never builds a proof:

```lean
#guard gcdSub 12 18 == 6

/--
error: Tactic `decide` failed to reduce
  @decide (gcdSub 12 18 = 6) (instDecidableEqNat (gcdSub 12 18) 6)
to `true` or `false`.

After unfolding the instances `instDecidableEqNat` and `Nat.decEq`, reduction got stuck at
  (gcdSub 12 18).beq 6
-/
#guard_msgs in
example : gcdSub 12 18 = 6 := by decide
```

The kernel itself is not sealed off. `decide +kernel` skips the elaborator's evaluation and hands the computation to the kernel, which unfolds `gcdSub` and succeeds:

```lean
-- The kernel itself can unfold `gcdSub`: with `+kernel`, `decide` skips its own evaluation and
-- hands the computation to the kernel, which succeeds.
example : gcdSub 12 18 = 6 := by decide +kernel
```
:::

:::paper
Claim: sumTo 4 = 10. By the definition of `sumTo`, sumTo 4 = 4 + sumTo 3 = 4 + 3 + sumTo 2 = 4 + 3 + 2 + sumTo 1 = 4 + 3 + 2 + 1 + sumTo 0 = 4 + 3 + 2 + 1 + 0, which is 10. ∎

That is the `decide` proof in prose: unfold the definition, then compute. The claim that sumTo n = n(n + 1)/2 for every n has a different paper proof, an induction on n, and chapter 08 writes it in Lean.
:::

### What a test cannot say

The chapter 00 hook checked forty inputs. This line checks the claim sumTo n = triangle n at 101 inputs at once; `List.range 101` is the list 0, 1, …, 100, and `.all` asks whether the test holds at each:

```lean
-- Every input from 0 to 100 at once (the line from chapter 00's hook).
#guard (List.range 101).all (fun n => sumTo n == triangle n)
```

It passes, and it settles those inputs and no others. The `decide` message above and the stuck `sumTo n` in the LAB say the same from the other side: no computation reaches every value of a variable.

:::from-math
Gauss's argument: write S = 0 + 1 + … + n forwards and backwards and add the two rows term by term. Each of the n + 1 columns sums to n, so 2S = n(n + 1). That is a proof for every n at once; Lean's version is an induction.
:::

:::not-proved
The two theorems in `FastLane`, `euler_forty` and `sumTo_four`, establish one input each, and nothing about any other n. They are about the definitions as written: had `triangle` a typo, `sumTo_four` would be a theorem about the typo. The kernel checked `decide`'s computation, so the trust is the kernel's, as in {{lesson 00-04}}. Axioms the file relies on: {{fact 01-values-types-functions/examples/FastLane axioms}}. The `#guard` line over 101 inputs produced no proof at all; it ran code.
:::

## IN YOUR EDITOR

With your workbench set up ({{lesson 00-05}}), open `chapters/01-values-types-functions/examples/FastLane.lean`. Comments that start with `-- @` are labels for the course's tools; ignore them. Put the cursor on line {{fact 01-values-types-functions/examples/FastLane#euler40 line}}, the line `#eval euler 40`. The Infoview shows its value, {{fact 01-values-types-functions/examples/FastLane#euler40 eval}}. Change 40 and watch the value follow. Then check the whole file from the repository root:

```sh
./prove check chapters/01-values-types-functions/examples/FastLane.lean
```

You should see:

:::expected 01-values-types-functions/examples/FastLane

"goal met: pass" covers both theorems. The exercises below are checked with `./prove check 01-00`; before you start, both are in the starter state, with a `sorry` in each GAP, a region of the file marked for your answer.

## PRACTICE

**Warm-up** (`01-00-ex1`, five predictions): five expressions on `Nat` and `Int`. Predict each value on paper with the rules of REASON, then write it as a plain number. Write the number itself; the check refuses a copy of the expression, because the point is that you work out the value. In the browser: {{live 01-values-types-functions/exercises/00-ex1-predict-then-evaluate/FastPredictions}}

**Core** (`01-00-ex2`, the pattern that breaks): put n points on a circle in general position, so that no three chords meet at one point inside, and draw every chord; with up to five points the regions double each time. You prove the five-point test with a tactic from this lesson, then find by evaluation the first n where doubling fails. In the browser: {{live 01-values-types-functions/exercises/00-ex2-the-pattern-that-breaks/CircleRegions}}

Only the GAP regions are yours to edit.

:::exercises

## EXPLAIN IT

Open `chapters/01-values-types-functions/NOTES.md` (run `./prove notes 01` first if it does not exist yet) and answer the three prompts under 01-00, about `regions_five` and `firstFailure` from the Core exercise:

1. What I proved, and why the statement says what I meant.
2. Which hypothesis or definition, if changed, breaks it.
3. What this proof does not establish.

The theorem has no hypotheses, so for the second prompt ask which definition it depends on; for the third, think of other numbers of points. Compare your answers with "01-00 check your explanation" in `chapters/01-values-types-functions/HINTS.md`.

## CARDS

```card
id: 01-00-a
q: In Lean, what are `(5 : Nat) - 7` and `(7 : Nat) / 2`, and why?
a: The rules decide: Nat subtraction stops at zero, so the first is 0; Nat division rounds down, so the second is the floor of 3.5. Every function returns a value.
```

```card
id: 01-00-b
q: How does Lean read `average (4, 7)`, and how do you pass two arguments?
a: As one argument, the pair (4, 7), which is the wrong type; write `average 4 7`.
```
