---
id: 01-02
title: Every value has a type
minutes: 37
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: [Nat, Int, Bool, String, "#check", (e : T), /, "%", -, -x, <, ≤, ">", ≥, true, false, string literal]
requires: []
lens: both
lab: none
figures: [I19, I192, I193]
recall: [01-01-a, 01-01-b, 00-01-a]
skills: [reading-goals, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. Two are from {{lesson 01-01}}: how precedence decides the value of `2 + 3 * 4`, and why the order of rewriting cannot change a value. One is from {{lesson 00-01}}: what an evaluation tells you about the inputs it was not given. Keep the last one in mind. This lesson ends on it.

## COMMIT

Every number in {{lesson 01-01}} was a **natural number**: 0, 1, 2, 3 and so on, with no negatives and no fractions. Mathematicians write the set of natural numbers ℕ; Lean calls them `Nat`. Lean also has the **integers**, ℤ, written `Int` in Lean: …, −2, −1, 0, 1, 2, …. To say which kind of number you mean, write the number, a colon and the kind, in parentheses: `(5 : Nat)` is read "5, as a natural number", and `(5 : Int)` is read "5, as an integer".

Two predictions. Answer from what you know about numbers; nothing in this course has told you the rule yet.

```commit
id: a
kind: choice
prompt: Two evaluations on natural numbers: `(5 : Nat) - 7`, read "5, as a natural number, minus 7", and `(7 : Nat) / 2`, read "7, as a natural number, divided by 2". What does Lean print for each?
choice: x | -2 and 3.5 | misc=M51
choice: z | 0 and 3.5 | misc=M67
choice: w | an error for the first, 3 for the second | misc=nat-sub-errors
choice: y | 0 and 3 | correct
feedback: x | That is the answer on paper, where a result may be negative or a fraction. A natural number is neither: `Nat` has no −2 and no 3.5, and an operation on two natural numbers returns a natural number. So Lean must give some natural number for each. Which one, and why, is this lesson.
feedback: y | Right. On `Nat`, subtraction stops at zero and division rounds down. REASON explains why Lean's designers chose both rules, and what they cost you.
feedback: z | You applied one rule and not the other. 3.5 is not a natural number either, so `/` on `Nat` cannot return it. It rounds down, and the part it drops is available separately, as the remainder.
feedback: w | Many languages stop with an error on an operation that has no answer. Lean's `Nat` subtraction does not: it returns a natural number for every pair of inputs, with no error and no warning.
```

```commit
id: b
kind: choice
prompt: `#eval 5 - 7`, with no type written anywhere. What does Lean print?
choice: y | 0: a numeral with nothing to fix its type is a `Nat` | correct
choice: x | -2: with no type written, 5 and 7 are ordinary numbers | misc=M9
choice: z | an error: Lean must be told which kind of number 5 is | misc=numeral-needs-type
choice: w | 2: the distance between 5 and 7 | misc=sub-swaps
feedback: x | Lean has no "ordinary numbers" without a type: every value it computes has one. When nothing in the line says which, Lean chooses, and the choice decides the answer.
feedback: y | Right. With nothing else to go on, Lean reads 5 and 7 as natural numbers, so this is the subtraction of commit a.
feedback: z | That would be a safe design, and some languages have it. Lean has a default instead: a numeral with nothing to fix its type gets a type chosen for it, and the line runs.
feedback: w | Lean does not swap the two numbers or measure a distance. `5 - 7` means 5 minus 7, and on natural numbers that has no answer below zero, so the result is the natural number closest to it.
```

## LAB

The lab is a file you run. Open `chapters/01-values-types-functions/examples/Types.lean` in your editor, or in the browser: {{live 01-values-types-functions/examples/Types}}

It has two kinds of line. `#eval e` prints the value of `e`, as in {{lesson 01-01}}. `#check e` (read "check") prints `e`, a colon, and the **type** of `e`: the kind of value it is. `#check` does not compute anything; it only says what kind of thing `e` is.

Before you open the file, fill in this table on paper. For each expression, write its type and its value. Two symbols are new: `-7` is minus seven, and `/` is read "divided by".

| Expression | Type | Value |
|---|---|---|
| `5 - 7` | ? | ? |
| `(5 : Int) - 7` | ? | ? |
| `7 / 2` | ? | ? |
| `(-7 : Int) / 2` | ? | ? |
| `7 / 0` | ? | ? |

Then put the cursor at the end of each `#check` and `#eval` line, and compare what the Infoview shows with what you wrote. Then change things. Replace `(5 : Int)` by `(5 : Nat)`, predict, and look. Remove a type from a line, predict, and look. Try `#eval (5 : String)` and read what Lean says. Undo each change before the next.

:::reveal a
Lean prints {{fact 01-values-types-functions/demos/NatTruncates#natSub eval}} for `(5 : Nat) - 7` and {{fact 01-values-types-functions/demos/FloorDivision#natDiv eval}} for `7 / 2` on `Nat`. Neither is the paper answer, and neither is an error. On `Nat`, subtraction stops at zero, because no natural number lies below 0. Division rounds down: it counts the whole 2s that fit in 7, and what is left over is the remainder, `7 % 2`, which Lean evaluates to {{fact 01-values-types-functions/demos/FloorDivision#natMod eval}}. On the integers the subtraction is the one from school: `(5 : Int) - 7` evaluates to {{fact 01-values-types-functions/demos/NatTruncates#intSub eval}}.
:::

:::misconception M51 src=chapters/01-values-types-functions/demos/NatTruncates.lean
Subtraction on `Nat` is not the subtraction of school arithmetic. It is **truncated subtraction**: a − b is the usual difference when b is at most a, and 0 when b is larger. "Truncated" means cut off: the part below zero is dropped. Lean gives no error and no warning: zero is a natural number like any other.
:::

:::misconception M67 src=chapters/01-values-types-functions/demos/FloorDivision.lean
`/` on `Nat` is not real division with the decimals hidden. It counts how many whole copies of the divisor fit, which is the same as dividing on paper and rounding down. The part it drops is not lost: `%` gives it back as the remainder.
:::

:::reveal b
Lean prints {{fact 01-values-types-functions/demos/NatTruncates#bareSub eval}}. The numerals 5 and 7 carry no type, so Lean chose one: `Nat`, the type it gives a numeral when nothing else decides. From there it is the subtraction of commit a.

Here is your table, filled in from Lean's output:

| Expression | Type | Value |
|---|---|---|
| `5 - 7` | `Nat` | {{fact 01-values-types-functions/examples/Types#natSub eval}} |
| `(5 : Int) - 7` | `Int` | {{fact 01-values-types-functions/examples/Types#intSub eval}} |
| `7 / 2` | `Nat` | {{fact 01-values-types-functions/examples/Types#natDiv eval}} |
| `(-7 : Int) / 2` | `Int` | {{fact 01-values-types-functions/examples/Types#intDiv eval}} |
| `7 / 0` | `Nat` | {{fact 01-values-types-functions/examples/Types#divZero eval}} |
:::

:::misconception M9 src=chapters/01-values-types-functions/demos/NumeralTypes.lean
A numeral such as `5` is not an untyped number that becomes whatever a line needs. Lean gives every numeral one type when it reads the line, `Nat` unless something says otherwise, and the arithmetic happens in that type. {{lesson 02-05}} shows the mechanism that lets one numeral stand for values of several types.
:::

## REASON

### One value, one type

If you picked "-2 and 3.5", you computed the way you would on paper, where a number is a number. In Lean, every value belongs to exactly one **type**, and the type decides what each operation does. `#check` shows the type. Here it is on a bare numeral and on the same numeral with a type written:

```lean
/-- info: 5 : Nat -/
#guard_msgs in
#check 5

/-- info: 5 : Int -/
#guard_msgs in
#check (5 : Int)
```

As in {{lesson 01-01}}, the comment above each command is what Lean printed, locked in by `#guard_msgs`. Read `5 : Nat` aloud as "5 has type Nat": a colon between an expression and a type is read "has type". The same colon, inside parentheses, makes a **type ascription**: `(e : T)` is read "e, of type T", and tells Lean which type you mean. `(5 : Int)` is not the natural number 5 turned into an integer. It is the integer 5, read as an integer from the start.

Four types carry most of this chapter:

| Type | Read | Some values | Used for |
|---|---|---|---|
| `Nat` | "nat" | `0`, `1`, `5` | counts, sizes, positions: no negatives |
| `Int` | "int" | `-2`, `0`, `5` | integers, negatives included |
| `Bool` | "bool" | `true`, `false` | the answer to a yes-or-no question |
| `String` | "string" | `"Prove It"` | text, between double quotes |

```lean
/-- info: "Prove It" : String -/
#guard_msgs in
#check "Prove It"

/-- info: Bool.true : Bool -/
#guard_msgs in
#check true
```

`Bool.true` is the full name of `true`. It lives in the namespace `Bool`, as the names of a course file live in the file's namespace ({{lesson 01-01}}).

:::figure I192 caption="What you're looking at: four types drawn as fenced regions, each holding a few of its values; a bare 5 lands in Nat, (5 : Int) lands in Int, and two ascriptions a type cannot hold are refused." misread="Lean converts a value to whatever type is needed"

:::familiar math
If you write proofs, think of a type as a set for now: `Nat` is ℕ, `Int` is ℤ, and `5 : Nat` is close to 5 ∈ ℕ. Two differences matter already. A value has one type, so the natural number 5 and the integer 5 are two different values. And `x ∈ S` is a proposition that may be false, while `x : α` is not a statement at all: Lean checks it when it reads the line. {{lesson 32-01}} shows what Lean uses for a set.
:::

### A numeral with no type written

In commit b nothing fixed the type of 5 and 7, and Lean chose `Nat`. When the other numerals in an expression carry no type of their own, one ascription fixes them all. `-` takes two numbers of the same type and returns one more of that type, so in `(5 : Int) - 7` the 7 is an `Int` too, and the whole subtraction happens on `Int`. In `(4 : Nat) - 6 + 10` every number is a `Nat`, and each operation in turn, from the left, is a `Nat` operation: `4 - 6` stops at 0, and the value is {{fact 01-values-types-functions/examples/Types#chainNat eval}}. The same line on `Int` is {{fact 01-values-types-functions/examples/Types#chainInt eval}}.

A minus sign in front of a numeral changes the choice. It asks for a type with negatives; `Nat` has none, and Lean's default type for a negated numeral is `Int`. The same file pins it:

```lean
/-- info: -5 : Int -/
#guard_msgs in
#check -5
```

What if you ask a type for a value it does not have?

```lean
/--
error: failed to synthesize instance of type class
  OfNat String 5
numerals are polymorphic in Lean, but the numeral `5` cannot be used in a context where the expected type is
  String
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
#check (5 : String)
```

Read it in plain words. "Failed to synthesize" means "could not find". Lean keeps a table of what each type supports, and `OfNat String 5` is the entry it looked for: a way to read the numeral 5 as a `String`. There is none. "Polymorphic" means the numeral `5` can stand for values of several types (`Nat`, `Int` and others), but `String` is not one of them. The `Hint` line is a debugging aid you will not need. `(-3 : Nat)` fails the same way, with `Neg Nat` as the missing entry: no way to put a minus sign in front of a natural number. Lean refuses both. It does not round −3 up to 0, and it does not turn 5 into the text "5".

### Comparisons answer yes or no

`≥`, read "is at least" and typed `\ge`, compares two numbers; `≤`, read "is at most" and typed `\le`, is its mirror, and `<`, read "is less than", leaves out equality. A comparison answers yes or no, and `#eval` prints the answer as `true` or `false`, the two values of `Bool` (`demos/QuotaCheck.lean`):

```lean
-- A comparison answers yes or no; `#eval` prints the answer as `true` or `false`.
/-- info: true -/
#guard_msgs in
#eval 7 ≥ 5

/-- info: false -/
#guard_msgs in
#eval 7 ≤ 5
```

{{lesson 01-05}} says what kind of thing a comparison is before `#eval` answers it.

### Subtraction stops at zero

Every operation in Lean has a type, which says what it takes and what it returns. Subtraction on `Nat` takes two natural numbers and returns a natural number, for every pair of inputs. A function that returns a value for every input is **total**. Lean's arithmetic is total, and so is every function you define in this course. So `(5 : Nat) - 7` must be some natural number. ℕ has no −2. Lean's designers chose 0: when b is larger than a, a − b is 0.

:::fold Write something before opening: why zero, and not an error?
An error is not a natural number. A subtraction that could fail would need a type that says so, "a `Nat`, or a failure", and every expression that subtracts would have to handle the failure. Lean keeps `a - b` a plain `Nat` and moves the work to you: where b might be larger than a, your code or your statement must say what you meant.
:::

<!-- lint-allow: number reason=the misread text is the I19 register row, and its 0 is a point on the number line, not a count -->
:::figure I19 caption="What you're looking at: the subtraction 5 − 7 drawn as a walk to the left on two number lines; on ℤ it lands on −2, on ℕ it stops at 0, against the wall below which ℕ has nothing." misread="ℕ subtraction is an error at 0"

### Division rounds down

`/` on `Nat` counts how many whole copies of the divisor fit: `7 / 2` is {{fact 01-values-types-functions/demos/FloorDivision#natDiv eval}}. `%`, read "mod" and typed with the percent key, gives what is left over: `7 % 2` is {{fact 01-values-types-functions/demos/FloorDivision#natMod eval}}. The two together lose nothing. Quotient times divisor, plus remainder, gives back the number you started from: `7 / 2 * 2 + 7 % 2` evaluates to {{fact 01-values-types-functions/examples/Types#rebuild eval}}.

On `Int`, with a positive divisor, division still rounds down, toward the smaller number. So `(-7 : Int) / 2` is {{fact 01-values-types-functions/demos/FloorDivision#intDivNeg eval}}, not −3, and `(-7 : Int) % 2` is {{fact 01-values-types-functions/examples/Types#intMod eval}}: the remainder is never negative, and the rebuild still works, giving {{fact 01-values-types-functions/examples/Types#rebuildInt eval}}. A negative divisor keeps that rule, the remainder at 0 or above, so it does not round down: `(7 : Int) / (-2)` is {{fact 01-values-types-functions/demos/FloorDivision#intDivNegDivisor eval}}.

And division by zero? `7 / 0` is {{fact 01-values-types-functions/demos/FloorDivision#divZero eval}}, and `7 % 0` is {{fact 01-values-types-functions/examples/Types#modZero eval}}. On paper 7 / 0 has no meaning. In Lean `/` is total, like `-`, so it needs some value, and Lean's convention is 0. Values like this one are called **junk values**: answers a function gives where the mathematics has none.

:::figure I193 caption="What you're looking at: 7 cut into whole blocks of 2 and a remainder r; below it, −7 reached by whole blocks of 2 below zero, plus r. There the quotient q is negative: −3.5 rounded down, not toward 0." misread="`n / 2` on `Nat` is an approximation of the real quotient"

### The same rule, two places

:::two-handed math name="the integer line"
In ℤ, subtraction undoes addition: a − b + b = a for every a and b. You use this law without noticing whenever you move a term across an equation. In ℕ, with truncated subtraction, it holds exactly when b is at most a, because then nothing was cut off. When b is larger, a − b is 0, and 0 + b is b, not a. In Lean, `(2 : Nat) - 6 + 6` evaluates to {{fact 01-values-types-functions/examples/Types#lawNat eval}}, while `(2 : Int) - 6 + 6` evaluates to {{fact 01-values-types-functions/examples/Types#lawInt eval}}. On `Nat`, rearranging the terms of an expression can change its value. The Core exercise finds the first input where the law breaks.
:::

:::two-handed code name="the quota check"
A gateway, the program that lets requests through to a service, keeps each customer's remaining tokens, the units of use they have left. It should refuse a request that costs more than the customer has left. Its check is `remaining - cost ≥ 0`. Here is a customer with 0 tokens asking for 500, once on each type:

```lean
/-- info: 0 -/
#guard_msgs in
#eval (0 : Nat) - 500

/-- info: true -/
#guard_msgs in
#eval (0 : Nat) - 500 ≥ 0

/-- info: -500 -/
#guard_msgs in
#eval (0 : Int) - 500

/-- info: false -/
#guard_msgs in
#eval (0 : Int) - 500 ≥ 0
```

On `Nat` the check answers `true`, so the gateway serves a request it should refuse. On `Int` it answers `false` and refuses. The check is fine; the type made it useless.
:::

:::fold Write something before opening: on Nat, is there any request the quota check refuses?
None. A natural number is never below 0, so `remaining - cost` is always at least 0, whatever the two numbers are, and the check always answers `true`. That is an argument, not an evaluation: Lean evaluated one request. A check that can never fail is dead code: code that runs and never changes what happens. {{lesson 01-03}}'s Core exercise rewrites it so that it can.
:::

:::lean src=chapters/01-values-types-functions/demos/NatTruncates.lean
On `Nat`, `a - b` is 0 whenever b is at least a; on `Int` it is the usual difference. A numeral with nothing to fix its type is a `Nat`, so `5 - 7` with no type written is a `Nat` subtraction.
:::

:::from-code
`Nat` and `Int` have no largest value and never overflow: `2 ^ 64` evaluates to {{fact 01-values-types-functions/examples/FirstEvals#big eval}}. Integer division in C and Java rounds toward zero, so -7 / 2 is -3 there; Lean rounds down when the divisor is positive, as Python does, and keeps the remainder at 0 or above for every divisor. A floating-point type exists too, `Float`, and a number with a decimal point is a `Float` (pinned in `demos/NumeralTypes.lean`). Proofs avoid it, because its arithmetic rounds and laws such as (a + b) + c = a + (b + c) fail for it. In this course, numbers in proofs are `Nat` and `Int`.
:::

:::from-math
Lean's subtraction on ℕ is the operation some texts call monus, written a ∸ b: the larger of a − b and 0. On ℕ, `n / m` is ⌊n/m⌋ and `n % m` is the remainder in the division algorithm n = m · q + r with 0 ≤ r < m; on ℤ with m > 0 the same holds. Division by zero is 0 by convention, so a Lean statement about n / m says m ≠ 0 where it needs it; Mathlib's real numbers use the same convention, x / 0 = 0. None of this is a new arithmetic: each operation is a total function that agrees with yours wherever yours is defined.
:::

### Where the subtraction happens

An ascription around a whole expression can move its arithmetic to another type. Here the 5 is a `Nat`, but the whole difference must be an `Int` (`demos/CastArrow.lean`):

```lean
/-- info: ↑5 - 7 : Int -/
#guard_msgs in
#check ((5 : Nat) - 7 : Int)
```

The arrow `↑`, read "cast", is how Lean displays a conversion it inserted: the natural number 5, turned into the integer 5. You never type `↑` yourself, and the course's checks refuse it. To ask for a conversion, write an ascription: around the whole expression, as here, or around one name, as in `(paid : Int) - fee`, which `demos/CastArrow.lean` evaluates to {{fact 01-values-types-functions/demos/CastArrow#refundCast eval}} at 30 and 50. Then 7 is read as an `Int`, the subtraction happens on `Int`, and the value is {{fact 01-values-types-functions/demos/CastArrow#castSub eval}}. Lean inserts a cast only where a conversion between two types is registered, as from `Nat` to `Int`.

The same thing decides two refunds that look alike. Both return an `Int`; the second computes the difference first, in a helper whose result is a `Nat`:

```lean
/-- The refund written directly: the result is an `Int`. -/
def refundDirect (paid fee : Nat) : Int := paid - fee

/-- The difference of two natural numbers, as a natural number. -/
def diff (paid fee : Nat) : Nat := paid - fee

/-- The same refund, with the difference first given a name. -/
def refundNamed (paid fee : Nat) : Int := diff paid fee
```

`refundDirect 30 50` is {{fact 01-values-types-functions/demos/CastArrow#refundDirect eval}}: the result must be an `Int`, so `paid` and `fee` are cast and subtracted as integers. `refundNamed 30 50` is {{fact 01-values-types-functions/demos/CastArrow#refundNamed eval}}: `diff` subtracted on `Nat`, which stopped at 0, before the result became an `Int`. Where an expression is computed can matter as much as what it says. The chapter's review item is a refund with this bug.

:::not-proved
Every value in this lesson came from evaluating one expression at the numbers written in it. That `(5 : Nat) - 7` evaluates to 0 says nothing about `6 - 9` until you evaluate it or reason about it. Nothing here is a proof: Lean ran code and printed values, and no theorem was stated. The quota check was shown to serve one request it should refuse, 500 tokens against 0 left; that it serves every request is an argument in prose, not a checked statement.
:::

## IN YOUR EDITOR

Open `chapters/01-values-types-functions/examples/Types.lean` and put the cursor at the end of line {{fact 01-values-types-functions/examples/Types#quotaNatServe line}}, the line `#eval (0 : Nat) - 500 ≥ 0`. The Infoview shows {{fact 01-values-types-functions/examples/Types#quotaNatServe eval}}. Change `Nat` to `Int` on that line, predict the answer, and look again. Then undo the change.

Check this lesson's exercises from the repository root:

```sh
./prove check 01-02
```

Before you fill any GAP, the Warm-up reports its starter state, one `sorry` warning per value you still have to write:

:::expected 01-values-types-functions/exercises/02-ex1-type-then-value/TypeThenValue

## PRACTICE

**Warm-up** (`01-02-ex1`, about five minutes): five expressions on `Nat` and `Int`. Read each one's type first, then predict its value, then write the value. In the browser: {{live 01-values-types-functions/exercises/02-ex1-type-then-value/TypeThenValue}}

**Core** (`01-02-ex2`, about eight minutes): a pair of expressions that school algebra says are equal, the first input where a − b + b = a breaks on `Nat`, and a request the quota check lets through although the customer cannot pay. In the browser: {{live 01-values-types-functions/exercises/02-ex2-algebra-that-nat-breaks/NatAlgebra}}

You write numbers only, in both items, and every answer is 0 or more. Write the number itself; the check refuses a copy of the expression, because the point is that you work out the value.

:::exercises

## EXPLAIN IT

Open `chapters/01-values-types-functions/NOTES.md` (run `./prove notes 01` first if it does not exist yet) and answer the three prompts under 01-02, about the quota check `remaining - cost ≥ 0` with `remaining` and `cost` of type `Nat`:

1. What this code computes, in my own words.
2. On which inputs it might surprise me.
3. What a test of it can and cannot tell me.

Compare your answers with "01-02 check your explanation" in `chapters/01-values-types-functions/HINTS.md`.

## CARDS

```card
id: 01-02-a
q: Why do `(5 : Nat) - 7` and `(5 : Int) - 7` differ?
a: Nat subtraction stops at zero, so the first is 0; Int has negative numbers, so the second is the school answer.
```

```card
id: 01-02-b
q: What do `7 / 2` and `7 / 0` give on Nat, and by which rules?
a: Division rounds down, so the first is the whole part of 3.5; division by zero gives 0 by Lean's convention.
```
