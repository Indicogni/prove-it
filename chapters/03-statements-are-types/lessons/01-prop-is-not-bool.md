---
id: 03-01
title: Prop is not Bool
minutes: 38
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [Prop, =, ==, decide, Decidable, h : P]
requires: []
lens: both
lab: evaluation-stepper
lab_model: 03-statements-are-types/demos/TwoWorldsSteps
figures: [I42]
recall: [01-05-b|00-01-a, 02-05-a, 00-03-a]
skills: [reading-goals, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what a `#guard` over the inputs 0 to 100 establishes ({{lesson 01-05}}), what `deriving Repr, BEq` gives a type ({{lesson 02-05}}), and how to read one line of a proof state, such as `h : p ∧ q` ({{lesson 00-03}}). The first is the reason this lesson exists: a test covers the inputs it ran and no others. The second gave you `==`, which this lesson sets beside `=`. {{lesson 01-05}} also asked you to read `:` as "has type", and promised that chapter 03 would explain why an equation is a type. This lesson keeps that promise. On the fast lane, {{lesson 01-00}} taught the first card's point. Recall is never required, and the site shows only the cards that are due for you.

## COMMIT

In chapters 01 and 02 you computed: `#eval` ran an expression and printed a value. In {{lesson 01-05}} (or {{lesson 01-00}} on the fast lane) you also proved small facts such as `double 3 = 6`. This lesson is about the difference between those two activities. Two predictions first. You can answer both from chapters 01 and 02, or from everyday sense.

```commit
id: a
kind: choice
prompt: You type `#check 2 + 2 = 5` into Lean. `#check` prints the type of what follows it. What does it print?
choice: w | `2 + 2 = 5 : Prop` | correct
choice: x | `false`: the claim is wrong | misc=M3
choice: y | An error: a false claim | misc=false-is-error
choice: z | `2 + 2 = 5 : Bool` | misc=M4
feedback: x | `false` is a value, the answer a computation gives. `#check` computes nothing: it reports a type. The claim `2 + 2 = 5` is wrong, but a wrong claim is not the same thing as the value `false`. The LAB shows which command does compute.
feedback: y | Lean writes down a false claim without complaint. What it refuses is a proof of one, because none exists. "Is this a well-formed claim?" and "is this claim true?" are two different questions.
feedback: z | A comparison that computes a `Bool` is written `==`, the operator from the class `BEq` ({{lesson 02-05}}). `=` is a different symbol with a different job. The LAB puts the two side by side.
feedback: w | Right. `=` builds a statement. Lean gives it the type `Prop` whether it holds or not; REASON says what `Prop` is.
```

```commit
id: b
kind: choice
prompt: {{lesson 01-05}} proved `theorem double_three : double 3 = 6 := by rfl`. A later line reads `theorem again : double 3 = 6 := double_three`, with no `by` and no `rfl`. What does Lean do with that line?
choice: x | Refuses it: `double_three` holds the Bool `true`, and a Bool proves nothing. | misc=M3
choice: y | Accepts it: `double_three` has type `double 3 = 6`, the type `again` asks for. | correct
choice: z | Refuses it: `double_three` names the statement, and a statement cannot prove itself. | misc=name-is-statement
choice: v | Refuses it: `double_three` names the number `double 3`, and a number proves nothing. | misc=M6
feedback: x | Nothing here computes a `Bool`. `rfl` checked that both sides of the equation compute to the same number, and what it produced is evidence for the claim, not an answer to a question.
feedback: y | Right. The colon means "has type", here as everywhere. The type of `double_three` is the statement, so `double_three` is a proof of it, and a proof can be handed on like any other value.
feedback: z | The statement is what comes after the colon. The name comes before it, and stands for the thing that has that type. `#check double_three` prints both, on either side of a colon.
feedback: v | In `def double (n : Nat) : Nat := n + n`, the part after `:=` is the definition and the part after `:` is the type. A theorem has the same layout: `double 3 = 6` sits after the colon, so it is the type of `double_three`, not its value.
```

## LAB

Two files settle both predictions: `demos/PropOrBool.lean` and `demos/ColonHasType.lean`, in `chapters/03-statements-are-types/`. Open them in your editor and hover over each `#check` line, or open the first in the browser: {{live 03-statements-are-types/demos/PropOrBool}}

In these files, the comment between `/--` and `-/` above a command is what Lean printed for it. `#guard_msgs in` locks it in: the build fails if Lean ever prints something else. So the comments cannot drift from the truth.

:::reveal a
"`2 + 2 = 5 : Prop`". Here are the three lines that settle it, from `demos/PropOrBool.lean`:

```lean
/-- info: 2 + 2 = 5 : Prop -/
#guard_msgs in
#check 2 + 2 = 5

/-- info: 2 + 2 == 5 : Bool -/
#guard_msgs in
#check 2 + 2 == 5

/-- info: false -/
#guard_msgs in
#eval 2 + 2 == 5
```

`2 + 2 = 5` is a `Prop`, with no error. `2 + 2 == 5` is a `Bool`, and `#eval` runs it and prints `false`. Two symbols that look alike, two different kinds of thing.
:::

:::reveal b
"Accepts it". Here is the part of `demos/ColonHasType.lean` that settles it. Read each `#check` line aloud before you read its output:

```lean
/-- info: double 3 : Nat -/
#guard_msgs in
#check double 3

/-- info: double 3 = 6 : Prop -/
#guard_msgs in
#check double 3 = 6

/-- The test from lesson 01-05, as a named theorem. -/
theorem double_three : double 3 = 6 := by
  rfl

/-- info: ColonHasType.double_three : double 3 = 6 -/
#guard_msgs in
#check double_three

/-- A second theorem with the same statement. Its proof is the name of the first one. -/
theorem again : double 3 = 6 := double_three

/-- info: ColonHasType.again : double 3 = 6 -/
#guard_msgs in
#check again
```

`#check double_three` puts `double_three` on the left of the colon and the statement on the right: `double_three` is a value whose type is the statement `double 3 = 6`, a proof of it. So `again`, which asks for a value of that same type, can take `double_three` as it is, the way `def y : Nat := x` takes a number `x`. (`ColonHasType.` is the **namespace** of the file: a folder-like prefix that every name in it gets, so that names from different files do not collide.)
:::

:::misconception M3 src=chapters/03-statements-are-types/demos/NoDecisionForIsEven.lean
If you picked "`false`: the claim is wrong", you read a statement as a `Bool`. A `Bool` is a value that a computation produces. A statement is a claim, which may or may not have a proof. Some statements come with a program that computes whether they hold, and that program is what turns them into a `Bool`. Others have none: REASON shows Lean refusing to compute `IsEven 4`.
:::

:::misconception M4 src=chapters/03-statements-are-types/demos/PropOrBool.lean
If you picked "`2 + 2 = 5 : Bool`", you read `=` as `==`. In Lean, `a = b` is a statement, of type `Prop`. `a == b` is a computation that returns a `Bool`, through the class `BEq` ({{lesson 02-05}}).
:::

:::misconception M6 src=chapters/03-statements-are-types/demos/ColonHasType.lean
If you picked "`double_three` names the number `double 3`", you read the colon after a theorem's name as "is defined as", and gave the colon two meanings. It has one: "has type". `double 3 : Nat` says that `double 3` has type `Nat`. `double_three : double 3 = 6` says that `double_three` has type `double 3 = 6`; since that type is a statement, read it "double_three is a proof of double 3 = 6".
:::

Now watch the two kinds of thing compute. Here are two definitions of "even", from `demos/TwoWorldsSteps.lean`. Both use only chapter 02's pattern matching, so you can read each one equation by equation.

:::two-handed code name="the Bool check"
`isEven` is a program. Each equation says what to return, and every input ends at `true` or `false`:

```lean
/-- `isEven n` computes whether `n` is even: the answer is `true` or `false`. -/
def isEven : Nat → Bool
  | 0 => true
  | 1 => false
  | n + 2 => isEven n
```
:::

:::two-handed math name="the parity statement"
`IsEven` has the same three equations, but its answers are statements, values of type `Prop`:

```lean src=chapters/03-statements-are-types/demos/TwoWorldsSteps.lean
/-- `IsEven n` states that `n` is even: a statement, which may or may not have a proof. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n
```

Read it as a definition by recursion: 0 is even; 1 is not; n + 2 is even exactly when n is.
:::

Two statements appear in the parity statement. **`True`** is the statement that holds with nothing to show; its one proof is called `trivial`, and {{lesson 03-02}} uses it. **`False`** is the statement with no proof at all; chapter 05 opens it up.

To **unfold** a name is to replace it by its definition: `isEven (n + 2)` becomes `isEven n`. The lab unfolds `isEven 4`, `IsEven 4` and `IsEven 3`, one equation at a time.

:::lab evaluation-stepper model=03-statements-are-types/demos/TwoWorldsSteps caption="What you're looking at: isEven 4, IsEven 4 and IsEven 3, each unfolded one equation at a time; Lean checked every step by rfl when the course was built."
Before the last step of each trace, say whether it will stop at a value or at a statement.
:::

Look at where each trace stops. `isEven 4` stops at `true`, a value of type `Bool`: the computation is finished. `IsEven 4` stops at `True` with a capital T, a statement, not a `Bool` value. Having reached a statement, you still owe a proof of it; for `True` that proof is `trivial`. `IsEven 3` stops at `False`, a statement with no proof at all.

Each step is a line of `demos/TwoWorldsSteps.lean`, such as `example : IsEven 4 = IsEven 2 := rfl`. `IsEven 4 = IsEven 2` says the two statements are the same statement after unfolding; `rfl` checks it.

## REASON

### Why a claim is not a `Bool`

Your recall card from {{lesson 01-05}} (or {{lesson 01-00}} on the fast lane) made the point: a `#guard` over 0 to 100 covers those inputs and no others. A `Bool` is the answer of a program that ran on one input and finished. A claim can be about every input at once, and for some families of claims no single program answers every member correctly: no algorithm decides, for every polynomial equation with integer coefficients, whether it has a whole-number solution (Hilbert's tenth problem). And even where such a program could exist, Lean needs the program together with a proof that it is right, which someone has to write. So Lean keeps claims in a type of their own.

### Two kinds of "true"

If you picked `false` in commit a, you treated a claim as a computation that answers yes or no. Programs work that way, so the habit is natural. Lean keeps the two apart, and this whole chapter rests on the difference.

**`Bool`** is the type of the two values `true` and `false`. A function such as `isEven` computes one of them, and `#eval` runs it and prints the result.

**`Prop`** is the type of statements. A **statement**, or **proposition**, is a claim that can be true or false, such as `2 + 2 = 5` or "4 is even". A statement is a value of type `Prop`, not of type `Bool`: computing with it gives another statement (such as `True`), never `true` or `false`. In this course a statement **holds** when it has a **proof**, and the next lesson shows that a proof is a value too.

:::familiar math
A false statement is still a statement. "2 + 2 = 5" is a well-formed claim that happens to be false, as "every prime is odd" is. You can write it down, read it, and ask whether it holds; you cannot prove it.
:::

The LAB showed both kinds side by side: the Bool check computes `isEven 4` to the value `true`, and the parity statement unfolds `IsEven 4` to the statement `True`.

### `=` states, `==` computes

:::familiar code
`==` is the comparison you know from programming; it comes from the class `BEq` ({{lesson 02-05}}). `2 + 2 == 5` runs and returns the `Bool` `false`.
:::

As in {{lesson 01-05}} (or {{lesson 01-00}} on the fast lane), read `=` as "equals" and `==` as "test-equals" (or "beq", after its class). `=` builds a statement: `2 + 2 = 5` is a claim, of type `Prop`. It does not run. So `isEven 4 = true` is not the computation `isEven 4`. It is a statement *about* that computation, and `rfl` proves it by running the computation and comparing (`examples/TwoWorlds.lean`):

```lean
theorem four_even_bool : isEven 4 = true := by
  rfl
```

The worked file has one more check, for an HTTP client. A web server answers each request with a number, its status code; 200 to 299 mean success:

```lean
/-- `isSuccess code` is `true` for the HTTP success codes, 200 to 299. -/
def isSuccess (code : Nat) : Bool := code / 100 == 2
```

Read it: divide the code by 100, and test whether the result equals 2. On `Nat`, `/` rounds down, so every code from 200 to 299 gives 2 (`demos/NatDivision.lean`):

```lean
/-- info: 2 -/
#guard_msgs in
#eval 250 / 100
```

:::deeper What if you write a Bool where Lean expects a statement?
Lean does not refuse; it reads `b` as the statement `b = true`. In `demos/BoolAsStatement.lean`, `(e : T)` asks Lean to read `e` as a `T`, and a theorem whose statement is written as the `Bool` `isEven 4` ends up with the statement `isEven 4 = true`:

```lean
/-- info: isEven 4 = true : Prop -/
#guard_msgs in
#check (isEven 4 : Prop)

/-- A theorem whose statement is written as the `Bool` `isEven 4`. -/
theorem four_even : isEven 4 := by
  rfl

/-- info: BoolAsStatement.four_even : isEven 4 = true -/
#guard_msgs in
#check four_even
```

The conversion is a convenience, not a merger. The statement is still an equation about a computation, as in the Bool check.
:::

### The colon means "has type", always

`:` is read "has type", and the reason {{lesson 01-05}} (or {{lesson 01-00}} on the fast lane) gave you that reading is now visible. `double 3 : Nat` says that `double 3` has type `Nat`. `double 3 = 6 : Prop` says that the equation has type `Prop`: it is a statement. And `double_three : double 3 = 6` says that `double_three` has type `double 3 = 6`.

That last line is the idea of the chapter. A statement is a type. A value whose type is a statement is a proof of it. So when you see `h : P` and `P` is a statement, read it aloud as "h is a proof of P". You met lines like `h : p ∧ q` in proof states in {{lesson 00-03}}; this is what they say. Here is a theorem that takes such an `h` and hands it back, from `demos/ColonHasType.lean`:

```lean
/-- info: ColonHasType.keep (p : Prop) (h : p) : p -/
#guard_msgs in
#check keep
```

Read it: "keep takes a statement `p` and a proof `h` of `p`, and gives a proof of `p`."

### The bridge: `decide` and decision procedures

Some statements can be settled by running a program. `2 + 2 = 4` can: add, then compare. Lean calls such a program a **decision procedure**: it computes `true` or `false`, together with a proof that its answer is right.

Two things are named `decide`. The **function** `decide` turns a statement into a `Bool` by running its decision procedure. The **tactic** `decide`, written after `by`, runs that function and turns a `true` answer into a proof. Here is the function's type, and the type of the thing it needs, from `demos/DecideBridge.lean`:

```lean
/-- info: decide : (p : Prop) → [self : Decidable p] → Bool -/
#guard_msgs in
#check @decide

/-- info: Decidable (p : Prop) : Type -/
#guard_msgs in
#check Decidable
```

Read the first line aloud. `(p : Prop) →` says: `decide` takes a statement, call it `p`, so that later parts of the type can mention it. The part in square brackets is an argument Lean finds by itself through **instance search**, its lookup of class instances, as for `[BEq α]` in {{lesson 02-05}}. Its type is `Decidable p`; `self` is the name Lean gives the instance, and you can ignore it. The result is a `Bool`. The second line says that `Decidable p` has type `Type`: an instance is data, a decision procedure for `p`. Lean ships instances for `=`, `<` and `≤` on `Nat`, so `decide (2 + 2 = 4)` is a `Bool` that computes to `true`.

:::figure I42 caption="What you're looking at: a Bool computes to one of two values; a Prop is a fenced region that holds when it has a proof; decide crosses to a Bool, and back to a proof, only through a Decidable instance." misread="`Prop` is a slow `Bool`"

:::fold Write something before opening: IsEven 4 unfolds to True, which certainly holds. Does `by decide` prove `IsEven 4`?
No. `demos/NoDecisionForIsEven.lean` tries three ways to turn `IsEven 4` into a `Bool`: the tactic `decide`, the command `#eval`, and an `if` in a program:

{{output 03-statements-are-types/demos/NoDecisionForIsEven}}

All three ask for the same thing, an instance of `Decidable (IsEven 4)`, and nobody wrote one. (The `Hint:` lines name settings for digging deeper; ignore them for now.) Instance search looks for an instance whose type matches; it does not unfold `IsEven` to look for an answer. Being true is not enough. A statement turns into a `Bool` only when Lean finds a `Decidable` instance it can run.
:::

This is the promise of {{lesson 02-05}}: `deriving DecidableEq` writes the decision procedure for `=` on a structure. `demos/DecideNeedsDecidableEq.lean` defines chapter 02's `Session` twice and asks `decide` the same question about each. The two definitions differ in one line, `deriving DecidableEq`:

```lean
/-- A login session, as in chapter 02, with an equality test derived. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool
  deriving DecidableEq

/-- The same structure, with nothing derived. -/
structure PlainSession where
  loggedIn : Bool
  expired : Bool
  revoked : Bool

theorem same_session : Session.mk true false false = Session.mk true false false := by
  decide

theorem same_plain_session :
    PlainSession.mk true false false = PlainSession.mk true false false := by
  decide
```

The first proof goes through; the second stops here:

:::expected 03-statements-are-types/demos/DecideNeedsDecidableEq

:::deeper Where Lean inserts decide without telling you
A program needs a `Bool` wherever it branches. A comparison such as `code < 300` is a statement, so in an `if` or beside `&&`, Lean inserts `decide` for you. `#print` ({{lesson 04-05}} teaches it) shows a definition as Lean stored it (`demos/SilentDecide.lean`):

```lean
/--
info: def SilentDecide.isSuccessRange : Nat → Bool :=
fun code => decide (200 ≤ code) && decide (code < 300)
-/
#guard_msgs in
#print isSuccessRange
```

The same insertion explains a surprise in `demos/DecideBridge.lean`: `#eval (2 + 2 = 5 : Prop)` hands `#eval` a statement, and it prints `false`. Lean ran the statement's decision procedure. With `IsEven 4` there was none, which is why the `#eval` line failed.
:::

### Claims about fixed values: `rfl` or `decide`

A **claim about fixed values** mentions no variables at all, only fixed values such as `2`, `10` or `isEven 4`. Two tactics from {{lesson 01-05}} (or {{lesson 01-00}} on the fast lane) prove such claims, and they do different jobs.

`rfl` proves an equation whose two sides compute to the same value: it computes both and compares. That covers `isEven 4 = true`. On `2 ≤ 10` it reads the goal as a relation with two sides, 2 and 10, compares them, and stops (`demos/RflOrDecide.lean`; "definitionally equal" means the same after unfolding and computing):

:::expected 03-statements-are-types/demos/RflOrDecide

The tactic `decide` works when Lean finds a `Decidable` instance for the claim that it can run while checking the proof. It computes `decide P`, and if the answer is `true`, the instance's own proof gives a proof of `P`. So `two_le_ten : 2 ≤ 10 := by decide` goes through. On a false claim, `decide` does not fail quietly. It says what it found (`demos/DecideFalse.lean`):

:::expected 03-statements-are-types/demos/DecideFalse

You cannot prove `2 + 2 = 5`. But you can prove what its decision procedure returns. The **Bool form** of a claim `P` is `decide P = false` or `decide P = true`, and `decide (2 + 2 = 5) = false` is a true statement about a computation. The worked file proves it as `sum_not_five : decide (2 + 2 = 5) = false := by decide`: the first `decide` is the function, inside the statement; the second is the tactic, which proves it. For a `Bool` function, `f x = false` already says that the check fails; the Bool form is for claims that are statements, such as `2 + 2 = 5` or `10 ≤ 2`. Until chapter 05 gives you "not", this is how the course shows that a claim about fixed values is false, and Gate 03 uses it.

:::fold Write something before opening: `decide (2 + 2 = 5) = false` also holds by rfl (demos/BoolAsStatement.lean). Why does rfl work there, when it failed on 2 ≤ 10?
`decide (2 + 2 = 5) = false` is an equation between two `Bool`s. The left side computes to `false`, and the right side is `false`, so `rfl` sees the same value on both sides:

```lean
theorem sum_not_five_by_rfl : decide (2 + 2 = 5) = false := by
  rfl
```

`2 ≤ 10` is a relation between two numbers, not an equation. Its sides differ, and `rfl` stops with the message you saw. Even when the two sides agree, `rfl` needs a registered reflexivity lemma for the relation. Core Lean has one for `=` and none for `≤` on `Nat`, so `5 ≤ 5` fails too (`demos/RflOrDecide.lean`; the `Hint:` line names a way to register one, which the course does not need):

```lean
/--
error: Tactic `rfl` failed: No `[refl]` lemma registered for relation
  LE.le

Hint: Add the `[refl]` attribute to reflexivity lemmas for `LE.le` to use this tactic

⊢ 5 ≤ 5
-/
#guard_msgs in
example : 5 ≤ 5 := by
  rfl
```

That is why `decide` is the tactic for inequalities, and why the Bool form, an equation between two `Bool`s, works with `rfl`.
:::

The two worlds meet wherever Lean has a `Decidable` instance it can run: `=`, `<` and `≤` on numerals, `=` on a structure that derives `DecidableEq`, even a claim about every `n` below a bound (the from-math note shows one). There, `decide` gives you a proof by running a program. Being about fixed values is not enough: `IsEven 4` is, and `decide` has nothing to run.

:::deeper What is a decision procedure, exactly?
`#print` shows the definition of `Decidable` on the course's toolchain (`demos/PrintDecidable.lean`):

```lean
/--
info: class Decidable (p : Prop) : Type
number of parameters: 1
fields:
  Decidable.decide : Bool
  Decidable.reflects_decide : (decide p).Reflects p
constructor:
  Decidable.intro {p : Prop} (decide : Bool) (reflects_decide : decide.Reflects p) : Decidable p
-/
#guard_msgs in
#print Decidable
```

An instance has two fields. `decide` is the answer, a `Bool`. `reflects_decide` is a proof that the answer reflects the statement: if the `Bool` is `true`, the statement holds, and if it is `false`, the statement fails. That second field is why Lean may trust the tactic `decide`. The answer is not taken on faith: it comes with a proof, and the kernel, Lean's small proof checker ({{lesson 00-04}}), checks that proof like any other.

This definition is a library detail, and its shape is version-scoped: it is not guaranteed to stay the same across Lean releases. The course reads it from the pinned toolchain, and the [Lean release notes](https://github.com/leanprover/lean4/releases) record the history.
:::

:::paper
Claim: 4 is even. Here "even" means what `IsEven` says: 0 is even, 1 is not, and n + 2 is even exactly when n is. Now 4 = 2 + 2, so 4 is even if 2 is; 2 = 0 + 2, so 2 is even if 0 is; and 0 is even. So 4 is even. (With the usual definition, n is even when n = 2k for some whole number k, the proof is one line: 4 = 2 · 2.)

Claim: 2 + 2 = 5 is false. Indeed 2 + 2 = 4, and 4 ≠ 5.
:::

:::not-proved
Each theorem in `examples/TwoWorlds.lean` is about one fixed input: `isEven 4`, `2 ≤ 10`, `2 + 2 = 5`, `isSuccess 204`. Nothing here relates `isEven` and `IsEven` for every `n`; that needs induction, in chapter 08. `two_le_ten` and `sum_not_five` rest on the library's decision procedures for `≤` and `=` on `Nat`, whose correctness proofs the kernel checked. `ok_204` is about the function `isSuccess` as written, not about any real HTTP client. Axioms used: {{fact 03-statements-are-types/examples/TwoWorlds axioms}}.
:::

:::from-code
A `Prop` is closer to a type than to a boolean. Think of `IsEven 4` as an interface and a proof as an object that implements it: some interfaces have an implementation, some have none, and none of them is a `bool`. A `Decidable p` instance is like a function `bool check()` that ships with a certificate saying its answer is right. Languages that let any value act as a condition (Python's truthiness, C's nonzero) blur exactly the line that Lean draws.
:::

:::from-math
A proposition is not its truth value: here a statement holds when it has a proof term, the reading of Curry–Howard and of Brouwer, Heyting and Kolmogorov, a claim about provability, not about truth in the standard model. By Gödel's incompleteness theorem the two can differ for statements about all numbers, though for the claims about fixed values that `decide` settles in this chapter, they agree. Logicians call a formula with no free variables *closed*; the lesson's "claim about fixed values" is narrower, and neither notion is what `decide` needs: `demos/DecideBounded.lean` proves `∀ n : Nat, n < 3 → n * n < 9` by `decide`, since `n` ranges over three values. In the stepper, `IsEven 4 = IsEven 2` is an equality of propositions, which on its face says more than that each implies the other; the axiom `propext`, which {{lesson 03-03}} meets, says that mutual implication gives equality. With `open Classical` ({{lesson 05-06}}) every statement gets a `Decidable` instance that `decide` cannot run (`demos/ClassicalDecidable.lean`), and Mathlib (chapter 30) gives ℝ only such a classical equality instance, so `decide` gets stuck at `Classical.choice` on `(2 : ℝ) + 2 = 4`, and Mathlib proves that equation with `norm_num`, a tactic that reasons about numerals: {{live 03-statements-are-types/live/RealEqualityIsAProp#two_add_two}}. Behind that design is a theorem: no algorithm decides whether two reals, given as infinite decimal expansions, are equal.
:::

## IN YOUR EDITOR

Open `chapters/03-statements-are-types/examples/TwoWorlds.lean` and put the cursor on line {{fact 03-statements-are-types/examples/TwoWorlds#w2 line}}, the `decide` line of `two_le_ten`. With the cursor at the start of the line, before the tactic runs, the Infoview shows the goal: the statement still to be proved.

:::state 03-statements-are-types/examples/TwoWorlds@w2 before

Move the cursor to the end of the line, after `decide`, and the goal is gone:

:::state 03-statements-are-types/examples/TwoWorlds@w2 after

In your editor the line ends with the comment `-- @at w2 -- @safe`, a label for the course's tools: `w2` names the step, and SAFE marks a kind of step that keeps any provable goal provable. Every step in this chapter is SAFE. On the site it shows as a circle badge; {{lesson 04-03}} explains the badges and shows the other one.

Then check this lesson's exercises from the repository root:

```sh
./prove check 03-01
```

To check the worked file on its own, run `./prove check chapters/03-statements-are-types/examples/TwoWorlds.lean`. You should see:

:::expected 03-statements-are-types/examples/TwoWorlds

## PRACTICE

Every claim in this lesson's exercises is about fixed values, and each one is proved in one step, with `rfl` or `decide`. Before you write anything, read the statement aloud and say what kind of claim it is.

**Warm-up** (`03-01-ex1`): a worked equation, then an equation, an inequality, and an equation between two values of a structure with nothing derived. Try `rfl` on the inequality first and read the message. In the browser: {{live 03-statements-are-types/exercises/01-ex1-rfl-or-decide/ComputeOrDecide}}

**Core, code** (`03-01-ex2`): three claims about HTTP status codes, one of them false and shown false through its Bool form. In the browser: {{live 03-statements-are-types/exercises/01-ex2-status-codes/StatusCodes}}

**Core, math** (`03-01-ex2m`): three claims about parity and division, one of them false and shown false through its Bool form. In the browser: {{live 03-statements-are-types/exercises/01-ex2m-parity-facts/ParityFacts}}

Do either Core variant; both count.

:::exercises

## EXPLAIN IT

Run `./prove notes 03` once. It writes `chapters/03-statements-are-types/NOTES.md` with the prompts for every lesson of this chapter, and it never overwrites your answers. `NOTES.md` is yours; keep it out of commits to a public fork. Answer the three prompts under 03-01, about the Core exercise you did (`03-01-ex2` or `03-01-ex2m`): what you proved and why the statement says what you meant; which definition, if changed, breaks it; and what the proof does not establish.

Compare your answers with "03-01 check your explanation" in `chapters/03-statements-are-types/HINTS.md`.

## CARDS

```card
id: 03-01-a
q: What is the difference between `isEven 4` and `IsEven 4`?
a: `isEven 4` is a `Bool` that computes to `true`; `IsEven 4` is a statement, proved (by `trivial`), not computed. `decide` turns a statement into a `Bool` only through a `Decidable` instance it can run, and `IsEven` has none.
```

```card
id: 03-01-b
q: How do you read `h : P` aloud when `P` is a statement?
a: "h is a proof of P". The colon always means "has type", and a value whose type is a statement is a proof of it.
```
