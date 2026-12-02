---
id: 03-02
title: A proof is a value
minutes: 40
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [exact, trivial]
constructs: [→, ∧, "⟨hp, hq⟩", And, fun h => h, by, trivial]
requires: []
lens: both
lab: proof-theater
lab_model: 03-statements-are-types/examples/ProofValues
figures: [I9, I301, I306]
recall: [03-01-b, 01-03-b|01-00-b, 02-01-a|02-00-b]
skills: [reading-goals, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: how to read `h : P` aloud ({{lesson 03-01}}), the type of `average 4` when `average : Nat → Nat → Nat` ({{lesson 01-03}}), and how many values a structure with three `Bool` fields has ({{lesson 02-01}}). This lesson joins all three: a proof is read with the colon, a proof of "implies" is a function like `average 4`, and a proof of "and" is a structure value that fills every field. On the fast lane, {{lesson 01-00}} and {{lesson 02-00}} taught the second and third. Answer each card in your head before you turn it over. Recall is never required, and the site shows only the cards that are due for you.

## COMMIT

{{lesson 03-01}} separated two kinds of thing. A `Bool` such as `isEven 4` is data: Lean computes it and prints `true` or `false`. A **statement** such as `IsEven 4` is a value of type `Prop`: it says something, and it may or may not have a proof. That lesson never built a proof. This one does.

The idea fits in one sentence: **a proof of a statement is a value whose type is that statement**, in the same way that `3` is a value whose type is `Nat`. You will build proofs of statements made with two connectives, "and" and "implies", and find that their proofs have shapes you know from programs: a pair and a function.

The code examples come from an HTTP client: which status codes count as success, and the rules that decide when to send a request again. The math examples use parity, with `isEven` and `IsEven` from {{lesson 03-01}}.

The symbols in this lesson, with the way to read them aloud and to type them:

| Symbol | Read it as | Type it |
|---|---|---|
| `∧` | "and" | `\and` |
| `→` | "implies" (between statements); "to" (between types of data, as in `Nat → Bool`) | `\to` |
| `⟨ ⟩` | "angle brackets": build a structure from its fields, in order ({{lesson 02-01}}, or {{lesson 02-00}} on the fast lane) | `\<` and `\>` |
| `h : P` | "h has type P"; when `P` is a statement, "h is a proof of P" | `:` |

Two predictions. You can answer both from chapters 01 and 02, or from everyday sense.

```commit
id: a
kind: choice
prompt: A file contains the line `theorem two : Nat := 2`. Lean checks the file. What happens?
choice: x | Lean accepts it: `theorem` and `def` mean the same thing, so this names the number 2. | misc=theorem-any-type
choice: y | An error: the type after the colon of a `theorem` must be a statement, and `Nat` is not one. | correct
choice: z | An error: the proof of a theorem must be a script after `by`, not a plain value such as `2`. | misc=M5
feedback: x | `theorem` and `def` share a shape: a name, a colon, a type, `:=`, a value. The difference that matters here is one check. A `theorem` asks Lean to confirm that its type is a statement, and `Nat` is a type of data.
feedback: y | Right. Lean's message names the problem and prints the type it refused.
feedback: z | A proof can be written as a value directly, or as a script after `by` that builds the value. Both are allowed. The problem here is the type `Nat`, not the missing `by`.
```

```commit
id: b
kind: choice
prompt: `p ∧ q` (read "p and q") is a structure, like those of chapter 02. The context holds `hp : p` and `hq : q`. Which term proves `q ∧ p`?
choice: x | `⟨hp, hq⟩`: both proofs, in any order | misc=pair-any-order
choice: y | `⟨hq, hp⟩`: both proofs, in this order | correct
choice: z | `hq`: one half shows that the pair holds | misc=one-half-enough
choice: w | `true`: both facts hold, so it is true | misc=bool-is-proof
feedback: x | The brackets fill the fields of the structure in order, left then right. For `q ∧ p` the first field needs a proof of `q`, and `hp` proves `p`, so Lean refuses `⟨hp, hq⟩`. It would prove `p ∧ q`.
feedback: y | Right. The angle brackets fill the fields in order, as for any structure in chapter 02: the first field of `q ∧ p` needs a proof of `q`, so `hq` goes first.
feedback: z | `hq` has type `q`, and the goal is `q ∧ p`, a different type. A structure value needs every field filled, and `And` has no way to build a pair from one half.
feedback: w | `true` is a `Bool`, one of two data values. It is not evidence for any statement. REASON shows Lean's message when a `Bool` is offered as a proof.
```

## LAB

:::lab proof-theater model=03-statements-are-types/examples/ProofValues caption="What you're looking at: six one-step proofs from examples/ProofValues.lean, with Lean's own goal before each step and after it. Step with Next and Previous (or the arrow keys)."
Before each step, read the goal after `⊢` (read "the goal is") and say what kind of value would fit it: a pair, a function, or a proof of `True`. Then step and compare. Each proof is one step, `exact` followed by a value, or `trivial`: `exact e` hands Lean the value `e` as the proof of the goal. When the value fits, Lean shows no goals left.
:::

Each step carries the SAFE badge of {{lesson 03-01}}. The first proof, `pair_of`, builds `⟨hp, hq⟩` for the goal `p ∧ q`. What happens with the two proofs in the other order? `demos/PairOrder.lean` tries it on the same goal; here is its goal tree, where the step fails:

:::tree 03-statements-are-types/demos/PairOrder
:::

The tree draws only the goal. Here is the whole state before that step, with the two hypotheses the brackets use:

:::state 03-statements-are-types/demos/PairOrder@o1 before

Read the hypotheses and the goal: which proof does the first field of `p ∧ q` need, and which one did the brackets put there? Reveal b shows Lean's message.

:::reveal a
Lean refuses the theorem and prints the type it refused. `demos/TheoremNeedsProp.lean` tries the theorem from the commit, and also the other direction, a `def` whose type is a statement. That one is accepted, with a warning from Lean's linter (a checker for style problems). Each comment above a command is what Lean printed, locked in by `#guard_msgs`:

```lean
/--
error: type of theorem `TheoremNeedsProp.two` is not a proposition
  Nat
-/
#guard_msgs in
theorem two : Nat := 2

/--
warning: Definition `two_eq_two` is a proposition; use `theorem` instead of `def`

Note: This linter can be disabled with `set_option linter.defProp false`
-/
#guard_msgs in
def two_eq_two : 2 = 2 := by
  rfl
```

A **proposition** is another word for a statement. REASON starts from this message.
:::

:::misconception M5 src=chapters/03-statements-are-types/demos/TheoremNeedsProp.lean
A proof after `:=` can be a term or a script after `by`; both are proofs, so a missing `by` is not what Lean refuses in commit a. And `theorem` and `def` are not two languages. Both give a name to a value of a type. The difference that matters here is one condition: the type of a `theorem` must be a statement, a `Prop`. A `theorem` whose type is `Nat` is an error, and a `def` whose type is a statement draws a warning that suggests `theorem`.
:::

:::reveal b
`⟨hq, hp⟩`: the first field of `q ∧ p` needs a proof of `q`. The tree in LAB shows the same rule on the goal `p ∧ q`, where `⟨hq, hp⟩` is the dead end. Lean names the two types that disagree (`demos/PairOrder.lean`):

{{output 03-statements-are-types/demos/PairOrder}}

A **constructor** is the function that builds a value of a structure from its fields; the brackets stand for the constructor of `And`, which Lean prints as `And.intro`. The message says that its first argument, `hq`, has type `q` where `p` is expected. The right order passes. Here it is in the lesson's example, as a one-step script:

```lean
theorem pair_of (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  exact ⟨hp, hq⟩ -- @at p0 -- @safe
```
:::

## REASON

### A theorem names a value

If you picked "Lean accepts it", you read `theorem` as another spelling of `def`. The two do share a shape: a name, a colon, a type, `:=`, and a value of that type. `def double (n : Nat) : Nat := n + n` names a function ({{lesson 01-03}} or {{lesson 01-00}}). A `theorem` names a value too. The difference that matters here is one check: **the type of a theorem must be a statement**, a value of type `Prop`. `Nat` is a type of data, so Lean refuses `theorem two : Nat := 2`.

If you picked "it must be a script after `by`", look at this theorem from `demos/ProofTerms.lean`. It has no `by`:

```lean
theorem even_pair : IsEven 4 ∧ IsEven 6 := ⟨trivial, trivial⟩

/-- info: ProofTerms.even_pair : IsEven 4 ∧ IsEven 6 -/
#guard_msgs in
#check even_pair
```

A proof can be written as a **term**, the value itself, as here. It can also be written as a **tactic script** after `by`: a list of steps that builds the value for you. Both end in a value; chapter 04 shows Lean printing the value a script built.

`#check` prints the type of whatever you give it, and a proof is a value like any other. Read the output as "`even_pair` has type `IsEven 4 ∧ IsEven 6`", or, since that type is a statement, "`even_pair` is a proof that 4 is even and 6 is even". The name stands for the proof. Its type is its statement.

:::fold Write something before opening: what is the type of even_pair? And what is the type of that type?
The type of `even_pair` is its statement, `IsEven 4 ∧ IsEven 6`. The type of that statement is `Prop`, the type of all statements: in {{lesson 03-01}}, `#check 2 + 2 = 5` printed `Prop`. So there are three levels: the proof, its statement, and `Prop`. Data has the same three levels: `3` has type `Nat`, and `Nat` itself has a type, `Type`. The type of a type is called a **sort**: `Type` for data, `Prop` for statements. A common slip is to say "the type of a proof is `Prop`". That skips a level, like saying the type of `3` is "a type" when it is `Nat`.
:::

:::figure I306 caption="What you're looking at: three levels for data and for proofs alike. 3 has type Nat, whose type is Type; even_pair has type IsEven 4 ∧ IsEven 6, whose type is Prop." misread="the type of a proof is `Prop`"

### `True`, `trivial` and `rfl` are proofs

The smallest statement is `True`, the statement that holds with nothing to show. It has one proof, named `trivial` (`demos/ProofTerms.lean`):

```lean
/-- info: trivial : True -/
#guard_msgs in
#check trivial
```

{{lesson 03-01}} left a question open. `decide` found no decision procedure for `IsEven 4`, so how do you prove that 4 is even? Read the definition of `IsEven`. Its third equation says that `IsEven (n + 2)` is `IsEven n`. So `IsEven 4` is `IsEven 2`, which is `IsEven 0`, which the first equation says is `True`. So `trivial`, the proof of `True`, is also a proof of `IsEven 4`. That is how `even_pair` was built: `⟨trivial, trivial⟩`, one `trivial` for each half.

:::lean src=chapters/03-statements-are-types/demos/ProofTerms.lean
When Lean checks a value against an expected type, it computes both types as far as the definitions allow, and accepts the value if they agree.
:::

`rfl` is a proof value too. {{lesson 01-05}} or {{lesson 01-00}} used it for equations whose two sides compute to the same value: it is the proof that a value equals itself. Take the status check `isSuccess` from {{lesson 03-01}}. For `isSuccess 204 = true`, Lean computes `isSuccess 204` to `true`, the equation becomes `true = true`, and `rfl` fits.

There is also a **tactic** called `trivial`, written after `by`. It is a different thing from the value `trivial`. The tactic tries a few closing moves in turn, one of which proves `True`, and keeps the first that works ({{lesson 05-03}} lists them). Here it closes a pair whose halves are both hypotheses (`demos/TrivialPair.lean`):

```lean
theorem pair_by_trivial (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  trivial
```

Before and after the step:

:::state 03-statements-are-types/demos/TrivialPair@t1 both

The goal is gone, and nothing shows how the tactic built the pair.

Because the tactic does so much, some exercises turn it off, so that the step it would hide is yours to write.

### `exact` hands over a value

The proofs in the example file are written as scripts of one step: `by exact ⟨trivial, trivial⟩` in place of the term `⟨trivial, trivial⟩`. Inside `by`, Lean shows you the goal, the statement still to prove. The tactic `exact e` hands Lean the term `e` and asks one question: is the type of `e` the goal, once both are computed? If yes, the goal is closed. If no, Lean reports a type mismatch, and the goal stays open. Here is the even step, which the next sections explain, before and after `exact`:

:::state 03-statements-are-types/examples/ProofValues@p3 both

After `by`, a value (a name, `fun …`, `⟨…⟩`) needs `exact` in front of it. Written alone, Lean reads it as a tactic and stops with an error. `demos/ValueAfterBy.lean` writes `fun h => h` alone after `by`. Lean reports two errors: the `by` block proved nothing, so the goal is unsolved; and the line with `fun` is a **parse error**, which means Lean could not even read it as Lean, so nothing on it was checked:

{{output 03-statements-are-types/demos/ValueAfterBy}}

### A proof of "and" is a pair

`∧` builds one statement from two. Lean defines it as a structure named `And`, and `p ∧ q` is notation for `And p q` (`demos/ProofTerms.lean`):

```lean
/-- info: And (a b : Prop) : Prop -/
#guard_msgs in
#check And
```

Read it as: `And` takes two statements, `a` and `b`, and returns a statement.

:::familiar code
A structure ({{lesson 02-01}} or {{lesson 02-00}}) is a record type: each value holds one value per field. `And` has two fields, and both hold proofs.
:::

A value of `p ∧ q` holds a proof of `p` in its first field and a proof of `q` in its second. So **a proof of `p ∧ q` is a pair**: a proof of `p` and a proof of `q`, in that order. You build it as you built structure values in chapter 02, with angle brackets that fill the fields in order: `⟨hp, hq⟩`, a call of the constructor. Order matters, as the tree in LAB showed. Both halves matter too: `hp` alone has type `p`, not `p ∧ q`, and `And` has no way to build a pair from one half.

:::fold Write something before opening: if you wrote the structure And yourself, as in chapter 02, what fields would it have, and of what types?
Two fields, one holding a proof of the first statement and one holding a proof of the second. `#print And` shows Lean's own definition (`demos/PrintAnd.lean`):

```lean
/--
info: structure And (a b : Prop) : Prop
number of parameters: 2
fields:
  And.left : a
  And.right : b
constructor:
  And.intro {a b : Prop} (left : a) (right : b) : a ∧ b
-/
#guard_msgs in
#print And
```

The fields are called `left` and `right`. The constructor, `And.intro`, takes a proof of `a` and a proof of `b` and returns a proof of `a ∧ b`. The braces around `{a b : Prop}` mark implicit arguments ({{lesson 01-04}} or {{lesson 01-00}}): Lean works out `a` and `b` from the two proofs. `⟨hp, hq⟩` is a short way to call this constructor. In GAPs, write the bracket form.
:::

Here is a pair in each lens.

:::two-handed math name="the even pair"
4 is even and 6 is even. Each half is `IsEven` of a number, which computes to `True`, so each half is `trivial`:

```lean
theorem even_pair : IsEven 4 ∧ IsEven 6 := by
  exact ⟨trivial, trivial⟩ -- @at p1 -- @safe
```
:::

:::two-handed code name="the status pair"
Code 204 (No Content) is a success and 404 (Not Found) is not. Each half is an equation between `Bool` values, and Lean computes each left side, so each half is `rfl`:

```lean
theorem status_pair : isSuccess 204 = true ∧ isSuccess 404 = false := by
  exact ⟨rfl, rfl⟩ -- @at p2 -- @safe
```

A pair of data, such as a status code with its reason phrase, holds two values you can read and print. This pair holds two proofs. Nothing in it runs: Lean checks once that each half has its type.
:::

A `by` block can also stand for one part of a term: in `⟨even_four, by trivial⟩`, the script builds the right half (`demos/ProofTerms.lean`):

```lean
theorem even_four : IsEven 4 := trivial

theorem even_pair_mixed : IsEven 4 ∧ IsEven 6 := ⟨even_four, by trivial⟩

/-- info: ProofTerms.even_pair_mixed : IsEven 4 ∧ IsEven 6 -/
#guard_msgs in
#check even_pair_mixed
```

### A proof of "implies" is a function

`→` also builds one statement from two: `p → q` says "if p, then q". You met the same arrow in {{lesson 01-03}} or {{lesson 01-00}}, in the types of functions: `Nat → Bool` is the type of functions from numbers to `Bool` values. The match is exact. The rule of this section, which later chapters lean on:

**A proof of p → q is a function from proofs of p to proofs of q.**

Give the function a proof of `p`, and it returns a proof of `q`. You write it with `fun`, as you wrote functions in chapter 01. The smallest one returns what it is given (`demos/ProofTerms.lean`):

```lean
theorem same (p : Prop) : p → p := fun h => h

/-- info: ProofTerms.same (p : Prop) : p → p -/
#guard_msgs in
#check same
```

Read `fun h => h` as: take a proof `h` of `p`, and return `h`. That is a proof of `p`, so the function has type `p → p`. You **use** a proof of an arrow the way you use any function: apply it. If `rule : p → q` and `hp : p`, then `rule hp` is a proof of `q`.

:::two-handed math name="the even step"
If `n` is even, then `n + 2` is even. The proof is the same function:

```lean
theorem even_step (n : Nat) : IsEven n → IsEven (n + 2) := by
  exact fun h => h -- @at p3 -- @safe
```

Why does returning `h` work? `h` has type `IsEven n`, and the function must return a value of type `IsEven (n + 2)`. The third equation of `IsEven` computes `IsEven (n + 2)` to `IsEven n`. The two types agree, so `h` fits.
:::

:::two-handed code name="the Bool step"
The same step for the check `isEven`, stated as an equation:

```lean
theorem bool_step (n : Nat) : isEven n = true → isEven (n + 2) = true := by
  exact fun h => h -- @at p4 -- @safe
```

The same proof works for the same reason: the third equation of `isEven` computes `isEven (n + 2)` to `isEven n`, so the two equations are the same.
:::

A proof of an arrow does not say that its left side holds. `even_step` covers every `n`, odd ones included. At `n = 3` it says: if 3 is even, then 5 is even. That is a true statement with a false condition. The function waits for a proof of `IsEven 3`, and `IsEven 3` computes to `False`, which has none.

:::familiar math
This is how conditional theorems are read on paper. "If n is even, then n + 2 is even" holds for every natural number n, and for an odd n it tells you nothing.
:::

:::figure I301 caption="What you're looking at: the two shapes of this lesson. A proof of p ∧ q fills both slots of a pair, in order; a proof of p → q turns any proof of p into a proof of q." misread="a proof of `p → q` shows that `p` is true"

:::deeper
Does `fun h => h` also prove `IsEven n → IsEven (2 + n)`? On paper, `2 + n` and `n + 2` are the same number. Lean refuses (`demos/EvenStep.lean`):

{{output 03-statements-are-types/demos/EvenStep}}

Lean defines addition by recursion on its right argument: `m + (k + 1)` is `(m + k) + 1`. So for a variable `n`, `n + 2` unfolds on its right argument, a numeral, to a form that the third equation of `IsEven` matches. `2 + n` would have to unfold on `n`, and `n` is a variable, so it is stuck. The two numbers are equal, but commutativity of addition is a theorem, proved by induction, not a computation. Chapter 07 starts from `0 + n`.
:::

### A `Bool` is not a proof

Commit b offered `true`. A teammate might make the same slip in a longer form: compute `isEven 4`, get `true`, and offer that result as the proof that 4 is even. In `demos/BoolIsNotProof.lean`, `fourIsEven` is defined as `isEven 4`, and the theorem `even_four : IsEven 4` uses it as the proof. Lean refuses:

:::expected 03-statements-are-types/demos/BoolIsNotProof

The message names two sorts, the types of types from the fold on the type of `even_pair`: `Bool` belongs to the sort `Type`, the sort of data types, and `IsEven 4` to the sort `Prop`, the sort of statements. A `Bool` value is data; `true` is evidence for nothing. The claim that the check returns `true` is a different object, the statement `isEven 4 = true`, and `rfl` proves it by running the computation inside the proof. This chapter's review is a **pull request**, a proposed change to shared code sent for review, that makes this slip.

### The map

A pair and a function are two rows of a larger table. Each way of building a statement matches a shape of program, and a proof of the statement is a program of that shape. Logicians call this the Curry–Howard correspondence.

:::figure I9 caption="What you're looking at: each program type beside the statement it matches and what a proof of that statement is. The two shaded rows are this lesson's; the dotted rows wait for chapters 05 and 06." misread="`∃` in `Prop` is data you can extract"

:::from-code
Read a statement as a type that states a specification, and a proof as a value that meets it. `p ∧ q` is a struct (or tuple) type with two members, and `p → q` is a function type. One difference from the code you run: nobody runs a proof. Lean checks once that the value has its type, and after that only the fact that a value exists matters. The last row of the table is where the analogy bends: a proof of "there exists" holds a witness, but a program cannot take it out and use it as data (chapter 06).
:::

:::from-math
`⟨hp, hq⟩` is ∧-introduction and `fun h => …` is →-introduction in Gentzen's natural deduction ("Untersuchungen über das logische Schließen I", Mathematische Zeitschrift 39, 1935). A proof term is a certificate that records the whole derivation, and Lean's kernel re-checks it rule by rule. `IsEven` is a predicate on ℕ defined by recursion, so `IsEven 4` and `True` are the same proposition by computation, with no lemma needed. Any two proofs of the same proposition are definitionally equal (proof irrelevance), so, as on paper, only whether a proof exists matters. Haskell Curry observed the match between proofs and programs, and William Howard stated it in notes from 1969, published in 1980; Philip Wadler, "Propositions as Types", Communications of the ACM 58(12), 2015 ([doi:10.1145/2699407](https://doi.org/10.1145/2699407)), tells the history.
:::

:::paper
Claim: 4 and 6 are both even. Proof: 4 = 2 · 2 and 6 = 2 · 3, so each is twice a natural number. ∎

Claim: for every natural number n, if n is even, then n + 2 is even. Proof: let n be even, say n = 2k. Then n + 2 = 2k + 2 = 2(k + 1), which is twice a natural number. ∎

In Lean, the arithmetic of the second proof is already inside the definition of `IsEven`, whose third equation says that n + 2 is even exactly when n is.
:::

:::not-proved
`even_step` says that adding 2 keeps a number even. It says nothing about odd numbers, and it does not show that `isEven` and `IsEven` agree: they are two separate definitions, and no theorem here connects them. `status_pair` covers the codes 204 and 404 only, and it is about `isSuccess`, not about any real server. In the Core exercise, the retry rules are hypotheses: assumed, never checked against a client's code. Axioms of the example file: {{fact 03-statements-are-types/examples/ProofValues axioms}}.
:::

## IN YOUR EDITOR

Open `chapters/03-statements-are-types/examples/ProofValues.lean` and put the cursor at the start of line {{fact 03-statements-are-types/examples/ProofValues#p0 line}}, the `exact ⟨hp, hq⟩` line of `pair_of`. The Infoview shows the goal that the step must close:

:::state 03-statements-are-types/examples/ProofValues@p0 before

Move the cursor to the end of the line. The Infoview now reports that no goals are left.

Check this lesson's exercises from the repository root:

```sh
./prove check 03-02
```

Each exercise file has GAP regions, marked by comments, where your answers go. Before you fill them, each exercise reports "starter state": the file is as shipped, which is what a new exercise should report. It turns into "goal met: pass" only when you have filled every GAP and every check passes.

For the example file itself, `./prove check chapters/03-statements-are-types/examples/ProofValues.lean` prints:

:::expected 03-statements-are-types/examples/ProofValues

## PRACTICE

The **Warm-up** shows you two proofs written as values, a pair and a function, then asks for two of your own. The **Core** comes in two variants of the same skill, building pairs and functions from the proofs you are given: the code variant on the retry rules of an HTTP client, the math variant on parity. Do either; both count. The **Stretch** is off the clock: it composes proofs of arrows the way you compose functions. The **review** `03-review` is off the clock too: a teammate's proof uses a `Bool` where a proof is needed.

Most exercises end with supplied **witness** theorems. A witness applies your theorem to concrete values and proves its hypotheses there, which shows that the hypotheses can all hold at once. A theorem whose hypotheses can never all hold says nothing, like `even_step` at `n = 3`; a witness shows that yours can. {{lesson 05-05}} returns to this.

Open them in your browser, without installing anything:

- Warm-up: {{live 03-statements-are-types/exercises/02-ex1-build-the-pair/BuildThePair}}
- Core, code: {{live 03-statements-are-types/exercises/02-ex2-retry-rules/RetryRules}}
- Core, math: {{live 03-statements-are-types/exercises/02-ex2m-even-pairs/EvenPairs}}
- Stretch: {{live 03-statements-are-types/exercises/02-ex3-compose-two-rules/ComposeRules}}

:::exercises

## EXPLAIN IT

Run `./prove notes 03` once. It writes `chapters/03-statements-are-types/NOTES.md` with the prompts for every lesson of this chapter, and it never overwrites your answers. Open that file and answer the three prompts under 03-02, about the Core exercise you did (`03-02-ex2` or `03-02-ex2m`).

Compare your answers with "03-02 check your explanation" in `chapters/03-statements-are-types/HINTS.md`.

## CARDS

```card
id: 03-02-a
q: In `theorem even_pair : IsEven 4 ∧ IsEven 6 := …`, what is the type of `even_pair`?
a: Its statement, `IsEven 4 ∧ IsEven 6`. A proof is a value whose type is the statement it proves; the statement's own type is `Prop`.
```

```card
id: 03-02-b
q: What is a proof of `p ∧ q`? And a proof of `p → q`?
a: A pair `⟨hp, hq⟩`: a proof of `p` and a proof of `q`, in that order. A function from proofs of `p` to proofs of `q`, written with `fun` and used by applying it.
```
