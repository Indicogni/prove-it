---
id: 08-01
title: Dominoes and the recursion mirror
minutes: 39
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [induction (with)]
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 08-induction/examples/DoubleInduction
figures: [I20, I149]
recall: [07-01-a, 07-05-b, 02-03-a|02-00-a]
skills: [reading-goals, intent]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: why `rfl` proves `n + 0 = n` and not `0 + n = n` ({{lesson 07-01}}), which lines of a `calc` chain Lean checks ({{lesson 07-05}}), and what Lean does with a `match` that leaves out a constructor ({{lesson 02-03}}, or {{lesson 02-00}} on the fast lane). The `rfl` and `match` cards matter most: a function on `Nat` has a row for every constructor, and this lesson writes proofs with the same shape.

## COMMIT

The chapter opened with a test: a formula for `sumTo` checked on the first thousand numbers, every check passing. A test covers the inputs it tried and no others. A claim about every `n` needs a different kind of proof. Start with a smaller claim than the `sumTo` formula, about this function:

```lean
/-- Twice `n`, by adding 2 once per step down to 0. -/
def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2
```

The claim is `double n = 2 * n` for every natural number `n`.

```commit
id: a
kind: choice
prompt: To prove `double n = 2 * n` for every `n`, a proof shows it for `0`, then shows that if it holds for `k`, it holds for `k + 1`. Is that circular?
choice: x | No: it uses the claim for `k` to prove it for `k + 1`, and from `0` that reaches every `n`. | correct
choice: y | Yes: the second part assumes the very claim that the proof is trying to establish. | misc=M38
choice: z | Partly: it covers only the numbers Lean has checked, the way a `#guard` test does. | misc=induction-checks-cases
feedback: x | Right. From `0`, one use of the step gives `1`, another gives `2`, and every natural number is reached after finitely many. The proof itself is only the two parts; nothing is repeated.
feedback: y | The second part assumes the claim for one number, `k`, and must produce it for a different number, `k + 1`. A circular proof would use the claim for `k + 1` to prove the claim for `k + 1`. Lean refuses that kind of proof; the callout after the reveal shows it.
feedback: z | Nothing is checked number by number. The proof is two finite parts, a case for `0` and one step that works for any `k`, and Lean checks each part once. Every natural number is `0` or some `k + 1`, so the two parts cover them all.
```

```commit
id: b
kind: choice
prompt: {{lesson 07-01}} showed that `rfl` cannot close `0 + n = n`, because `+` takes apart the number on its right. What can prove it?
choice: x | `rfl` after one rewrite: open `+` once, and then both sides compute to `n`. | misc=M33
choice: y | `decide`: it evaluates further than `rfl` does, past the variable `n`. | misc=decide-proves-variables
choice: z | Induction on `n`: a case for `0`, and a step that uses the claim for `k`. | correct
feedback: x | `+` takes apart the number on its right, and opening it needs to know whether `n` is `0` or some `k + 1`. When it is `k + 1`, one opening turns `0 + (k + 1)` into `(0 + k) + 1`, and `0 + k` is the same problem for a smaller unknown. However often you open `+`, an unknown is left; only a fact about `0 + k` ends it.
feedback: y | `decide` computes a closed claim, one with no variables, to `true` or `false`. With `n` in the claim there is nothing to compute, and `decide` refuses before it starts.
feedback: z | Right. Induction takes apart `n`, the number `+` looks at, so each case computes as far as it needs to, and the hypothesis about `k` supplies the rest.
```

## LAB

The lab's proofs use three words. A proof by **induction** on `n` has two parts. The **base case** proves the claim for `0`. The **step case** proves the claim for `k + 1`, for an arbitrary `k`, and while it does so it may use the claim for `k`. That claim for `k` is the **induction hypothesis**, usually named `ih`.

:::lab proof-theater model=08-induction/examples/DoubleInduction caption="What you're looking at: three proofs that double n = 2 * n, step by step, with SAFE and CHOICE badges and Lean's goals at each step. Step with Next and Previous, or the arrow keys."
The file proves the same claim three times. Start with `double_eq`, the first proof. Before you step past its first line, `induction n with`, say how many goals you expect after it and what each one asks. Then, in its step case, before the `rw [double]` line runs, read the hypothesis `ih`: what does it say, and about which number? Finally compare `double_eq_rec`, the third proof, with `double`, line by line.
:::

:::reveal a
"No: it uses the claim for `k` to prove it for `k + 1`". In the lab, the step case of `double_eq` holds `ih`, a fact about `k`, and asks for a fact about `k + 1`. The proof is a finite object: one case for each constructor of `Nat`, and Lean checks each case once.

A circular proof is a different thing, and Lean refuses it. The course file `demos/CircularProof.lean` writes two proofs as recursive functions. `double_eq` uses itself on `k` to prove the claim for `k + 1`. `double_eq_again` uses itself on its own input `n`:

```lean
theorem double_eq : (n : Nat) → double n = 2 * n
  | 0 => rfl
  | k + 1 => by
    rw [double, double_eq k]
    omega

theorem double_eq_again : (n : Nat) → double n = 2 * n
  | n => double_eq_again n
```

Lean accepts the first and refuses the second:

{{output 08-induction/demos/CircularProof}}

"It is unchanged in the recursive calls" is the whole objection. A call on the same input would never reach a case that stops. Two phrases in the message need a gloss:

- "structural recursion": each recursive call is on a field of the input, as `double n` is on the `n` inside `n + 1` ({{lesson 02-03}}, or {{lesson 02-00}} on the fast lane). Lean tried it, and `n` is no smaller than `n`.
- "well-founded recursion": each call makes some measure smaller; chapter 09 ({{lesson 09-03}}) treats it. Lean found no argument it could measure.
:::

:::misconception M38 src=chapters/08-induction/demos/CircularProof.lean
Induction does not assume what it proves. With `induction n`, the only use of the claim you get is `ih`, the claim for `k`, and the goal is the claim for `k + 1`: there is no way to ask for the claim at `k + 1` itself. When you write the proof as a recursive function instead, Lean's termination check does that job: a call at a smaller number is accepted, and a call at its own input, as in `double_eq_again`, is refused before the proof exists.
:::

:::reveal b
"Induction on `n`". `decide` ({{lesson 01-05}}, or {{lesson 01-00}} on the fast lane) proves a claim about particular numbers, and refuses one with a variable. `demos/DecideNeedsClosed.lean` asks it about the chapter's `sumTo` formula twice, first for `n = 100`:

```lean
theorem at_hundred : 2 * sumTo 100 = 100 * (100 + 1) := by
  decide
```

That theorem passes. The second asks for every `n`, and Lean refuses:

{{output 08-induction/demos/DecideNeedsClosed}}

A **free variable** is a name the claim uses without giving it a value, here `n`. The hint's `+revert` option is outside this course's tools; it would only put `n` back into the claim as "for every `n`", which is the claim `decide` cannot compute.

Induction works where `decide` cannot. The course file `examples/ZeroAdd.lean` proves `0 + n = n` from the definition of `+` alone. In the step case, the `show` line writes the goal the way the second line of `+` computes it: {{goals 08-induction/examples/ZeroAdd@z3}}. The left side now contains `0 + k`, and the hypothesis says `0 + k = k`.
:::

:::misconception M33 src=chapters/08-induction/examples/ZeroAdd.lean
Lean is not inconsistent about `0 + n` and `n + 0`. `+` takes apart the number on its right ({{lesson 07-01}}), so `n + 0 = n` holds by computation and `0 + n = n` needs a proof. Induction on `n` takes apart the same number, so each case computes as far as it needs to. `zero_add'` is a complete proof from the definition of `+`.
:::

## REASON

### The step assumes less than it proves

If you picked "circular", you read the hypothesis as the claim itself. It is the claim for one number, `k`. The goal is the claim for the next number, `k + 1`, a different statement. If you picked "only the numbers Lean has checked", you read the proof as a test that runs. It never runs on any number. Lean checks two finite parts, once.

Why do two parts cover every number? Every natural number is built by the two constructors of `Nat` ({{lesson 02-02}}, or {{lesson 02-00}} on the fast lane): `0`, or `k + 1` for a smaller `k`. Take any number, say `3`. The base case proves the claim for `0`. The step turns that into a proof for `1`, then `2`, then `3`.

:::familiar math
On paper, the principle of induction for a property P of natural numbers reads: if P(0), and for every k, P(k) implies P(k + 1), then P(n) for every n. Written as one formula, (P(0) ∧ ∀k, P(k) → P(k + 1)) → ∀n, P(n). Lean's two cases are its two premises:

<!-- lint-allow: number reason=the 0 and 1 of the induction schema P(0), P(k + 1) are terms of the formula, not counts -->

| On paper | In `induction n with` |
|---|---|
| the property P | the goal, read as a statement about `n` (Lean calls it the **motive**) |
| P(0) | the case `zero` |
| ∀k, P(k) → P(k + 1) | the case `succ k ih`: `k` is arbitrary, `ih` is P(k), the goal is P(k + 1) |
| ∀n, P(n) | the theorem, once both cases are closed |
:::

You have seen this shape before, in a function. `double` has a row for `0` that answers at once, and a row for `n + 1` that calls `double` on the smaller number `n`. A proof by induction has a case under each row, and the hypothesis sits where the recursive call sits. The figure steps through this mirror, through the usual domino picture, and back to the function.

:::figure I20 caption="What you're looking at: double's two rows, the proof's two cases under them, the domino picture, then both call chains side by side: double 3 calls double 2, and the proof for 3 uses the proof for 2." misread="induction is a physical process, not a function"

Induction is the last dotted card on the proof-patterns map of {{lesson 03-04}}. From this lesson it is usable, and so is every other card on the map:

:::figure I149 caption="What you're looking at: the proof-patterns map from 03-04, drawn as it stood then; the dotted induction card, labelled 08, is this lesson's move. With it, every card on the map is now usable." misread="contradiction and contrapositive are the same move"

### What `induction n with` gives you

Here is `double_eq`, the first proof in the lab, from `examples/DoubleInduction.lean`:

```lean
theorem double_eq (n : Nat) : double n = 2 * n := by
  induction n with -- @at s1 -- @safe
  | zero => rfl -- @at s2 -- @safe
  | succ k ih =>
    rw [double] -- @at s3 -- @safe
    rw [ih] -- @at s4 -- @safe
    omega -- @at s5 -- @safe
```

{{tactic induction}} `n with` replaces the goal by one case per constructor of `Nat`, and each line that starts with `|` (read "case") handles one of them, as each row of a `match` does. The word after `|` is a constructor, `zero` or `succ`. The names after the constructor are yours to choose: `k` is the smaller number, and `ih` is the induction hypothesis. Here is each case as Lean shows it when the case starts:

:::state 08-induction/examples/DoubleInduction@s2 before

:::state 08-induction/examples/DoubleInduction@s3 before

The line `case succ` tags the goal with its constructor. The goal says `k + 1`, not `Nat.succ k`: the principle `induction` applies for `Nat` is stated with `0` and `n + 1` (the fold on the recursor, in the section "A proof is a recursive function", prints it). The zero case has no hypothesis, and both of its sides compute to `0`, so `rfl` closes it. The step case has `k`, the hypothesis `ih` about `k`, and a goal about `k + 1`.

:::deeper
Without `with`, plain `induction n` makes the same cases and names their parts itself. The second proof in the file, `double_eq_cases`, does this. After its first line there are {{fact 08-induction/examples/DoubleInduction#c1 goals_after}} goals, {{goals 08-induction/examples/DoubleInduction@c1}}. The number in the step goal is `n✝`, and the hypothesis in its context gets a made-up name of the same kind. These are inaccessible names, the dagger names of {{lesson 04-01}}: no text you write can refer to them until `case succ k ih =>` names them. The `with` form names them in one place, and this chapter writes it.

The alternatives are the constructors, so Lean checks them the way it checks the rows of a `match`. A misspelled name and a missing case are both refused, as `demos/InductionAlternatives.lean` pins:

```lean
/--
error: Invalid alternative name `suc`: Expected `succ`
---
error: Alternative `succ` has not been provided
-/
#guard_msgs in
theorem misspelled (n : Nat) : double n = 2 * n := by
  induction n with
  | zero => rfl
  | suc k ih => sorry
```
:::

### The step: open the definition, use the hypothesis, finish

The step goal mentions `double (k + 1)`. The hypothesis mentions `double k`. The first move connects them. `rw [double]` rewrites with a line of the definition: Lean turns each line of a definition by pattern matching into an equation, and `rw` uses the line whose left side matches, here the `n + 1` line. This chapter calls that **opening a definition**. It is the `rw` of {{lesson 07-02}}, with the definition's own lines as the equations:

:::state 08-induction/examples/DoubleInduction@s3 after

Now the goal contains `double k`, the left side of `ih`. `rw [ih]` replaces it by `2 * k`:

:::state 08-induction/examples/DoubleInduction@s4 after

What is left is linear arithmetic, which `omega` settles ({{lesson 07-05}}). Every step carries the SAFE badge: `induction` replaces the goal by cases that together say the same thing, and `rw` with an equation replaces a term by an equal one. Neither can turn a provable goal into an unprovable one.

Here is what happens if you skip the recipe and try `rfl` in the step case:

:::read-the-error 08-induction/demos/StepByRfl
- Lean underlines the `rfl` of the step case, on line {{fact 08-induction/demos/StepByRfl first_error_line}}. The zero case on the line above was accepted.
- "The left-hand side … is not definitionally equal to the right-hand side" means that computing did not make the two sides the same term ({{lesson 07-01}}). It does not mean they differ. The context under the message lists `ih`: the hypothesis was there, and nothing used it.
- The real cause: `rfl` can open `double (k + 1)` with the `n + 1` line, and then it meets `double k`. To go further it must know whether `k` is `0` or a successor, and `k` is a variable. This is the wall that `0 + n` hit ({{lesson 07-01}}). Only `ih` says what `double k` is.
- The fix is the recipe: `rw [double]`, then `rw [ih]`, then `omega`.
:::

### Why the hypothesis matters

`cases n` ({{lesson 05-02}}) splits `n` into the same two cases and gives no hypothesis. The same step then fails (`demos/CasesNoHypothesis.lean`): `omega`'s **atoms**, the terms it treats as unknown numbers ({{lesson 07-05}}), are `k` and `double k`. Nothing links them, so `double k` smaller than `2 * k` looks possible to it:

{{output 08-induction/demos/CasesNoHypothesis}}

With `induction`, the context holds exactly the missing link, `ih`.

### Two shapes of the same proof

:::two-handed code name="the doubling loop"
Read `double` as a loop that starts from `0` and adds `2` once per iteration, `n` iterations in all. A loop is checked with an **invariant**, a fact that holds before the first iteration and that each iteration keeps: here, "after `k` iterations the result is `2 * k`". The base case of `double_eq` is the invariant at the start. The step case is one iteration keeping it: from `ih`, the invariant after `k` iterations, it proves it after `k + 1`. A test checks some iteration counts; the induction checks the loop body once, for any count, and so covers them all.
:::

:::two-handed math name="zero on the left"
`0 + n = n` is the fact {{lesson 07-01}} could not compute. When arithmetic is built from Peano's axioms, with addition defined by recursion on the right number, it is among the first facts proved by induction. The course file `examples/ZeroAdd.lean` proves it from the two defining lines of `+`, `m + 0 = m` and `m + (k + 1) = (m + k) + 1`:

```lean
theorem zero_add' (n : Nat) : 0 + n = n := by
  induction n with -- @at z1 -- @safe
  | zero => rfl -- @at z2 -- @safe
  | succ k ih =>
    show 0 + k + 1 = k + 1 -- @at z3 -- @safe
    rw [ih] -- @at z4 -- @safe
```

The base case `0 + 0 = 0` is the first line of `+`. In the step, the goal is `0 + (k + 1) = k + 1`, and the second line of `+` computes its left side one step:

```text
0 + (k + 1)      computes to      (0 + k) + 1
```

`+` groups to the left, so Lean prints `(0 + k) + 1` without brackets, as `0 + k + 1`. `show` ({{lesson 04-04}}) writes the goal in that computed form, so that `0 + k`, the left side of `ih`, appears in it. `rw [ih]` turns it into `k`, and `rw` closes the goal with `rfl`. The fact is linear, so `omega` ({{lesson 07-05}}) would settle it in one line. Here the definition of `+` is enough, and the same method reaches facts `omega` cannot, such as the `sumTo` formula of {{lesson 08-02}}.
:::

### A proof is a recursive function

The third proof in the file is written the way `double` is:

```lean
theorem double_eq_rec : (n : Nat) → double n = 2 * n
  | 0 => by rfl -- @at r1 -- @safe
  | k + 1 => by
    rw [double] -- @at r2 -- @safe
    rw [double_eq_rec k] -- @at r3 -- @safe
    omega -- @at r4 -- @safe
```

Read it beside `double`. It has a row for `0` and a row for `k + 1`, and the second row calls `double_eq_rec` on `k`. Its type `(n : Nat) → double n = 2 * n` is a function type: given a number, it returns a proof about that number. The call `double_eq_rec k` returns the proof for `k`, which is what `ih` held in `double_eq`. Lean accepts the call because `k` is smaller than `k + 1`: this is the structural recursion of {{lesson 02-03}} (or {{lesson 02-00}} on the fast lane), the same check that makes `double` stop. `double_eq_again` called itself on its own input and was refused. So the induction hypothesis is a recursive call that Lean has checked.

Chapter 03 lined up program types with statements, in the table of figure I9 ({{lesson 03-02}}). A proof by induction adds nothing new to that table: it is a function in the "for all" row, written by recursion. The last frame of figure I20 shows the two call chains side by side.

:::deeper
The tactic and the recursive function are two spellings of one principle. Lean creates a **recursor** for every inductive type, a function that does recursion over it. `demos/ChapterCards.lean` prints the one for `Nat`:

```lean
/--
info: @Nat.rec : {motive : Nat → Sort u_1} →
  motive Nat.zero → ((n : Nat) → motive n → motive n.succ) → (t : Nat) → motive t
-/
#guard_msgs (whitespace := lax) in
#check @Nat.rec
```

Read `motive` as the claim, a statement about each number `t`. `Sort u_1` says the claim may be a statement or a type; ignore the `u_1` here. The recursor takes a proof for `Nat.zero` and a step from a proof for `n` to a proof for `n.succ`, and returns a proof for every `t`. When `motive t` is a statement, this is the induction principle; when it is a type such as `Nat`, it is recursion.

`induction n` applies a version of it stated with `0` and `n + 1`, which is why the step goal says `k + 1`:

```lean
/--
info: @Nat.recAux : {motive : Nat → Sort u_1} →
  motive 0 → ((n : Nat) → motive n → motive (n + 1)) → (t : Nat) → motive t
-/
#guard_msgs (whitespace := lax) in
#check @Nat.recAux
```

<!-- lint-allow: number reason=1888 is the year of Dedekind's book, not a count -->
Your zero case and your step case are its two arguments. Dedekind (*Was sind und was sollen die Zahlen?*, 1888) proved the recursion theorem: a function given by a base value and a step exists and is unique. Peano's *Arithmetices principia*, a year later, took induction as a basic law of arithmetic.
:::

:::paper
Claim: for every natural number n, double n = 2n. Proof by induction on n. Base: double 0 = 0 = 2 · 0, by the first line of the definition. Inductive part: assume double k = 2k. Then double (k + 1) = double k + 2 by the second line of the definition, which is 2k + 2 by the assumption, which is 2(k + 1). By induction the claim holds for every n.
:::

:::not-proved
`double_eq` is about this `double` on `Nat`, which has no largest number. It says nothing about a doubling function on the fixed-width integers of most programming languages, where a large enough input wraps around. It says nothing about how long the compiled `double` takes, or whether a deep recursion fits in memory. `zero_add'` is about `+` on `Nat` only. Axioms of the worked file: {{fact 08-induction/examples/DoubleInduction axioms}}. They come from the proof `omega` builds: `zero_add'`, which uses no `omega`, has {{fact 08-induction/examples/ZeroAdd axioms}}, and `demos/ChapterCards.lean` pins the same two for a fact that `omega` proves alone.
:::

:::from-code
A proof by induction is a recursive function whose return type mentions its argument. The base case is the `0` branch, and the induction hypothesis is the value of the recursive call. Lean's termination check is what keeps it honest: a call on a smaller input is accepted, a call on the same input is refused. Unlike a test, the function is never run; the kernel checks its type once.
:::

:::from-math
In Peano arithmetic, induction is an axiom schema. In Lean it is a rule of the type theory: declaring `Nat` as an inductive type makes the kernel add its recursor, and `#print axioms` lists nothing for it (`demos/ChapterCards.lean`):

```lean
/-- info: 'Nat.rec' does not depend on any axioms -/
#guard_msgs in
#print axioms Nat.rec
```

The recursor of `Nat` is the induction principle, and `induction n` applies a form of it stated with `0` and `n + 1` (`Nat.recAux`, in the fold above). Lists and trees later in this chapter get their own recursors the same way, so induction on them needs no new axiom either.
:::

## IN YOUR EDITOR

Open `chapters/08-induction/examples/DoubleInduction.lean` and put the cursor at the end of the `rw [double]` line in the step case of `double_eq` (line {{fact 08-induction/examples/DoubleInduction#s3 line}}). The Infoview shows the goal with `double` opened once:

:::state 08-induction/examples/DoubleInduction@s3 after

Move the cursor up to the `| succ k ih =>` line and compare: the goal had `double (k + 1)`, and the hypothesis `ih` has not changed. Then try the error yourself: replace the three lines of the step case with `rfl`, read the message, and undo the edit. Check this lesson's exercises from the repository root:

```sh
./prove check 08-01
```

Each exercise reports "starter state" until you fill its GAPs. To check the worked file on its own, run `./prove check chapters/08-induction/examples/DoubleInduction.lean`. You should see:

:::expected 08-induction/examples/DoubleInduction

## PRACTICE

The Warm-up gives you the induction and the zero case; you write one step case. The Core asks for a whole proof by induction, with a worked proof in the same file as a model: in the code variant, the room in a buffer that doubles as it grows; in the math variant, a successor on the left of `+`. The read-the-state item reads a step that used `ih` one line too early.

- Warm-up `08-01-ex1` in the browser: {{live 08-induction/exercises/01-ex1-triple-by-induction/Triple}}
- Core `08-01-ex2` in the browser: {{live 08-induction/exercises/01-ex2-buffer-room/Capacity}}
- Core `08-01-ex2m` in the browser: {{live 08-induction/exercises/01-ex2m-successor-on-the-left/SuccAdd}}

Do either Core variant; both count. The AI item `08-ai1` (off the clock) asks whether a `decide` proof about the first hundred retry counts settles a contract about every count.

:::exercises

## EXPLAIN IT

Open `chapters/08-induction/NOTES.md` (run `./prove notes 08` first if it does not exist yet) and answer the three prompts under 08-01, about the Core exercise you did (`08-01-ex2` or `08-01-ex2m`).

Compare your answers with "08-01 check your explanation" in `chapters/08-induction/HINTS.md`.

## CARDS

```card
id: 08-01-a
q: In `induction n with … | succ k ih => …`, what does `ih` say, and what does the goal say?
a: `ih` is the claim for `k`; the goal is the claim for `k + 1`. `ih` plays the part of the recursive call on the smaller number.
```

```card
id: 08-01-b
q: Why does `rfl` close the zero case of `double n = 2 * n` but not the step case?
a: `double 0` and `2 * 0` both compute to `0`. `double (k + 1)` computes to `double k + 2` and stops, because `k` is a variable; only the hypothesis `ih` says what `double k` is.
```
