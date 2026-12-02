<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 01 · Values, types and functions

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the labs and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, the lesson's figures, one worked example that is not an exercise, the real surprises with Lean's real output (copied from the course's generated output on the pinned toolchain), and where to read more.

**The running examples.** The same few definitions come back in every lesson, so each new idea lands on something you have already evaluated.

| Name | Definition | Where it matters |
|---|---|---|
| `double` | `double n` is `n + n` | 01-01 (evaluation as rewriting), 01-03 (functions), 01-05 (tests) |
| `average` | `average a b` is `(a + b) / 2`, rounded down | 01-03 (currying, `average(4, 7)`), 01-05 (a bug a test can miss) |
| `square` | `square n` is `n * n` | 01-03, 01-04 (`twice square`) |
| `twice` | `twice f x` is `f (f x)` | 01-03 (a function as an argument), 01-04 (any type `α`) |
| `sumTo` | 0 + 1 + … + n, one number at a time | 01-05, 01-00 (tests against the closed form n(n + 1)/2) |
| `Shop`, `Library` | two namespaces that both define `withTax` | 01-06 |

**Words this chapter uses.** An **expression** is a piece of code that has a value, such as `2 + 3 * 4`. To **evaluate** it is to compute that value. A **type** is the kind of value an expression has, such as `Nat`. A **definition** gives a name to a value or a function. An **argument** is a value you give a function. An **implicit argument** is one Lean fills in itself. A **namespace** is a prefix that groups names, such as `Nat` in `Nat.succ`.

## 01-00 · Lean for people who write proofs, part 1

**The idea.** Lean is a programming language and a proof checker in one, and a proof writer can read most of it through the table below. Three differences are places where your paper value and Lean's can part: `Nat` is a type of its own, not the non-negative part of `Int`; every `def` is total: it returns a value even where the mathematics has none; and a function of two arguments is a function that returns a function.

| On paper | In Lean | What to watch |
|---|---|---|
| ℕ, ℤ | `Nat`, `Int` | two separate types; a bare numeral is a `Nat` |
| x ∈ ℕ, "x is a natural number" | `x : Nat`, read "x has type Nat" | one type per expression; `#check` prints it |
| a − b on ℕ | `a - b` | truncated: 0 when b is at least a (monus, a ∸ b) |
| ⌊a/b⌋, a mod b | `a / b`, `a % b` | `/` rounds down, on `Int` too when b > 0; the `Int` remainder is never negative |
| a/0, undefined | `a / 0` | 0, so that `/` is total; x / x = 1 needs x ≠ 0 |
| f(x), f(x, y) | `f x`, `f x y` | `f (x, y)` passes one argument, a pair |
| f : A × B → C | `f : A → B → C` | curried; `f a` is a function `B → C` |
| x ↦ x² | `fun x => x * x` | `(· + 1)` is `fun x => x + 1` |
| "define f(n) = n²" | `def square (n : Nat) : Nat := n * n` | `:=` is read "is defined as" |
| f ∘ g with the domain left unwritten | an implicit argument `{α : Type}` | filled by unification, never by a default |
| "check the case n = 4" | `#eval`, `#guard` | runs code; produces no proof |
| one closed equation, proved by computing | `rfl`, `decide` | `decide` needs no free variables (a bounded one is fine), a small computation, and definitions Lean has not sealed |
| Theorem. P. Proof. … ∎ | `theorem name : P := by …` | `example` is the same with no name |

**Worked example** (`examples/FastLane.lean`, all the chapter's definitions in one file). Euler's polynomial `euler n := n * n + n + 41` from chapter 00 gives a prime for every n up to 39; at 40 it is a square, and one closed equation says so:

```lean
theorem euler_forty : euler 40 = 41 * 41 := by decide
```

On paper: 40 · 40 + 40 + 41 = 40 · 41 + 41 = 41 · 41. `decide` computes both sides and the kernel checks it: one input proved, no other n.

**The real mistakes.** Reading `(5 : Nat) - 7` as −2 or as an error (M51); reading `7 / 2` as 3.5 (M67); writing `average (4, 7)` for two arguments (M86); taking `{α}` for an optional default (M10); trusting Lean to catch a misspelled type variable, which it does only with `autoImplicit` off (M11); and reading 101 passing tests as a proof for every n (M2).

**More from the lesson.** That sumTo n = n(n + 1)/2 for every n needs an argument: Gauss's pairing gives 2S = n(n + 1), and chapter 08 writes it as an induction; `decide` refuses a statement with a free variable (`demos/ForEveryInput.lean`). Mathlib's ℕ is this same `Nat`, and lesson 31-01 returns to casts and truncation with its tools; junk values such as x / 0 = 0 come back in lesson 12-03. `gcdSub` is sealed because it is defined by well-founded recursion, which chapter 09 teaches. With `autoImplicit` on, a misspelled type variable becomes a second type argument (`demos/AutoImplicitOn.lean`, read-only): `def firstOf (x : α) (_ : a) : α := x` gets the type `{α : Sort u_1} → {a : Sort u_2} → α → a → α`, and `firstOf 1 "one"` passes. `Sort u_1` is a type of types a little more general than `Type`. The lesson's previews and folds now live in the slow lessons: `average(4, 7)` with no space (01-03), the `autoImplicit` slip (01-04), and `decide` at the recursion limit on `sumTo 1000`, stuck at the sealed `gcdSub`, and passing with `decide +kernel` (01-05). On `Int`, division by a negative number keeps the remainder non-negative: `(7 : Int) / (-2)` is −3 with remainder 1 (`demos/FloorDivision.lean`).

## 01-01 · Expressions and `#eval`

**The idea.** An expression is a number, an operation on two expressions (`+` plus, `-` minus, `*` times, `/` divided by, `^` to the power), or a function applied to arguments (`double 3`). A value is an expression with nothing left to work out, such as `6`. `#eval e` evaluates `e` and prints its value; in the editor the value appears in the Infoview beside the line.

An expression is a tree, not a line of text. Three rules decide its shape. Application binds tightest: `double 2 + 1` is `(double 2) + 1`. Then multiplication and division bind tighter than addition and subtraction: `2 + 3 * 4` is `2 + (3 * 4)`. A chain of additions and subtractions (or of multiplications and divisions) groups from the left: `10 - 3 - 2` is `(10 - 3) - 2`. Parentheses override all three. The tree decides the value (figure I191).

![Figure I191: three expressions as trees; precedence and parentheses decide the shape, and the shape decides the value.](figures/I191-expression-is-a-tree.svg)

Evaluation is rewriting: replace a piece of the expression by something equal to it, until a value is left. There are two kinds of rewrite. *Compute* replaces an operation on two numbers by its value. *Unfold* replaces a function applied to an argument by the function's body, with the argument in place of the input's name. Each rewrite keeps the expression equal to the one before, so every order reaches the same value (figure I5). No name changes its value: `n` in `double` is a name for the argument, as x is in f(x) = x + x. The machine behind `#eval` computes arguments first; rewriting is the specification its answer agrees with.

![Figure I5: double (1 + 2) rewritten in two orders; the paths meet at 3 + 3 and end at 6.](figures/I5-3-evaluation-as-rewriting.svg)

Every course file opens `namespace <FileName>` and closes it with `end <FileName>`, so its names cannot clash with another file's (lesson 01-06). Symbols are typed with a backslash, an abbreviation and a space: `\and` gives `∧`, `\to` gives `→`, `\a` gives `α`, `\le` gives `≤` (figure I41).

**For programmers.** `#eval` is a REPL with no assignment: no line changes the value of a name, and an expression has one value whatever the order of work. `Nat` arithmetic is exact and never overflows; `#eval 2 ^ 64` prints the exact number.

**For mathematicians.** This is substitution and simplification, as in algebra. That the order of rewriting cannot change the result is confluence, proved by Church and Rosser in 1936 for the lambda calculus; here it holds because the expressions only compute.

**Worked example** (`demos/RewriteOrder.lean`): Euler's polynomial at 40, one rewrite per line, each pair of neighbouring frames confirmed by Lean.

```lean
-- The math example: Euler's polynomial n * n + n + 41 at n = 40, one operation at a time.
example : 40 * 40 + 40 + 41 = 1600 + 40 + 41 := rfl
example : 1600 + 40 + 41 = 1640 + 41 := rfl
example : 1640 + 41 = 1681 := rfl
```

**The real mistakes.** Reading from left to right: `2 + 3 * 4` is not `(2 + 3) * 4`. Grouping a chain of subtractions from the right: `10 - 3 - 2` is not `10 - (3 - 2)`. Applying a function to everything after it: `double 2 + 1` is not `double (2 + 1)`. Each one is a different tree, so Lean gives no error, only a different value (`demos/EvalArithmetic.lean`, `demos/ApplicationBinds.lean` pin the values with `#guard_msgs`). And reading one `#eval` as a claim about other inputs: it covers the one expression it evaluates.

**Read more.** [Evaluating Expressions](https://lean-lang.org/functional_programming_in_lean/Getting-to-Know-Lean/Evaluating-Expressions/) in Functional Programming in Lean; A. Church and J. B. Rosser, "Some properties of conversion", Transactions of the American Mathematical Society 39 (1936), 472–482.

## 01-02 · Every value has a type

**The idea.** Every value in Lean has exactly one type, and the type decides what each operation does. `#check e` prints `e`, a colon and its type; the colon is read "has type". Four types carry chapter 01: `Nat`, the natural numbers 0, 1, 2, … with no negatives; `Int`, the integers; `Bool`, with the two values `true` and `false`; and `String`, text between double quotes. A **type ascription** `(e : T)`, read "e, of type T", says which type you mean: `(5 : Int)` is the integer 5 from the start, not a natural number converted. A numeral with nothing to fix its type is a `Nat`; a numeral with a minus sign in front is an `Int` by default, since `Nat` has no negation (figure I192).

![Figure I192: four types as fenced regions; a bare 5 lands in Nat, (5 : Int) in Int, and a value a type cannot hold is refused, not converted.](figures/I192-every-value-has-one-type.svg)

Lean's arithmetic is **total**, as is every function you define in this course: it returns a value of its type for every input. That forces two rules on `Nat`. **Subtraction stops at zero** (truncated subtraction): a − b is 0 when b is larger than a, because ℕ has no negative numbers (figure I19). **Division rounds down**: `n / m` counts the whole copies of m in n, and `n % m` (read "mod") is what is left over, so `n / m * m + n % m` gives back n. On `Int` with a positive divisor, division still rounds down, toward the smaller number; for every divisor the remainder is never negative, so `(7 : Int) / (-2)` is −3, not −4 (figure I193, `demos/FloorDivision.lean`). Division by zero gives 0 by convention, and `n % 0` gives n (`demos/FloorDivision.lean` pins both).

![Figure I19: 5 − 7 as a walk to the left on the integer line and on the natural-number line; the second walk stops at 0.](figures/I19-truncated-subtraction-two-lines.svg)

![Figure I193: 7 is three whole blocks of 2 plus 1; −7 is four blocks of 2 below zero plus 1. Division counts the blocks and rounds down; the remainder is never negative.](figures/I193-division-rounds-down.svg)

**For programmers.** `Nat` and `Int` have no size limit and never overflow. `Nat` subtraction is not an error and not a wrap-around: it is a different operation, with no warning when it cuts off. With a positive divisor, integer division rounds toward the smaller number, as in Python, not toward zero, as in C and Java.

**For mathematicians.** Subtraction on ℕ is monus, a ∸ b = max(a − b, 0); `/` and `%` are the quotient and remainder of the division algorithm. Laws of ℤ such as a − b + b = a hold on ℕ only under a hypothesis (here b ≤ a), so a Lean statement about ℕ needs that hypothesis written down.

**Worked example** (`demos/QuotaCheck.lean`): a gateway's check `remaining - cost ≥ 0` (`≥` read "is at least", typed `\ge`), at 0 tokens left and a request for 500.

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

On `Nat` the difference has already stopped at zero before the comparison sees it, so the check never refuses anything; on `Int` it refuses this request.

**The real mistakes.** Reading `(5 : Nat) - 7` as −2 (it is 0) and `7 / 2` as 3.5 (it is 3). Expecting Lean to convert a value to the type you asked for: it refuses instead.

```lean
/--
error: failed to synthesize instance of type class
  Neg Nat

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
#check (-3 : Nat)
```

"Failed to synthesize" means Lean could not find what it looked for: here, a way to put a minus sign in front of a natural number. And an `Int` result is not an `Int` computation: a difference computed on `Nat` and then turned into an `Int` has already stopped at zero (`refundNamed` in `demos/CastArrow.lean`).

**Read more.** [Types](https://lean-lang.org/functional_programming_in_lean/Getting-to-Know-Lean/Types/) in Functional Programming in Lean.

## 01-03 · Functions and arrows

**The idea.** `def double (n : Nat) : Nat := n + n` gives a name to a function: `double` is the name, `(n : Nat)` the parameter with its type, `: Nat` the type of the result, `:=` reads "is defined as", and `n + n` is the body. To apply a function, write the argument after it with a space: `double 21`, `average 4 7`. Parentheses only group; they do not make an argument list. A function's type is written with an arrow: `double : Nat → Nat`, read "Nat to Nat". `average : Nat → Nat → Nat` groups to the right, as `Nat → (Nat → Nat)`: it takes one number and returns a function that takes the other. So `average 4` is a function of type `Nat → Nat`, and `average 4 7` means `(average 4) 7`. That is currying (figure I133); giving only some arguments is partial application.

![Figure I133: average as a box with one input slot; put 4 in, and out comes a box that waits for the second number.](figures/I133-currying-box-returns-a-box.svg)

Functions are values: `fun x => x * x` ("fun x maps to x times x") and `(· + 1)` ("dot plus one") are functions written on the spot, and `twice (f : Nat → Nat) (x : Nat) : Nat := f (f x)` takes one as its first argument. `if c then x else y` chooses between two values of the same type; `absDiff` uses it to subtract the smaller number from the larger, where plain `Nat` subtraction would stop at zero.

**For programmers.** There are no argument lists: `average(4, 7)` is not a call, and `average (4, 7)` passes one pair (figure I194).

![Figure I194: f x y fills two slots, one argument per space; f (x, y) puts one pair into the first slot.](figures/I194-one-space-one-argument.svg)
 Partial application needs no extra syntax, and `average 4` is a closure that keeps the 4. Functions are pure: the same arguments always give the same result.

**For mathematicians.** Application is juxtaposition, f x, as in logic. Currying is the bijection between maps A × B → C and maps A → (B → C). Every function defined with `def` in this course is total, which is why `Nat` subtraction needs a value at 5 − 7.

**Worked example** (`examples/Functions.lean`). Unfold `average 4 7`: put 4 for `a` and 7 for `b` in the body, giving `(4 + 7) / 2`, then `11 / 2`, then 5, because `Nat` division rounds down. `demos/AverageFrames.lean` checks each step with `rfl`.

**The real mistakes.**

- Calling a function the way most languages do (misconception M86). With a space, the pair is one argument, and Lean says so (`demos/TupleCall.lean`):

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

  `?m.4` and `?m.6` stand for types Lean has not worked out yet. With no space, `def middle : Nat := average(4, 7)` gives two errors (`generated/out/01-values-types-functions/demos/NoSpaceCall.txt`): Lean reads `average` alone, then stops at the parenthesis.

```text
error: Type mismatch
  average
has type
  Nat → Nat → Nat
but is expected to have type
  Nat
```

- Expecting `average 4` to be an error, or to fill the missing number with 0. It is a function; `#check average 4` shows `average 4 : Nat → Nat`.
- Asking `#eval` to print a function. `#eval average 4` fails with "could not synthesize a `Repr` or `ToString` instance": `#eval` has no way to show a function (`demos/FunctionsHaveNoPrinter.lean`).

**Read more.** "Functions and Definitions" in [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/Getting-to-Know-Lean/Functions-and-Definitions/); "Function Types" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/The-Type-System/Functions/); Moses Schönfinkel, "Über die Bausteine der mathematischen Logik", Mathematische Annalen 92, 1924.

## 01-04 · Implicit arguments

**The idea.** A function can take a type as an argument. `def twice {α : Type} (f : α → α) (x : α) : α := f (f x)` works for values of any type `α` (read "alpha", typed `\a`); `Type` is the type of types, so `Nat : Type` and `String : Type`. An argument in curly braces is **implicit**: part of the function like any other, but filled by Lean at each call instead of by you. Lean fills it by **unification**, matching the types it sees: in `twice exclaim "hi"`, `exclaim : String → String` must match `α → α`, so `α` is `String` (figure I45). An implicit argument is never optional and has no default. If nothing at the call, not even a declared type, fixes `α`, Lean stops. You can always fill it by hand: by name, `always (α := String) 5`, read "alpha is String", or with `@`, read "at", which makes every argument explicit, in order: `@twice Nat (· * 2) 5`.

![Figure I45: the arguments' types are matched against the slots of twice's signature; one unknown, one answer, every slot filled.](figures/I45-filling-alpha-by-unification.svg)

Three kinds of brackets around an argument are the ones you use for now, and they say who fills it: `( )` you, `{ }` Lean by unification, `[ ]` Lean by searching instances (lesson 02-05) (figure I153). A round-bracket argument may carry a default, `(tip : Nat := 10)`, which a call may leave out (`demos/DefaultArgument.lean`); braces never do. Mathlib also uses `⦃ ⦄`, strict implicit arguments. The option `autoImplicit`, on in plain Lean, turns any unknown name in a signature into a new implicit argument; this course turns it off, so a misspelled name is an error. `set_option` changes an option until the end of the enclosing section or namespace (or the file), or with `in`, for one command.

![Figure I153: three bracket shapes and who fills each; braces are not defaults.](figures/I153-binder-kinds-who-fills-each.svg)

**For programmers.** `{α : Type}` is a generic type parameter that the compiler infers, but it is an ordinary argument you can pass by name or after `@`, and a failed inference is an error, never a fallback to a catch-all type.

**For mathematicians.** Implicit arguments make "the domain is clear from context" mechanical: in g ∘ f the sets are read off f and g. A type is not a set, though; every value has exactly one type, and `x : α` is not a statement that could be false (lesson 32-01 shows Lean's sets).

**Worked example** (`examples/Generic.lean`). With `def sevenForBool : Bool → Nat := always 7`, no argument mentions `α`, but the declared type `Bool → Nat` must match `α → Nat`, so `α` is `Bool`. The declared type is a clue like any argument.

**The real mistakes.**

- Expecting a default (misconception M10). With no clue at all, Lean refuses (`demos/ImplicitNothingToGoOn.lean`):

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

- Clues that disagree: `firstOf 1 "one"` makes `α` a `String` from the text, and then the numeral 1 cannot be read as a `String`; Lean reports that it failed to synthesize `OfNat String 1` (`demos/ImplicitMustAgree.lean`).
- Trusting Lean to catch a misspelled type name (misconception M11). With `autoImplicit` on, `def firstOf (x : α) (_ : a) : α := x` makes `a` a second type, and `firstOf 1 "one"` is accepted (`demos/AutoImplicitOn.lean`). With the course's setting the same line stops with "Unknown identifier `a`" (`demos/AutoImplicitOff.lean`).

**More from the lesson.** With `autoImplicit` on, commit b's line gets one more implicit argument, `a`, placed before `α`. `Sort u_1` in its type is a type of types a little more general than `Type`; lesson 41-01 explains the hierarchy. A companion option, `relaxedAutoImplicit`, lets longer names than one letter become arguments too. A misspelled name that is applied to an argument, such as `Lst Nat` for `List Nat`, gets a hint even with both options on, because an unknown type cannot be a function (the second part of `demos/AutoImplicitOn.lean`); a slip that is never applied, such as `a`, gets none.

**Read more.** "Polymorphism" in [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/Getting-to-Know-Lean/Polymorphism/); the "Implicit Arguments" section of [Dependent Type Theory](https://lean-lang.org/theorem_proving_in_lean4/Dependent-Type-Theory/) in Theorem Proving in Lean 4.

## 01-05 · A test is a theorem about one input

**The idea.** A **test** is a check of one input. `#guard e` evaluates the yes-or-no expression `e` by running the code, and stops the build unless the answer is `true`; it builds no proof. The same test can be written as a claim with a proof: `example : double 3 = 6 := by decide`. Read the colon as "has type": the claim is a type, and the proof is a value of it (chapter 03 explains why). `example` checks a claim and forgets it; `theorem double_three : … := …` keeps it under a name. `by` starts a tactic proof, a list of steps that build the proof.

Two tactics close such tests. `rfl` proves a claim whose two sides compute to the same value, as in an equation. `decide` computes the answer to a yes-or-no question with no free variables, and builds a proof when the answer is yes. In both cases the kernel checks the proof (figure I195). A false test is an error, never a warning: `decide` reports that the proposition is false.

![Figure I195: #guard runs code and builds no proof; rfl and decide each build a proof the kernel checks; none of them settles sumTo n = triangle n for every n.](figures/I195-guard-rfl-decide.svg)

Each test settles its own input and nothing else (figure I1). A sweep of 101 inputs is 101 tests. A claim about every `n` needs a proof that covers every `n`; for `sumTo n = triangle n` that proof uses induction, chapter 08.

**For programmers.** A unit test is a theorem about one input, and `#guard` is an assertion without the theorem. `=` is not `==`: `double 3 = 6` is a `Prop`, a claim that may have a proof, while `double 3 == 6` is a `Bool` you can compute.

**For mathematicians.** A theorem about one input is a computation, and the kernel replays it. On paper, "double 3 = 6 by computation" is a complete proof; `rfl` and `decide` are its machine form.

**Worked example** (`demos/TestAsTheorem.lean`): one true test, three proofs of it.

```lean
example : double 3 = 6 := rfl

example : double 3 = 6 := by rfl

example : double 3 = 6 := by decide
```

**The real mistakes.** Expecting `decide` to answer `false` on a false test: it stops with an error instead (`demos/TestAsTheorem.lean`). Using `rfl` on a comparison such as `3 < sumTo 3`: it reports that the two sides are not definitionally equal, and `decide` is the tactic for it (`demos/RflOrDecide.lean`). Using `decide` on a claim with a variable: "Expected type must not contain free variables" (`demos/ForEveryInput.lean`). Reading 101 passing tests as a proof for every `n`.

**More from the lesson.** `decide` has limits: it reaches the recursion limit on `sumTo 1000`, and its own evaluation stops at a function defined by well-founded recursion, which Lean seals, while `#guard` evaluates both; `decide +kernel` hands the second to the kernel, which succeeds, and a bounded `∀ n, n < 5 → …` is within plain `decide`'s reach (`demos/DecideLimits.lean`). The `rfl` term and `by rfl` fail differently on a false equation: the term reports a type mismatch against `?m = ?m`, the tactic names the two sides (`demos/TestAsTheorem.lean`). Lesson 10-02 opens `decide`; chapter 03 explains why a claim can be a type. `rfl` proves `double n = n + n` for every `n`, because unfolding `double` needs no particular `n` (`demos/RflUnfolds.lean`); chapter 07 says when this works.

**Read more.** [Propositions and Proofs](https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/) in Theorem Proving in Lean 4; [Tactic Reference](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/) (`rfl` and `decide`) in the Lean language reference.

## 01-06 · Names and where they live

**The idea.** A **namespace** is a prefix for names. `def withTax` written between `namespace Shop` and `end Shop` defines a constant whose **full name** is `Shop.withTax`. Namespaces nest, so `size` inside `namespace Cart` inside `namespace Shop` is `Shop.Cart.size`, and every course file wraps itself in a namespace named after the file, so no two files clash. The dot joins two parts of one name; nothing is called.

A **short name** leaves part of the prefix off. Lean finds it in two steps (figure I147). First, the namespaces you are inside, from the innermost out: the first one that has the name wins. Then, if none has it, the namespaces you opened, all at once. One match is found; no match is the error `Unknown identifier`. Two or more matches in the same step are each tried on the line: if exactly one fits its arguments' types, Lean uses it without a word; if several fit, the error is `Ambiguous term`, with every candidate listed (`demos/OverloadByType.lean` shows a `withTax` on numbers and one on text, both opened, each line finding the one that fits). `open N` opens `N` until the end of the enclosing section or namespace (or the file); `open N in` opens it for one command.

![Figure I147: namespaces as nested regions, and the order in which a short name is looked up.](figures/I147-names-live-in-namespaces.svg)

Three modifiers change the rules. A `protected` name is never found by its last part alone: after `open Nat`, `succ` works but `add` does not, because `Nat.add` is protected. A `private` name is usable only in its own file, like a symbol a module does not export. Graded course files never use it: the grader compiles the course's copy of an exercise and yours as two separate files, and Lean builds each private name from the name of its file, so the two copies of one private definition would not match. A `section … end` adds no prefix but limits where an `open` or a `variable` applies; `variable (rate : Nat)` becomes the first argument of every definition in the section that uses it.

**For programmers.** A namespace is a module path for names only, and `open` is an import of names into scope. Opened namespaces have no priority order. Two matches that both fit the line are an error; when only one fits the argument types, Lean picks it silently, like overload resolution, so a short name can change meaning when someone opens one more namespace.

**For mathematicians.** Theorem names follow the same scheme: `Nat.add_comm` and `Nat.gcd_comm` are names in the namespace `Nat`. The first is protected, so it keeps its prefix after `open Nat` and leaves the short name `add_comm` to Mathlib's general theorem for every commutative addition; the integers have their own `Int.add_comm`. Lesson 30-03 teaches how to find a theorem's name from its statement.

**Worked example** (`demos/LookupOrder.lean`): inside `namespace Shop`, with `Library` opened as well, the short name finds the shop's `withTax`, because the namespace you are inside is searched first.

```lean
namespace Shop

/-- info: 60 -/
#guard_msgs in
open Library in
#eval withTax 50

end Shop
```

**The real mistakes.**

- Using a short name outside its namespace. It is an error, not a warning (`demos/NamesResolve.lean`):

```lean
/-- error: Unknown identifier `withTax` -/
#guard_msgs in
#eval withTax 50
```

- Expecting the namespace opened first, or last, to win. Neither does (`demos/NamesResolve.lean`):

```lean
/--
error: Ambiguous term
  withTax
Possible interpretations:
  Library.withTax 50 : Nat
  
  Shop.withTax 50 : Nat
-/
#guard_msgs in
open Shop Library in
#eval withTax 50
```

- Forgetting the section variable. `applyRate 80` is a function still waiting for its price, and `applyRate 50 20` puts the rate where the price goes (`demos/RateFirst.lean`).

**Read more.** [Namespaces and Sections](https://lean-lang.org/doc/reference/4.36.0/Namespaces-and-Sections/) in the Lean language reference, which also covers `protected`, `private` and `export`.
