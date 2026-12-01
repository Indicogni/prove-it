---
id: 01-01
title: Expressions and `#eval`
minutes: 35
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: [#eval, \and, \to, namespace … end, +, "*"]
requires: []
lens: both
lab: evaluation-stepper
lab_model: 01-values-types-functions/demos/RewriteOrder
figures: [I5, I41, I191]
recall: [00-05-a, 00-03-a, 00-01-a]
skills: [reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back from chapter 00: the command that tells you your workbench is ready ({{lesson 00-05}}), how to read `⊢` aloud ({{lesson 00-03}}), and what an evaluation of Euler's polynomial at forty inputs told you about the forty-first ({{lesson 00-01}}). The last one matters most today. This lesson is about `#eval` itself: what it computes, how, and what it does not tell you.

## COMMIT

In chapter 00 you ran `#eval` lines that someone else wrote. From this lesson on, you write them. An **expression** is a piece of code that stands for a value: a number such as `7`, an operation such as `2 + 3`, or a function applied to an argument, such as `euler 40`. To **evaluate** an expression is to work out its value. `#eval` (read "eval") is the command that asks Lean to do that and print the result.

Two predictions. The first needs only school arithmetic; the second needs only the idea of a definition.

```commit
id: a
kind: number
prompt: Lean evaluates `#eval 2 + 3 * 4`. What number does it print?
answer: {{fact 01-values-types-functions/demos/EvalArithmetic#noParens eval}}
band: exact | Right. Multiplication binds tighter than addition, so Lean reads the line as `2 + (3 * 4)`.
band: close | Not right, though near it. Precedence gives the line exactly one value, with no rounding: multiply 3 by 4, then add 2, and compare. | misc=misreads-the-tree
band: low | Too low. Both operations make the number larger, so the value is more than any of the numbers in the line. Multiply 3 by 4 first, then add 2. | misc=misreads-the-tree
band: high | Too high. There is one multiplication and one addition, each done once: 3 times 4, then 2 more. | misc=misreads-the-tree
band: other | Not the value Lean prints. If you said 20, you added first, then multiplied: you read the line from left to right, as `(2 + 3) * 4`. Lean does what school algebra does, multiplication before addition. For any other number, draw the line as a tree first, as REASON does, then compute from the bottom up. | misc=reads-left-to-right
```

The second prediction uses a function. The line `def double (n : Nat) : Nat := n + n` defines `double`: given a natural number `n`, it returns `n + n`. {{lesson 01-03}} teaches you to write lines like it; here you only read it.

```commit
id: b
kind: choice
prompt: `double n` is defined as `n + n`. Lean can start on `double (1 + 2)` by adding 1 + 2, or by unfolding `double`, that is, replacing it by its body. Does the order change the value?
choice: x | Yes: adding first and unfolding first lead to different expressions with different values. | misc=order-changes-value
choice: z | It can: `n` might be changed between its two uses in `n + n`, so the second may differ. | misc=runs-like-cpu
choice: w | Neither works: `double` needs a finished number such as 3, not the sum `1 + 2`. | misc=expression-not-value
choice: y | No: each step replaces a piece by an equal piece, so both orders reach one value. | correct
feedback: x | Try both orders on paper. Adding first gives `double 3`, then `3 + 3`. Unfolding first gives `(1 + 2) + (1 + 2)`, then `3 + 3`. The two paths meet, and from there they are the same path.
feedback: y | Right. Each replacement swaps a piece of the expression for something equal to it, so no choice of order can change the value. The lab shows both orders.
feedback: z | Nothing can change `n`. In `double`, `n` is a name for the argument, like the x in f(x) = x + x; it is not a box whose contents a later line could replace. Both uses of `n` mean the same `1 + 2`.
feedback: w | An argument can be any expression of the right kind. `1 + 2` is a natural number, like `3`; its value is worked out when it is needed.
```

## LAB

### Run it

Open `chapters/01-values-types-functions/examples/FirstEvals.lean` in your editor, or the browser version: {{live 01-values-types-functions/examples/FirstEvals}}

```lean
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FirstEvals
Lesson 01-01: your first `#eval` lines. Put the cursor at the end of an `#eval` line and read the
value in the Infoview. Predict each value before you look. Natural numbers only, plus one line
of text; other types come in lesson 01-02.
-/
namespace FirstEvals

/-- `double n` is `n + n`. Lesson 01-03 shows how to write a definition like this one. -/
def double (n : Nat) : Nat := n + n

-- Which operation does Lean do first?
#eval 2 + 3 * 4 -- @at e1

-- A function applied to an expression that is not yet a number.
#eval double (1 + 2) -- @at e2

-- Euler's polynomial n * n + n + 41 at n = 40, from chapter 00.
#eval 40 * 40 + 40 + 41 -- @at euler

-- 2 to the power 64: in many languages this number does not fit in a machine integer.
#eval 2 ^ 64 -- @at big

-- Two pieces of text, joined.
#eval "Prove" ++ " It" -- @at text

end FirstEvals
```

Put the cursor at the end of the line `#eval 2 + 3 * 4` (line {{fact 01-values-types-functions/examples/FirstEvals#e1 line}}). The Infoview, the panel beside the file, shows the value. Then move to each later `#eval` line in turn, and say your prediction before you look. The lines that start with `--` are comments: Lean ignores them, and they are for you. In the last line, `++`, read "append", joins two pieces of text. Ignore the `-- @at e1` tags at the ends of lines; the course uses them to point at a line.

:::reveal a
Lean prints {{fact 01-values-types-functions/demos/EvalArithmetic#noParens eval}} for `2 + 3 * 4`, and {{fact 01-values-types-functions/demos/EvalArithmetic#parens eval}} for `(2 + 3) * 4`. The two lines have the same numbers and the same operations in the same order; only the parentheses differ, and they change the value. Multiplication binds tighter than addition, so without parentheses `3 * 4` is computed as one piece and its value is added to `2`. REASON draws both expressions as trees.
:::

### Evaluation as rewriting

Now take `double (1 + 2)`, the line after it. "Find the value" means a list of **frames**: each frame is an expression, and each one is equal to the frame before it. Step through two orders of the same expression, then Euler's polynomial n * n + n + 41 from {{lesson 00-01}} at n = 40:

:::lab evaluation-stepper model=01-values-types-functions/demos/RewriteOrder caption="What you're looking at: double (1 + 2) in two orders, adding first and unfolding double first, and Euler's value at 40, one rewrite per frame; Lean checked every pair of neighbouring frames."
Press **Next** and read each "why" before the next frame. Then switch to the second trace and compare where the two orders meet.
:::

The `#eval` line agrees: {{fact 01-values-types-functions/demos/RewriteOrder#doubleValue eval}} for `double (1 + 2)`, and {{fact 01-values-types-functions/demos/RewriteOrder#eulerValue eval}} for Euler's value at 40.

:::reveal b
Both orders reach {{fact 01-values-types-functions/demos/RewriteOrder#doubleValue eval}}. Adding first and unfolding first are two different paths, and they meet at `3 + 3`. No name changed its value along the way, and `double` did not need a finished number before it could start: `double (1 + 2)` is a fine expression, and each frame is an equal expression with less work left in it.
:::

## REASON

### What #eval does

If you said 20 for `2 + 3 * 4`, you read the line from left to right, the way you read a sentence: two plus three is five, times four is twenty. Lean does not, and neither does school algebra.

Start with the words. An **expression** is built from a few kinds of pieces: numbers such as `40`; operations that combine two expressions, such as `+` (read "plus"), `*` (read "times") and `^` (read "to the power"); and a function name applied to arguments, such as `double 3`. A **value** is an expression that cannot be worked out any further, such as `6`. To **evaluate** an expression is to find its value.

`#eval e` evaluates the expression `e` and prints its value. In the editor, the value appears in the Infoview when your cursor is on the line. In the course's files you also see this form, where `#guard_msgs in` applies to the one command after it:

```lean
/-- info: 14 -/
#guard_msgs in
#eval 2 + 3 * 4
```

The comment above the `#eval` line holds what Lean printed, and `#guard_msgs` makes the course's build fail if Lean ever prints something else.

:::lean src=chapters/01-values-types-functions/demos/EvalArithmetic.lean
`#eval` prints the value of the expression written in it. It settles nothing about any other expression, and nothing about the same expression with other numbers in it.
:::

### Precedence decides the tree

A line of text is flat, but an expression has structure: each operation takes two inputs, and an input may itself be an operation. Draw it as a tree.

:::figure I191 caption="What you're looking at: three expressions drawn as trees; each operation is a card over its two inputs, and the numbers are the leaves. A card is computed after the cards below it." misread="Lean works through an expression from left to right, in the order it is written"

Two rules decide the shape of the tree, and the shape decides the value.

- **Precedence.** Multiplication and division bind tighter than addition and subtraction, so in `2 + 3 * 4` the `*` card sits lower, and its value feeds the `+`. Parentheses override precedence: in `(2 + 3) * 4`, the `+` sits lower.
- **Grouping.** In a chain of additions and subtractions, or of multiplications and divisions, Lean groups from the left. `10 - 3 - 2` means `(10 - 3) - 2`, which is {{fact 01-values-types-functions/demos/EvalArithmetic#leftFirst eval}}. With parentheses on the right, `10 - (3 - 2)` is {{fact 01-values-types-functions/demos/EvalArithmetic#rightFirst eval}}.

:::fold Write something before opening: in 2 * 3 + 4 * 5, does it matter which product Lean computes first?
No. Both products sit below the `+` card, side by side, and neither feeds the other. Computing `2 * 3` first or `4 * 5` first gives the same two numbers for the `+` to add. The tree fixes what feeds what; it leaves free the order of work on parts that do not feed each other.
:::

One more rule, and it binds tightest of all. **Application**, a function name followed by a space and an argument, comes before any operator. So `double 2 + 1` is `(double 2) + 1`, whose value is {{fact 01-values-types-functions/demos/ApplicationBinds#noParens eval}}; to double the sum, write `double (2 + 1)`, whose value is {{fact 01-values-types-functions/demos/ApplicationBinds#parens eval}}. In a tree, `double` is a card with one input. The Core exercise uses this rule.

### Evaluation is rewriting

How is the value found? In the LAB, each frame came from the one before it by one **rewrite**: a piece of the expression was replaced by something equal to it. There are two kinds of rewrite in this lesson:

- **Compute**: an operation on two numbers is replaced by its value. `1 + 2` becomes `3`.
- **Unfold**: a function applied to an argument is replaced by the function's body, with the argument put in place of the input's name. `double 3` becomes `3 + 3`.

To unfold, Lean needs the definition. `def double (n : Nat) : Nat := n + n` names the rule "take `n`, return `n + n`". `(n : Nat)` says the input `n` is a natural number, the `: Nat` after it says the result is one too, and `:=` is read "is defined as". {{lesson 01-03}} teaches you to write such lines.

:::figure I5 caption="What you're looking at: double (1 + 2) rewritten in two orders, adding first on the left and unfolding double first on the right. Each arrow names its kind of rewrite; the paths meet at 3 + 3." misread="the order Lean computes in decides the value"

The order of rewrites does not matter because each rewrite replaces a piece by an equal piece. So every frame is equal to the first one, and every path that ends at a value ends at the same value. If you picked "adding first and unfolding first lead to different values", the two paths in figure I5 are the reply.

If you picked "`n` might be changed between its two uses", you pictured a variable as a box whose contents a later line can replace. That picture fits languages with assignment. It does not fit here. In `double`, `n` is a name for the argument, like the x in f(x) = x + x, and nothing can change it. The value of `double (1 + 2)` is whatever is left when no rewrite applies.

The machine that runs `#eval` does pick an order: like most languages, it computes the argument `1 + 2` first, then runs `double` on 3. Rewriting is the specification that the machine's answer must agree with, so the order the machine picks cannot change the value.

:::fold Write something before opening: if the order never matters, why do precedence and parentheses matter?
They do not choose an order of work. They choose which expression you wrote. `2 + 3 * 4` and `(2 + 3) * 4` are two different trees, so two different expressions, and each has its own value. Once the tree is fixed, every order of rewriting it gives that tree's value.
:::

:::deeper
Two facts stand behind the main text, and they are different. The first is the argument already given: every rewrite replaces a piece by an equal piece, so any value you reach equals the expression you started from. That gives uniqueness of the value, provided each path ends. The second is **confluence**: two different rewrites of one expression can always be continued until they meet again, even before anything is known about values. Alonzo Church and J. Barkley Rosser proved it in 1936 for the lambda calculus, a small language of functions that Lean's core descends from (the Church–Rosser theorem). Programs that print, read or change state are different: there, order matters, and Lean writes them in a separate style that spells the order out.
:::

### Two examples, one shape

Both examples below are evaluated by rewriting, and both end at a single value.

:::two-handed code name="the double example"
`double (1 + 2)` has a function applied to an expression that is not yet a number. One path computes the argument first, the other unfolds `double` first; both reach {{fact 01-values-types-functions/demos/RewriteOrder#doubleValue eval}}. The machine computes the argument first, as most languages do; on paper you may do either, and get the same value.
:::

:::two-handed math name="the Euler value"
At n = 40, Euler's polynomial is `40 * 40 + 40 + 41`. Rewriting it from the tree gives {{fact 01-values-types-functions/demos/RewriteOrder#eulerValue eval}}. In {{lesson 00-01}} you saw that this number is 41 squared, and `#eval 41 * 41` gives {{fact 00-the-claim-that-held/examples/Euler#square41 eval}} too. Two different expressions with the same value: on paper, 40 · 40 + 40 + 41 = 40 · 41 + 41 = 41 · 41, a rewrite at each equals sign, this time with algebra instead of arithmetic.
:::

:::from-code
`#eval` is like a REPL (a prompt that evaluates what you type), with two differences. There is no assignment: no line changes the value of a name. And an expression has one value, whatever order the work is done in. Arithmetic on `Nat` is exact, with no overflow: `#eval 2 ^ 64` prints {{fact 01-values-types-functions/examples/FirstEvals#big eval}}, one more than the largest unsigned 64-bit integer.
:::

:::from-math
Evaluation is substitution and simplification, as in algebra: replace a defined symbol by its definition, replace an arithmetic expression by its value. `Nat` is ℕ, the natural numbers 0, 1, 2 and so on, of any size: `#eval 2 ^ 64` prints {{fact 01-values-types-functions/examples/FirstEvals#big eval}} exactly. Lesson 01-02 shows where `Nat` arithmetic departs from the arithmetic you know.
:::

### The shape of a course file

Look again at `FirstEvals.lean`. Every `.lean` file in this course has the same frame.

- Two comment lines at the top say who may use the file and how (the licence). A line comment starts with `--` and runs to the end of the line.
- A block between `/-!` and `-/` describes the file. A comment between `/--` and `-/` sits right above a definition and describes it.
- `namespace FirstEvals` opens a **namespace**: a named area for definitions. `end FirstEvals` closes it. Inside, `double` is really `FirstEvals.double`. Several course files define a `double`, among them this one and `demos/RewriteOrder.lean`; the namespaces keep the names apart. Every course file opens a namespace named after the file. Lesson 01-06 explains namespaces in full.

### Typing symbols

Chapter 00 gave you the spoken reading of six symbols. In the editor you type each one the same way: a backslash, a short abbreviation, then a space. `\to` then a space gives `→`. The same abbreviations work in the browser version.

:::figure I41 caption="What you're looking at: the reading card from chapter 00 with a third column: the backslash abbreviation that types each symbol, kept in one place for every later lesson." misread="you must type Unicode by hand"

The card is your reference; you need no symbol from it today. Lesson 01-02 uses `\le` and `\ge` for `≤` and `≥`, and lesson 01-04 uses `\a` for `α`.

:::not-proved
An `#eval` shows one value of one expression. It covers no other input: the value of `double (1 + 2)` says nothing about `double 1000`, just as forty evaluations of Euler's polynomial said nothing about the forty-first. It also produces no proof: `#eval` runs the code through Lean's compiler and evaluator, no proof is built, and so the kernel checks nothing. Lesson 01-05 contrasts this with a test written as a theorem.
:::

## IN YOUR EDITOR

Open `chapters/01-values-types-functions/examples/FirstEvals.lean` and put the cursor at the end of line {{fact 01-values-types-functions/examples/FirstEvals#e2 line}}, the `#eval double (1 + 2)` line. The Infoview shows {{fact 01-values-types-functions/examples/FirstEvals#e2 eval}}. Change `1 + 2` to `(1 + 2) * 2`, predict the value from the tree, and look again. Then undo the change.

Check this lesson's exercises from the repository root:

```sh
./prove check 01-01
```

To check the worked file on its own, run `./prove check chapters/01-values-types-functions/examples/FirstEvals.lean`. You should see:

:::expected 01-values-types-functions/examples/FirstEvals

## PRACTICE

**Warm-up** (`01-01-ex1`): five arithmetic expressions; predict each value from its tree, then write the number in its GAP. In the browser: {{live 01-values-types-functions/exercises/01-ex1-predict-the-value/PredictValues}}

**Core** (`01-01-ex2`): two small functions, `inc` and `triple`, nested and next to operators. Rewrite `triple (inc 4)` in two orders and record one frame of each, then find three values. In the browser: {{live 01-values-types-functions/exercises/01-ex2-two-functions-two-orders/TwoFunctions}}

Each exercise file marks the places for your answers as **GAP** regions: a line `-- >>> GAP`, a `sorry` for you to replace, and a line `-- <<< GAP`; only those regions are yours to edit. You write numbers only, in both items. Write the number itself; the check refuses a copy of the expression, because the point is that you work out the value.

:::exercises

## EXPLAIN IT

Open `chapters/01-values-types-functions/NOTES.md` (run `./prove notes 01` first if it does not exist yet) and answer the three prompts under 01-01, about `inc` and `triple` from the Core exercise:

1. What this code computes, in my own words.
2. On which inputs it might surprise me.
3. What a test of it can and cannot tell me.

Code with no input of its own still has prompts to answer: for the second, the surprise is in how an expression is written, such as `triple 2 + 1`, rather than in an input. Compare your answers with "01-01 check your explanation" in `chapters/01-values-types-functions/HINTS.md`.

## CARDS

```card
id: 01-01-a
q: How does Lean group `2 + 3 * 4`, and why?
a: As 2 + (3 * 4): multiplication binds tighter than addition, so Lean multiplies first and adds second.
```

```card
id: 01-01-b
q: Lean evaluates `double (1 + 2)`. Does it matter whether it adds first or unfolds `double` first?
a: No. Each step replaces an expression by an equal one, so both orders reach the same value.
```
