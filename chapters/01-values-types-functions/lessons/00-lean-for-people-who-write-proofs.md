---
id: 01-00
title: Lean for people who write proofs, part 1
minutes: 43
track: core
branch: spine
lane: math-fast
for_paths: []
experimental: false
explain: proof
introduces: [rfl, decide (plain)]
constructs: ["#eval", \and, \to, namespace … end, +, "*", def, Nat, Int, Bool, String, "#check", (e : T), /, "%", -, -x, <, ≤, ">", ≥, true, false, string literal, fun x => …, →, f x y, if … then … else, (· + 1), "{α}", "@f", (α := Nat), set_option, autoImplicit, Type, "#guard", example, theorem, by, :, =, ==, rfl]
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

This lesson is for readers who write proofs, with little or no programming behind them. In one sitting it covers what {{lesson 01-01}} to {{lesson 01-05}} teach slowly; 01-06 is on every path.

Three cards come back from chapter 00: what forty evaluations say about the input 40 ({{lesson 00-01}}), how to read `⊢` ({{lesson 00-03}}), and what to check before you say "Lean accepted it" ({{lesson 00-04}}).

## COMMIT

The three predictions below are a placement check: they test where Lean parts from paper. The reveal of the last one says what to do with your result.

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

`def twice {α : Type} (f : α → α) (x : α) : α := f (f x)` applies `f` two times, for any type `α` (read "alpha"). The curly braces mark an argument that Lean fills in itself. `#check` asks Lean for the type of an expression.

```commit
id: c
kind: choice
prompt: With no argument that could say what `α` is, what does `#check (twice)` show where `α` was?
choice: x | `Nat`, the default type for numbers. | misc=M10
choice: y | An unknown: a placeholder for the `α` that Lean has not filled. | correct
choice: z | `α` itself, as the definition writes it. | misc=check-shows-the-signature
feedback: x | Braces mark an argument that Lean fills, not one with a default. A numeral on its own becomes a `Nat`, but there is no numeral here, and nothing else says what `α` is.
feedback: y | Right. Lean fills `α` by matching the types of the other arguments. With none given, it has nothing to match, and it shows a placeholder. The reveal shows the line.
feedback: z | `#check @twice` shows the signature with `α`. In `(twice)`, Lean fills the argument in braces at once, as it does at every use of `twice`; with nothing to match, what it fills in is a placeholder, not `α`.
```

## LAB

Open the course's file for this lesson in your browser; you install nothing:

{{live 01-values-types-functions/examples/FastLane}}

Each `#eval` line prints its value beside the line, and the value follows every edit you make. Try these, in order:

1. Find `#eval (5 : Nat) - 7` and `#eval (7 : Nat) / 2`, the two expressions of commit a, and read their values. Change `Nat` to `Int` in the first one.
2. Add commit b's line, `#eval average (4, 7)`, above `end FastLane`, the last line, and read the message. Then change it to `#eval average 4 7`.
3. Add commit c's line, `#check (twice)`, above `end FastLane`, then change it to `#check twice square`: the placeholder becomes `Nat`.
4. Change 4 in `#eval sumTo 4` and in `#eval triangle 4`. `sumTo n` is 0 + 1 + … + n, added one number at a time, and `triangle n` is n(n + 1)/2.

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

**How Lean reached a value.** `sumTo` is defined by two lines, one for zero and one for each number after it (chapter 02 teaches this form). Lean evaluates by **rewriting**: it replaces an expression by an equal one until a value is left. Step through `sumTo 3`, then `sumTo n` for a variable `n`:

:::lab evaluation-stepper model=01-values-types-functions/demos/SumToFrames caption="What you're looking at: sumTo 3 rewritten one line of the definition at a time until a number is left, and sumTo n, where no line applies because n is unknown. Lean checked every pair of neighbouring frames."
Press **Next** and read each "why" before the next frame. Then open the second trace.
:::

:::reveal a
"0 and 3": {{fact 01-values-types-functions/demos/NatTruncates#natSub eval}} and {{fact 01-values-types-functions/demos/FloorDivision#natDiv eval}}. On `Int` the subtraction gives {{fact 01-values-types-functions/demos/NatTruncates#intSub eval}}. Neither is an error: every Lean function returns a value at every input.
:::

:::misconception M51 src=chapters/01-values-types-functions/demos/NatTruncates.lean
Subtraction on `Nat` is not the subtraction of ℤ used on natural numbers. Where the ℤ answer is negative, `Nat` answers zero, with no error and no warning.
:::

:::misconception M67 src=chapters/01-values-types-functions/demos/FloorDivision.lean
`Nat` division is not the rational quotient, rounded later. It is the floor: `average 4 7` is the floor of 11/2.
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

`×` is read "times": `A × B` is the type of pairs. `?m.4` and `?m.6` are unknowns Lean had not settled. Write `average 4 7`; its value is {{fact 01-values-types-functions/demos/FunctionTypes#average47 eval}}.
:::

:::misconception M86 src=chapters/01-values-types-functions/demos/TupleCall.lean
f(x, y) on paper is `f x y` in Lean. A comma inside parentheses builds a pair, and a pair is one argument.
:::

:::reveal c
"An unknown". A type with a placeholder in it, from `demos/ImplicitTwice.lean`:

```lean
/-- info: twice : (?m.1 → ?m.1) → ?m.1 → ?m.1 -/
#guard_msgs in
#check (twice)
```

`?m.1` is Lean's placeholder for the `α` it has not filled. Given `square : Nat → Nat`, as in `twice square`, Lean matches the types and the placeholder becomes `Nat`.

**Placement.** Count the predictions you missed. If you missed two or more, take {{lesson 01-01}} to {{lesson 01-05}} instead of this lesson: the same ideas, more slowly. If you missed one, stay, and read its section of REASON slowly: "ℕ in Lean is not the ℕ inside ℤ" for a, "Functions are terms" for b, "Arguments Lean fills in" for c. Your answers are recorded only in this browser.
:::

:::misconception M10 src=chapters/01-values-types-functions/demos/ImplicitNothingToGoOn.lean
Braces do not make an argument optional, and Lean keeps no default type for it. With nothing to match, `#check` shows a placeholder and a definition is refused (REASON, "Arguments Lean fills in").
:::

## REASON

<!-- lint-allow: lens reason=math fast lane for proof writers; 01-01 to 01-05 carry the code halves -->

### Lean computes

If you picked "-2 and 3.5", you computed in ℤ and ℚ, as a page of mathematics would; Lean computed in `Nat`.

**The loop.** A Lean file is a list of commands, and each command's output sits beside its line. Symbols are typed with a backslash:

| Symbol | Read | Keys |
|---|---|---|
| `→` | "to" | `\to` |
| `∧` | "and" | `\and` |
| `α` | "alpha" | `\a` |
| `≤` | "at most" | `\le` |
| `·` | "dot" | `\.` |

**One expression, one type.** A numeral with nothing to fix its type is a `Nat`, and an ascription `(e : T)`, read "e, of type T", fixes the type by hand. `Nat` has no negation, so a negated numeral is an `Int`. In each fence, the comment above a line is what Lean printed, and `#guard_msgs` fails the course's build if that ever changes:

```lean
/-- info: -5 : Int -/
#guard_msgs in
#check -5
```

:::familiar math
A type behaves like a set, with three differences. Every term has one type, up to computation: if two types compute to the same thing, Lean treats them as the same type (definitional equality, chapter 07). So the natural number 5 and the integer 5 are different terms. `x : α` is not a proposition that could be false, as x ∈ S is; it is checked when Lean reads the line. And types are terms with types of their own: `Nat` has type `Type`.
:::

**Evaluation is rewriting.** Each step replaces a piece by an equal piece, so every order that ends at a value ends at the same one: `double (1 + 2)` is {{fact 01-values-types-functions/examples/FastLane#double3 eval}} whether Lean adds first or unfolds `double` first.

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
| ⌊−7/2⌋ | `(-7 : Int) / 2` | {{fact 01-values-types-functions/demos/FloorDivision#intDivNeg eval}} |
| 7/0, undefined | `7 / 0` | {{fact 01-values-types-functions/demos/FloorDivision#divZero eval}} |

<!-- lint-allow: number reason=the misread is the figures.json register text for I19; 0 is a point on the number line, not a count -->
:::figure I19 caption="What you're looking at: the same subtraction, 5 − 7, on the integer line and on the natural-number line. On the integers it lands on −2; the naturals have nothing below zero, so it stops at zero." misread="ℕ subtraction is an error at 0"

On `Int`, the remainder `%` is never negative. Division by zero gives 0, a **junk value**: a total function must return something where the mathematics has none. So in Lean the law `x / x = 1` needs the hypothesis x ≠ 0.

**Where the subtraction happens.** On paper ↑(a ∸ b) and ↑a − ↑b, a cast after or before subtracting, differ whenever b > a; in Lean the type of the whole expression decides which you get. `↑`, read "cast", marks a conversion Lean inserted from `Nat` to `Int`:

```lean
/-- info: ↑5 - 7 : Int -/
#guard_msgs in
#check ((5 : Nat) - 7 : Int)
```

The outer `Int` cast the 5 before the subtraction, so the value is {{fact 01-values-types-functions/demos/CastArrow#castSub eval}}, not 0. A difference computed by a helper that returns a `Nat` is truncated before any cast: in `demos/CastArrow.lean`, 30 − 50 is {{fact 01-values-types-functions/demos/CastArrow#refundDirect eval}} written directly and {{fact 01-values-types-functions/demos/CastArrow#refundNamed eval}} through such a helper.

:::from-math
Mathlib, the library of mathematics for Lean, writes ℕ for this same `Nat`, so truncated subtraction and floor division hold there too. People who formalize mathematics either cast to ℤ before they subtract, or carry a hypothesis b ≤ a beside every a − b.
:::

### Functions are terms

`def square (n : Nat) : Nat := n * n` reads "`square` of `n`, a `Nat`, is a `Nat`, defined as n times n". A function needs no name: `fun x => x * x`, read "fun x maps to x times x", is the map x ↦ x², and `(· + 1)`, read "dot plus one", is `fun x => x + 1`. `if c then a else b` is a definition by cases.

f(x) is written `f x`, and f(x, y) is written `f x y`. Application binds tighter than any operator: `double 2 + 1` is (double 2) + 1 = {{fact 01-values-types-functions/demos/ApplicationBinds#noParens eval}}.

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
Currying is the bijection Hom(A × B, C) ≅ Hom(A, Hom(B, C)) that sends f to a ↦ (b ↦ f(a, b)).
:::

A function may take a function: `twice square 3` is (3²)² = {{fact 01-values-types-functions/demos/CurryTwice#squareTwice eval}}. Commit b's call fails because `(4, 7)` fills the first slot with a pair.

### Arguments Lean fills in

In `twice {α : Type} (f : α → α) (x : α)`, the braces make `α` an **implicit argument**: you never write it, and Lean fills it by matching types, which is called **unification**. In `twice square 3`, `square : Nat → Nat` forces α = `Nat`, as the types of f and g fix the sets in g ∘ f that you never write. By hand, `@twice Nat square 3` (read "at twice") gives every implicit argument, and `(α := Nat)` names one:

```lean
/-- info: twice : (Nat → Nat) → Nat → Nat -/
#guard_msgs in
#check twice (α := Nat)
```

An implicit argument is not a default. `always n` takes one more argument, of any type `α`, ignores it and returns `n`. Nothing in `always 5` fixes `α`, so the definition fails:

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

With Lean's option `autoImplicit` on, a typo in a statement silently becomes a new variable. The course turns it off in every file (`set_option`), so an unknown name in a signature is an error ({{lesson 01-04}}).

### A test is a theorem about one input

`#guard e` stops the build unless the yes-or-no expression `e` evaluates to `true`. A test can also be a theorem: `example : double 3 = 6 := by decide`. Its colon is read "has type": the statement is a type, and the proof is a value of it. `example` is a theorem with no name, `theorem double_three : … := …` names one, and `by` starts a tactic proof.

Lean has two equalities, and they have different types (`demos/EqualsTwoWays.lean`):

```lean
/-- info: double 3 = 6 : Prop -/
#guard_msgs in
#check double 3 = 6

/-- info: double 3 == 6 : Bool -/
#guard_msgs in
#check double 3 == 6
```

`=` builds a **proposition**, a `Prop`: a claim, which needs a proof. `==`, read "test-equals", computes a `Bool`. `#eval` and `#guard` run either, and build no proof. Two tactics are new:

- `rfl` proves an equation whose two sides compute to the same value. Its name is short for reflexivity, a = a.
- `decide` proves a yes-or-no statement by evaluating it, and the kernel, Lean's small trusted checker ({{lesson 00-04}}), checks that computation again.

```lean
example : double 3 = 6 := rfl

example : double 3 = 6 := by rfl
```

A false test is an error, not a warning:

```lean
/--
error: Tactic `decide` proved that the proposition
  double 3 = 7
is false
-/
#guard_msgs in
example : double 3 = 7 := by decide
```

`decide`'s territory has three borders. **No free variables:** a bounded variable, as in `∀ n, n < 5 → n * n < 25`, is fine, and Lean must have an algorithm for the statement (`Decidable`, {{lesson 10-02}}). With a free `n`, it refuses at once:

```lean
/--
error: Expected type must not contain free variables
  sumTo n = triangle n

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
example (n : Nat) : sumTo n = triangle n := by decide
```

The `+revert` hint is not the fix: no finite computation settles every `n`. **Small enough:** `sumTo 1000 = 500500` exceeds Lean's recursion limit. **Unfoldable:** Lean will not unfold some sealed definitions. In those two cases `#guard` still answers, by running the code, but builds no proof ({{lesson 01-05}}).

:::figure I195 caption="What you're looking at: three ways to check a computation. #guard runs code and yields no proof; rfl and decide each build a proof the kernel checks; none of them settles sumTo n = triangle n for every n." misread="`decide` can prove any true statement about numbers"

:::paper
Claim: sumTo 4 = 10. By the definition of `sumTo`, sumTo 4 = 4 + sumTo 3 = 4 + 3 + sumTo 2 = 4 + 3 + 2 + sumTo 1 = 4 + 3 + 2 + 1 + sumTo 0 = 4 + 3 + 2 + 1 + 0, which is 10. ∎

That is the `decide` proof in prose: unfold the definition, then compute. That sumTo n = n(n + 1)/2 for every n needs an induction on n, which chapter 08 writes in Lean.
:::

### What a test cannot say

This line checks sumTo n = triangle n at the inputs 0 to 100 (`List.range 101`):

```lean
-- Every input from 0 to 100 at once (the line from chapter 00's hook).
#guard (List.range 101).all (fun n => sumTo n == triangle n)
```

It passes, and settles those inputs and no others.

:::from-math
Gauss's argument: write S = 0 + 1 + … + n forwards and backwards and add the two rows term by term. Each of the n + 1 columns sums to n, so 2S = n(n + 1). That is a proof for every n at once; Lean's version is an induction.
:::

:::not-proved
The two theorems in `FastLane`, `euler_forty` and `sumTo_four`, establish one input each. They are about the definitions as written: had `triangle` a typo, `sumTo_four` would be a theorem about the typo. The kernel checked `decide`'s computation, so the trust is the kernel's, as in {{lesson 00-04}}. Axioms the file relies on: {{fact 01-values-types-functions/examples/FastLane axioms}}. The `#guard` line over 101 inputs produced no proof at all; it ran code.
:::

## IN YOUR EDITOR

With your workbench set up ({{lesson 00-05}}), open `chapters/01-values-types-functions/examples/FastLane.lean`. Comments that start with `-- @` are labels for the course's tools; ignore them. Put the cursor on line {{fact 01-values-types-functions/examples/FastLane#euler40 line}}, the line `#eval euler 40`. The Infoview shows its value, {{fact 01-values-types-functions/examples/FastLane#euler40 eval}}. Then check the whole file from the repository root:

```sh
./prove check chapters/01-values-types-functions/examples/FastLane.lean
```

You should see:

:::expected 01-values-types-functions/examples/FastLane

"goal met: pass" covers both theorems. Check the exercises below with `./prove check 01-00`; each starts with a `sorry` in each GAP, the region of the file marked for your answer.

## PRACTICE

**Warm-up** (`01-00-ex1`, five predictions): five expressions on `Nat` and `Int`. Predict each value on paper with the rules of REASON, then write it as a plain number; the check refuses a copy of the expression. In the browser: {{live 01-values-types-functions/exercises/00-ex1-predict-then-evaluate/FastPredictions}}

**Core** (`01-00-ex2`, the pattern that breaks): draw every chord between n points on a circle, no three chords meeting inside; up to five points, the regions double each time. Prove the five-point test with a tactic from this lesson, then find by evaluation the first n where doubling fails. In the browser: {{live 01-values-types-functions/exercises/00-ex2-the-pattern-that-breaks/CircleRegions}}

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
