---
id: 08-04
title: When the hypothesis is too weak
minutes: 41
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [induction (generalizing), revert, clear]
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 08-induction/examples/SumLoop
figures: [I22]
recall: [08-02-a, 08-01-b, 06-01-a]
skills: [reading-goals, abstraction]
milestone: 4
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what the step case of an induction on a list holds ({{lesson 08-02}}), what the induction hypothesis is ({{lesson 08-01}}), and what a `∀` is in Lean ({{lesson 06-01}}). The last one matters most today. The fix this lesson teaches makes the induction hypothesis start with `∀`, and a `∀` is a function you can give any value.

## COMMIT

Some functions carry their result along as they recurse. Here is `sumTo`, the sum from the chapter's opening, rewritten as a loop:

```lean
/-- The same sum as a loop: add `n`, then `n - 1`, … into the accumulator `acc`. -/
def sumLoop : Nat → Nat → Nat
  | 0, acc => acc
  | n + 1, acc => sumLoop n (acc + (n + 1))
```

The second argument, `acc`, is an *accumulator*: a parameter that holds the result built so far. `sumLoop 3 0` adds 3 into the accumulator, then 2, then 1, and returns the total. The claim is that the loop ends at `sumTo n + acc`, for every `n` and every `acc`. A first proof, `demos/LoopStuck.lean`, inducts on `n` the way {{lesson 08-02}} did. In the step case it opens both definitions and reaches this state:

:::state 08-induction/demos/LoopStuck@stuck after

```commit
id: a
kind: choice
prompt: Read the state of the stuck step: the hypothesis `ih`, and the goal after opening `sumLoop` and `sumTo`. What does it tell you about the claim?
choice: x | It is false for some `n` and `acc`, or this goal would follow from `ih`. | misc=M40
choice: y | It can still be true: `ih` is about one accumulator, the goal about another. | correct
choice: z | It can still be true: open `sumLoop` once more, and `omega` closes the goal. | misc=open-more-fixes-stuck
feedback: x | A stuck step says that this attempt holds no fact that fits the goal. It says nothing about the claim itself: for that you would need an `n` and an `acc` where the two sides differ, and this lesson proves there are none.
feedback: y | Right. `ih` talks about `sumLoop k acc`, and the goal about `sumLoop k (acc + (k + 1))`. The claim may hold for both; the proof has no fact about the second.
feedback: z | `sumLoop k (acc + (k + 1))` cannot be opened: `k` is a variable, so no line of `sumLoop` fits it. And opening it further would only reach more accumulators that `ih` says nothing about.
```

The program only ever calls the loop with the accumulator 0. So maybe the claim should say less.

```commit
id: b
kind: choice
prompt: You want `sumLoop n 0 = sumTo n`, the case the program calls. Which plan works?
choice: x | Prove exactly that by induction on `n`; a more general claim could only be harder. | misc=M96
choice: y | Use `decide`: the accumulator is the constant 0, so nothing is left to search. | misc=decide-proves-variables
choice: z | Prove `sumLoop n acc = sumTo n + acc` for every `acc` first, then take `acc` to be 0. | correct
feedback: x | In the step, the loop moves on with the accumulator `0 + (k + 1)`, not `0`, so a hypothesis about `sumLoop k 0` does not fit. The special case is stuck for the same reason as commit a.
feedback: y | `n` is still a variable, and `decide` settles only claims without free variables ({{lesson 08-01}}). It refuses this goal.
feedback: z | Right. The general claim is the one an induction can carry: its hypothesis covers the accumulator `0 + (k + 1)` that the step needs. The case at 0 then follows in one rewrite.
```

## LAB

:::lab proof-theater model=08-induction/examples/SumLoop caption="What you're looking at: sumLoop_eq proved with induction n generalizing acc, one tactic at a time. In the succ case the hypothesis starts with ∀ acc, so it fits any accumulator."
Step to the first line of the `succ` case, `rw [sumLoop]`. Read `ih` and the goal after that line. Which accumulator does the goal mention, and can `ih` talk about it? Then step through `rw [ih]`.
:::

:::reveal a
"`ih` is about one accumulator, the goal about another": the claim can still be true. The proof in the lab is the stuck attempt with one change: `induction n generalizing acc` instead of `induction n`. After it, the hypothesis is a fact about every accumulator, and the goal's `acc + (k + 1)` is one of them. A stuck step is a fact about a proof attempt, not about the claim. Opening `sumLoop` once more is no way out: `sumLoop k (acc + (k + 1))` cannot be opened while `k` is a variable, because no line of `sumLoop` fits it.
:::

:::misconception M40 src=chapters/08-induction/demos/LoopStuck.lean
A stuck induction step does not make the theorem false. Often the hypothesis is too weak: the induction fixed a variable that the recursion changes. Generalize that variable, and the same claim goes through.
:::

:::reveal b
"Prove the general claim for every `acc` first." The general claim is the one an induction can carry, because its hypothesis fits the accumulator the step needs. The special case then follows in one rewrite (`sumLoop_zero`, at the end of REASON). Proving more is what made the proof possible.
:::

## REASON

### Stuck is not false

If you picked "the claim must be false", you read a stuck step as a counterexample. Here is Lean's output for the stuck attempt, `demos/LoopStuck.lean`: its `zero` case closes, and its `succ` case opens `sumLoop` and `sumTo` with `rw`, then calls `omega`:

:::read-the-error 08-induction/demos/LoopStuck
- Lean underlines `omega`, the last tactic of the step case, on line {{fact 08-induction/demos/LoopStuck first_error_line}}. The `rw` before it worked. Only `omega` failed.
- "A possible counterexample may satisfy the constraints" is about letters, not about `n` and `acc`: the letters are atoms, as in {{lesson 08-02}}. The letter `d` is the atom `sumLoop k (acc + (k + 1))`.
- The real cause: `d`, the goal's atom, is tied to nothing. No letter stands for `sumLoop k acc`, the term `ih` talks about: `omega` used `ih` to replace it by `sumTo k + acc`, and `a + b ≥ 0` is what is left of `ih`. Nothing links `d` to `a`, `b` or `c`, so `omega` can pick values that meet every constraint and still break the goal: a counterexample over atoms, not over the function.
- The fix is not a stronger `omega`. The hypothesis must talk about the accumulator the goal needs: write `induction n generalizing acc`. The claim is proved that way in `examples/SumLoop.lean`.
:::

### Why the hypothesis is too weak

`sumLoop_eq (n acc : Nat)` puts `n` and `acc` before the colon, so both are in the context, fixed, when the proof starts. `induction n` proves the goal as it stands, with this one `acc` in it, for every `n`. The hypothesis is the claim for `k` with that `acc`; the step goal is the claim for `k + 1` with the same `acc`.

The rule behind this: `induction n` takes along every hypothesis that mentions `n`, and leaves everything else fixed. `demos/InductionTakesAlong.lean` adds two hypotheses to the claim, `hn : n ≤ 10` and `ha : acc ≤ 5`, and inducts on `n`. Here is its step case:

:::state 08-induction/demos/InductionTakesAlong@t4 before

`hn` mentions `n`, so it went into the claim: `ih` now starts with `k ≤ 10 →`, and `hn` is back for `k + 1`. `ha` mentions only `acc`, so it stayed in the context, untouched, and so did `acc`. Written as the property P that the induction proves for each number:

| The proof | P(n) |
|---|---|
| `induction n`, with `acc` fixed | `sumLoop n acc = sumTo n + acc`, for the one `acc` in the context |
| `induction n generalizing acc` | for every `acc`, `sumLoop n acc = sumTo n + acc` |

The hypothesis is P(k). In the first row it speaks about one accumulator; in the second, about all of them.

Now open `sumLoop` in the step goal. Its second equation says that `sumLoop (k + 1) acc` is `sumLoop k (acc + (k + 1))`: the loop calls itself with a new accumulator. The goal needs the claim at `k` for the accumulator `acc + (k + 1)`, and the hypothesis offers it only for `acc`.

{{lesson 08-01}} read the induction hypothesis as the recursive call of a proof. A proof by `induction n` with `acc` fixed is a recursive function that may call itself only with the same `acc`. `sumLoop` calls itself with a different one, so the proof cannot follow it. That gives the rule of thumb of this lesson:

**Generalize every argument that changes in the recursive call.** To *generalize* a variable is to keep it under a `∀` in the claim the induction proves, instead of fixed in the context. In `sumLoop`, `n` shrinks (induct on it) and `acc` grows (generalize it).

### The fix: induction … generalizing

`induction n generalizing acc` proves the claim for every `acc` at once. Its hypothesis starts with `∀ (acc : Nat)`, read "for all `acc` of type `Nat`". A `∀` is a function ({{lesson 06-01}}): give it an accumulator, and it returns the claim for that accumulator. Here is the step case, before and after `rw [ih]`:

:::state 08-induction/examples/SumLoop@s5 both

`rw [ih]` looks for the left side of `ih`, `sumLoop k _` with any accumulator in the blank. It finds `sumLoop k (acc + (k + 1))`, takes that accumulator, and rewrites. Notice that `acc` now sits *below* `ih` in the context. It is a fresh accumulator for this case. The `acc` inside `ih` is bound by the `∀`: a placeholder for any accumulator.

Every step of the proofs in this section is SAFE: `induction` in any form, `rw` with an equation, `omega` and `rfl` never turn a provable goal into an unprovable one.

:::two-handed math name="every starting point"
The progression that starts at `a` and goes up by 2 has `a` as its term 0, and from term 1 on it is the progression that starts at `a + 2`. `examples/Progression.lean` defines it that way:

```lean src=chapters/08-induction/examples/Progression.lean
def prog : Nat → Nat → Nat
  | a, 0 => a
  | a, n + 1 => prog (a + 2) n
```

<!-- lint-allow: number reason=1 and 3 are starting values of the progression, not counts -->
Started at 1, it lists the odd numbers, and the claim is `prog 1 n = 2 * n + 1`. Induction on `n` with the start fixed at 1 gets stuck: the step needs term `k` of the progression that starts at 3, and the hypothesis is about the one that starts at 1 (`demos/ProgressionStuck.lean`; `omega`'s atom is `prog (1 + 2) k`, which nothing mentions). So prove the claim for every start:

```lean
theorem prog_eq (a n : Nat) : prog a n = a + 2 * n := by
  induction n generalizing a with -- @at q1 -- @safe
  | zero =>
    rw [prog] -- @at q2 -- @safe
    omega -- @at q3 -- @safe
  | succ k ih =>
    rw [prog] -- @at q4 -- @safe
    rw [ih] -- @at q5 -- @safe
    omega -- @at q6 -- @safe
```

The odd numbers are the case `a = 1`, one rewrite away: `prog_odd` in the same file is `rw [prog_eq]` and `omega`. Pólya called this the inventor's paradox: the more ambitious statement can be the easier one to prove (*How to Solve It*, 1945). Here the claim for every start is easier than the claim for the start 1, because it is also the hypothesis, and the step needs it at the start `a + 2`.
:::

:::two-handed code name="the running-total loop"
`sumLoop` computes `sumTo` with a running total. The claim relates the loop to `sumTo`: started at any total `acc`, the loop ends at `sumTo n + acc`.

```lean
theorem sumLoop_eq (n acc : Nat) : sumLoop n acc = sumTo n + acc := by
  induction n generalizing acc with -- @at s1 -- @safe
  | zero =>
    rw [sumLoop, sumTo] -- @at s2 -- @safe
    omega -- @at s3 -- @safe
  | succ k ih =>
    rw [sumLoop] -- @at s4 -- @safe
    rw [ih] -- @at s5 -- @safe
    rw [sumTo] -- @at s6 -- @safe
    omega -- @at s7 -- @safe
```

The base case opens both definitions and leaves the arithmetic to `omega`. The step opens `sumLoop`, uses `ih` at the accumulator `acc + (k + 1)`, opens `sumTo`, and leaves a linear goal for `omega`.
:::

### The two hypotheses side by side

:::figure I22 caption="What you're looking at: the calls of sumLoop 3 0, each with a new accumulator; a hypothesis about one fixed accumulator fits none of the calls after the goal, and a hypothesis for every accumulator fits them all." misread="the theorem is false when the step is stuck"

In Lean: the stuck attempt of commit a has `ih` about `sumLoop k acc` and a goal about `sumLoop k (acc + (k + 1))`, the next call of the trace; with `generalizing acc`, `ih` covers every accumulator. `demos/LoopTraces.lean` evaluates the four calls of the figure; each returns the same total:

```lean
/-- info: [6, 6, 6, 6] -/
#guard_msgs in
#eval [sumLoop 3 0, sumLoop 2 3, sumLoop 1 5, sumLoop 0 6]
```

### The fast reverse

The same rule finds the generalization in a list program. The plain `reverse` puts each element at the end with `append`, so it walks the list again for every element. `revAcc` moves each element onto an accumulator instead, the way you reverse a stack of plates by moving them one by one onto a second stack. `examples/RevAcc.lean` defines all three (Lean's `++` is defined the way this file's `append` is):

```lean src=chapters/08-induction/examples/RevAcc.lean
/-- Join two lists: the elements of the first, then the elements of the second. -/
def append {α : Type} : List α → List α → List α
  | [], ys => ys
  | x :: rest, ys => x :: append rest ys

/-- Reverse a list: reverse the rest, then put the first element at the end. -/
def reverse {α : Type} : List α → List α
  | [] => []
  | x :: rest => append (reverse rest) [x]

/-- Reverse with an accumulator: move each element onto the front of `acc`. -/
def revAcc {α : Type} : List α → List α → List α
  | [], acc => acc
  | x :: rest, acc => revAcc rest (x :: acc)
```

Each call moves one element and changes the accumulator. `demos/LoopTraces.lean` evaluates the calls of `revAcc [1, 2, 3] []`:

| The call | moves | the accumulator becomes |
|---|---|---|
| `revAcc [1, 2, 3] []` | `1` | `[1]` |
| `revAcc [2, 3] [1]` | `2` | `[2, 1]` |
| `revAcc [3] [2, 1]` | `3` | `[3, 2, 1]` |
| `revAcc [] [3, 2, 1]` | nothing | returned |

```lean
/-- info: [[3, 2, 1], [3, 2, 1], [3, 2, 1], [3, 2, 1]] -/
#guard_msgs in
#eval [revAcc [1, 2, 3] [], revAcc [2, 3] [1], revAcc [3] [2, 1], revAcc [] [3, 2, 1]]
```

Claim: started at any accumulator, `revAcc` gives the plain reverse joined to that accumulator.

```lean
theorem revAcc_eq {α : Type} (xs acc : List α) :
    revAcc xs acc = append (reverse xs) acc := by
  induction xs generalizing acc with -- @at s1 -- @safe
  | nil => rfl -- @at s2 -- @safe
  | cons x rest ih =>
    rw [revAcc] -- @at s3 -- @safe
    rw [ih] -- @at s4 -- @safe
    rw [reverse, append_assoc] -- @at s5 -- @safe
    rfl -- @at s6 -- @safe
```

The step opens `revAcc`, uses `ih` at the accumulator `x :: acc`, opens `reverse`, and regroups with `append_assoc`. `append_assoc`, proved by induction in the same file, says that joining is associative: `append (append xs ys) zs = append xs (append ys zs)`, so the brackets of a double join do not matter. After that line the goal is:

:::state 08-induction/examples/RevAcc@s5 after

`rfl` closes it, because `append [x] acc` computes to `x :: acc`. Without `generalizing acc`, `demos/RevAccStuck.lean` stops here, with `ih` about `revAcc rest acc` and a goal about `revAcc rest (x :: acc)`:

:::state 08-induction/demos/RevAccStuck@stuck after

:::fold Write something before opening: in revAcc, which argument does the induction take apart, and which must be generalized?
`revAcc (x :: rest) acc` calls `revAcc rest (x :: acc)`. The list shrinks from `x :: rest` to `rest`: induct on it. The accumulator changes from `acc` to `x :: acc`: generalize it. The same rule finds both, and it would also tell you if a third argument changed.
:::

### By hand: revert and clear

`generalizing acc` packages moves you can make yourself. `revert acc` is the reverse of `intro acc`: it takes `acc` out of the context and puts it back into the goal under a `∀`.

:::state 08-induction/examples/RevAcc@h1 both

Then `induction xs` works on a goal that starts with `∀ acc`, so its hypothesis does too, and each case begins with `intro acc`:

```lean
theorem revAcc_eq_by_hand {α : Type} (xs acc : List α) :
    revAcc xs acc = append (reverse xs) acc := by
  revert acc -- @at h1 -- @safe
  induction xs with -- @at h2 -- @safe
  | nil =>
    intro acc -- @at h3 -- @safe
    rfl -- @at h4 -- @safe
  | cons x rest ih =>
    intro acc -- @at h5 -- @safe
    rw [revAcc, ih, reverse, append_assoc] -- @at h6 -- @safe
    rfl -- @at h7 -- @safe
```

`revert` takes along every hypothesis that mentions the variable. In `demos/ClearDependent.lean`, `h : acc = []` mentions `acc`, so after `revert acc` it is part of the goal too:

:::state 08-induction/demos/ClearDependent@r1 after

When the proof does not need a hypothesis, `clear h` removes it from the context. Lean refuses to clear a variable that something else still mentions:

```lean
/-- error: Tactic `clear` failed: variable 'h' depends on 'acc'

xs acc : List Nat
h : acc = []
⊢ revAcc xs acc = revAcc xs []
-/
#guard_msgs in
theorem clear_too_early (xs acc : List Nat) (h : acc = []) : revAcc xs acc = revAcc xs [] := by
  clear acc
  sorry
```

So the order matters. In `revAcc_of_empty`, `rw [h]` uses `h` first; then `clear h` removes it, and after that nothing mentions `acc`, so `clear acc` succeeds:

```lean
theorem revAcc_of_empty {α : Type} (xs acc : List α) (h : acc = []) :
    revAcc xs acc = reverse xs := by
  rw [h] -- @at k1 -- @safe
  clear h -- @at k2 -- @choice
  clear acc -- @at k3 -- @choice
  rw [revAcc_eq, append_nil] -- @at k4 -- @safe
```

`clear` never changes the goal; it only tidies the context. Run `./prove goals chapters/08-induction/examples/RevAcc.lean` to watch the context shrink at each `clear` line.

The badges: `revert` is SAFE, since `intro` undoes it. `clear` is a CHOICE: drop a hypothesis the proof needs, and the goal can become unprovable. In `revAcc_of_empty` it is a CHOICE that is harmless here, because `rw [h]` has already used `h`.

An `intro acc` before `induction n`, as in `demos/EarlyIntroAttempt.lean`, is SAFE too: the goal after it is as provable as before, yet the induction gets a weak hypothesis. That file states the loop with `∀ acc` after the colon and starts with `intro acc`:

:::state 08-induction/demos/EarlyIntroAttempt@e1 both

`acc` has moved from the goal into the context, so the `induction n` on the next line proves the goal for this one `acc`, and its `ih` is about `sumLoop k acc` only. SAFE promises a provable goal, not a strong hypothesis. Stuck is not unprovable: `revert acc` brings the strong version back.

### Prove more, then take the case you need

The program calls `sumLoop n 0` and `revAcc xs []`. A direct induction on either gets stuck for the reason of commit b: the step needs a different accumulator. Both follow from the general versions in one line each:

```lean
theorem sumLoop_zero (n : Nat) : sumLoop n 0 = sumTo n := by
  rw [sumLoop_eq] -- @at c1 -- @safe
  omega -- @at c2 -- @safe
```

After `rw [sumLoop_eq]`, what is left is {{goals 08-induction/examples/SumLoop@c1}}, and `omega` closes it. `revAcc_nil` is `rw [revAcc_eq, append_nil]`, where `append_nil` says that joining `[]` on the right changes nothing. If you picked "a more general claim could only be harder": under induction, the claim is also what you get to assume, so a stronger claim gives a stronger hypothesis.

:::paper
The running-total loop. Claim: for every n and every acc, sumLoop(n, acc) = sumTo(n) + acc. We prove "for every acc" by induction on n, keeping acc general. Base: sumLoop(0, acc) = acc = sumTo(0) + acc. Step: assume that for every acc, sumLoop(k, acc) = sumTo(k) + acc. Take any acc. By definition, sumLoop(k + 1, acc) = sumLoop(k, acc + (k + 1)). The assumption holds for every accumulator, so in particular for acc + (k + 1), and it gives sumTo(k) + acc + (k + 1), which is sumTo(k + 1) + acc. The assumption had to cover every accumulator, because the loop changes acc before it calls itself. With acc = 0 we get sumLoop(n, 0) = sumTo(n).
:::

:::not-proved
`revAcc_eq` relates two functions written in its own file, not Lean's library reverse and not compiled code. It trusts the definitions of `append` and `reverse`: it shows that `revAcc` agrees with them, not that they reverse a list the way you meant. It says nothing about speed or memory; whether the loop runs in constant stack space is a compiler question (tail calls), outside the statement. `sumLoop_eq` has the same limits with `sumTo`. Axioms of the fast reverse: {{fact 08-induction/examples/RevAcc axioms}}; of the running-total loop: {{fact 08-induction/examples/SumLoop axioms}}. The kernel that checked both is the trusted base.
:::

:::from-code
An accumulator loop is a `while` loop: `while n > 0 { acc += n; n -= 1 }`. Its loop invariant says that `acc + sumTo(n)` stays equal to the final answer, whatever the current values. `sumLoop_eq` is that invariant, stated for every starting state, and generalizing `acc` is writing the invariant down. Compiler proofs make the same move: the code for `a + b` runs the code for `b` on a stack that already holds the value of `a`, so the correctness lemma must hold for every stack and every code that follows.

Lean's library has this loop built in for lists, the left fold `List.foldl`: a running total over a list, like the `totalAcc` of this chapter's gate, is `List.foldl (· + ·)`, and `revAcc` is `List.foldl` with "put in front". Chapter 20 proves `for` loops correct through `foldl` with this lesson's induction, and the fold at the end of REASON proves the running total.
:::

:::from-math
This is strengthening the induction hypothesis: to prove P(n, a₀) for one fixed parameter a₀, prove "for all a, P(n, a)", whose hypothesis is strong enough to carry the step. Textbooks often do it in a single sentence, "we prove the stronger statement…". In Lean the strengthening is visible: it is the `generalizing` clause, or a `∀` in the statement. Other strengthenings change the claim itself, such as proving an exact formula where only a bound was asked for; the same paradox applies.
:::

:::deeper
**Your loop is a library fold.** `demos/LoopIsFold.lean` writes a running total over a list as a loop, `sumAcc`, and proves that it is `List.foldl (· + ·)` from any starting total. Before you read the proof, write its first line: which argument changes in the recursive call? First the library function, with its type:

```lean
/-- info: List.foldl.{u, v} {α : Type u} {β : Type v} (f : α → β → α) (init : α) : List β → α -/
#guard_msgs in
#check List.foldl
```

`f` combines the accumulator with one element, and `init` is the accumulator to start from. `xs.foldl f init` is another way to write `List.foldl f init xs`.

```lean
/-- A running total over a list: add each amount to `acc`, then go on with the rest. -/
def sumAcc : List Nat → Nat → Nat
  | [], acc => acc
  | x :: rest, acc => sumAcc rest (acc + x)
```

```lean
theorem sumAcc_foldl (xs : List Nat) (acc : Nat) : sumAcc xs acc = xs.foldl (· + ·) acc := by
  induction xs generalizing acc with -- @at f1 -- @safe
  | nil => rfl -- @at f2 -- @safe
  | cons x rest ih =>
    rw [sumAcc] -- @at f3 -- @safe
    rw [ih] -- @at f4 -- @safe
    rfl -- @at f5 -- @safe
```

The accumulator grows from `acc` to `acc + x`, so the induction generalizes it, as in `revAcc_eq`. After `rw [ih]` the goal is {{goals 08-induction/demos/LoopIsFold@f4}}, where Lean prints `(· + ·)` as the function it stands for. Its right side, `List.foldl` on `x :: rest`, computes one step to its left side, so `rfl` closes it. The same file proves `revAcc_foldl`, with `fun acc x => x :: acc` in place of `(· + ·)`. This file is read-only: `List.foldl` is not introduced in the course yet, so no exercise asks for it.
:::

## IN YOUR EDITOR

Open `chapters/08-induction/examples/SumLoop.lean` and put the cursor at the end of the `rw [sumLoop]` line in the `succ` case of `sumLoop_eq` (line {{fact 08-induction/examples/SumLoop#s4 line}}). The Infoview shows:

:::state 08-induction/examples/SumLoop@s4 after

The goal now mentions the accumulator `acc + (k + 1)`, and `ih` starts with `∀`. Compare with `demos/LoopStuck.lean`, the same proof without `generalizing acc`, where `ih` has no `∀`. Then check this lesson's exercises from the repository root:

```sh
./prove check 08-04
```

To check the worked file on its own, run `./prove check chapters/08-induction/examples/SumLoop.lean`. You should see:

:::expected 08-induction/examples/SumLoop

## PRACTICE

**Warm-up** (`08-04-ex1`): the fast reverse keeps every element. The induction already generalizes `acc` and the base case is done; write the step. In the browser: {{live 08-induction/exercises/04-ex1-length-of-the-fast-reverse/RevAccLength}}

**Core, code** (`08-04-ex2`): stream two chunks of a list through the fast reverse. The file holds `revAcc_eq`, proved in full, as the model to adapt. In the browser: {{live 08-induction/exercises/04-ex2-reverse-two-chunks/RevAccAppend}}

**Core, math** (`08-04-ex2m`): two counters that climb together, from any starting pair and from zero. The file holds `prog_eq`, proved in full. In the browser: {{live 08-induction/exercises/04-ex2m-two-counters/TwoCounters}}

Do either Core variant; both count.

**Read the proof state** (`08-04-st`, off the clock): a teammate wrote the claim with `∀ acc` after the colon, took the accumulator first, and got stuck. Name the line that made the hypothesis weak, say whether the claim is true, then prove it.

:::exercises

## EXPLAIN IT

Open `chapters/08-induction/NOTES.md` (run `./prove notes 08` first if it does not exist yet) and answer the three prompts under 08-04, about the Core exercise you did (`08-04-ex2` or `08-04-ex2m`).

Compare your answers with "08-04 check your explanation" in `chapters/08-induction/HINTS.md`.

## YOUR THEOREM

This is milestone 4 of your own theorem. You wrote its quantified statement in {{lesson 06-05}} and checked the order of its quantifiers. Now decide what induction it needs, or why it needs none.

If you have no `my-proofs/` folder yet, run `./prove my-proofs init`. Open `my-proofs/MILESTONES.md` and, under "4 · 08-04: its induction", answer:

1. Which recursive definitions does your statement mention? A definition is recursive when it calls itself, as `sumLoop` and `revAcc` do. Library functions count: the length of a list is recursive.
2. If it mentions none, say why no induction is needed: the claim may follow by rewriting with definitions and `omega`, from a lemma, or from finitely many closed cases that `decide` settles.
3. Otherwise, which variable does the recursion take apart? That is the one you induct on. Write the case names its type gives you: `zero` and `succ` for `Nat`, `nil` and `cons` for a list.
4. Which other arguments change in the recursive call? Generalize those. Write the `induction … generalizing …` line you would start with.

Then try it. Under your statement in `my-proofs/MyProofs.lean`, start the proof with that line and `sorry` in each case, and run `./prove check my-proofs/MyProofs.lean`. In the editor, put the cursor in each case and read the hypothesis next to the goal. Does each hypothesis talk about the value its goal needs? If a step is stuck, write down which term the goal needs and which one the hypothesis offers. That gap names a lemma or a generalization you are missing; chapter 11 comes back to it, and in the capstone, milestone 8 (`capstones/your-theorem/`), that lemma becomes a node of your blueprint. This milestone is self-checked: no grader reads it. Keep your own work in a private repository.

## CARDS

```card
id: 08-04-a
q: Your induction step is stuck: the hypothesis mentions `acc`, the goal needs the claim at `x :: acc`. What do you change?
a: Generalize `acc` before the induction: `induction xs generalizing acc`, or `revert acc` first. The claim is probably true; the hypothesis was about one fixed accumulator.
```

```card
id: 08-04-b
q: For the stuck step of `sumLoop_eq` (`demos/LoopStuck.lean`), Lean prints "omega could not prove the goal: a possible counterexample may satisfy the constraints", with `d := ↑(sumLoop k (acc + (k + 1)))` among the atoms. An assistant summarises: "omega found a counterexample, so sumLoop_eq is false." Is the summary accurate?
a: No. `omega` lists values for atoms, treating `sumLoop k (acc + (k + 1))` as an unknown number; that is not an `n` and `acc` where the claim fails. The theorem holds and is proved with `induction n generalizing acc` (`examples/SumLoop.lean`).
```
