---
id: 09-03
title: Termination
minutes: 40
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [split]
constructs: [termination_by, decreasing_by, Nat.mod_lt]
requires: []
lens: both
lab: proof-theater
lab_model: 09-recursion-and-specs/examples/StepByEquation
figures: [I23, I908]
recall: [08-01-a, 07-01-a, 07-02-a]
skills: [abstraction, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: the induction hypothesis as the recursive call on a smaller number ({{lesson 08-01}}), why `rfl` computes `n + 0` but not `0 + n` ({{lesson 07-01}}), and what `rw [h]` does ({{lesson 07-02}}). All three return today. A recursive call must be on something smaller; `rfl` works only when Lean can compute; and `rw` with a definition's equation is how a proof steps through a function that Lean will not compute.

## COMMIT

In chapter 02 every recursive function called itself on a piece of its argument: the tail of a list, or `n` inside `n + 1`. Lean accepted each one without asking anything. Euclid's algorithm computes the greatest common divisor of `a` and `b` by replacing the pair `(a, b)` with `(b, a % b)` until `b` is 0. The symbol `%` is read "mod": `a % b` is the remainder when `a` is divided by `b`.

```lean
def euclid (a b : Nat) : Nat :=
  if b = 0 then a else euclid b (a % b)
```

```commit
id: a
kind: choice
prompt: The remainder `a % b` is smaller than `b` whenever `b` is not 0, so the second argument shrinks at every call and the walk ends. `euclid` is written with nothing else. Does Lean accept it?
choice: y | No: Lean asks for more than the code shows. | correct
choice: x | Yes: the decrease is plain to see, and Lean sees it too. | misc=M41
choice: z | No: Lean refuses every recursion that is not on a list tail or on a number minus one. | misc=only-structural
feedback: x | Lean does not accept a definition because a reader can see that it ends. It accepts structural recursion, where every call is on a piece of an argument, and otherwise it wants a proof that some number shrinks at every call. Its built-in prover of such facts fails on `a % b < b`.
feedback: y | Right. No call is on a piece of an argument: `b` is not a piece of `a`, and `a % b` is not a piece of `b`, so the recursion is not structural. Lean then looks for a number that shrinks at every call and tries to prove that it does. Its prover cannot do it for `a % b < b`; the reveal shows the attempt.
feedback: z | Lean accepts more than that. A function whose arguments do not get smaller in pieces is accepted once Lean has a number that shrinks at every call and a proof that it shrinks. Often Lean finds both itself; REASON shows one it found.
```

Lean accepts some functions that do not recurse on pieces. Here is Ackermann's function, from `demos/AckermannTotal.lean`. Lean accepts it, with no help:

```lean
def ack : Nat → Nat → Nat
  | 0, n => n + 1
  | m + 1, 0 => ack m 1
  | m + 1, n + 1 => ack m (ack (m + 1) n)
```

The other function in the next question is `gcdSub`, the gcd by repeated subtraction. Lean accepts it too; its last two lines tell Lean why it ends, and REASON explains them:

```lean src=chapters/09-recursion-and-specs/demos/WfIrreducible.lean
/-- Subtract the smaller number from the larger until one of them is 0. -/
def gcdSub (a b : Nat) : Nat :=
  if a = 0 then b
  else if b = 0 then a
  else if a < b then gcdSub a (b - a)
  else gcdSub (a - b) b
termination_by a + b
decreasing_by all_goals omega
```

A *total* function is one that returns a value for every input, and a plain `def` that Lean accepts is total.

```commit
id: b
kind: choice
prompt: Lean accepted both `ack` and `gcdSub`, so both are total. Which statement is true?
choice: z | `#guard gcdSub 12 18 == 6` passes. | correct
choice: x | `example : gcdSub 12 18 = 6 := by decide` succeeds, and so does `rfl`, since Lean accepted the definition. | misc=M93
choice: y | `#eval ack 4 2` is safe to run, since every call is known to end. | misc=M78
choice: v | `#guard gcdSub 12 18 == 6` is refused: Lean cannot run a definition that needed a measure. | misc=compiled-vs-logic
feedback: x | Accepted is not the same as computable inside a proof. `decide` and `rfl` evaluate inside Lean's logic, and there a definition like `gcdSub` is irreducible by default: they do not unfold it. The reveal shows `decide` stuck at `gcdSub 12 18`, and REASON shows `rfl`'s message.
feedback: z | Right. `#guard` runs the compiled program, which computes `gcdSub` like any other function. A proof does not run it by default; it uses the equation Lean proved for `gcdSub`, and the lab steps through such a proof.
feedback: y | "Every call ends" says nothing about when. `ack 4 2` is a number with about twenty thousand digits, and reaching it takes far more calls than any computer can make, so the run would not finish. REASON counts the calls for smaller inputs.
feedback: v | The compiler turns `gcdSub` into a program like any other, measure or not, and `#guard` runs that program. What stays closed by default is the definition inside proofs, where `rfl` and `decide` work.
```

## LAB

:::lab proof-theater model=09-recursion-and-specs/examples/StepByEquation caption="What you're looking at: a proof that Euclid's algorithm returns 3 on 21 and 15, one call at a time. Each rw opens one call; each show names the next call."
Step to the first `rw [euclid]` and read the goal after it: where did the `if` come from? Then step through `show` and say what happened to the `if`. Before each `rw`, predict the next call's two arguments.
:::

:::reveal a
Lean refuses. This is `./prove check` on `demos/EuclidRefused.lean`, in the Lean version this course uses:

{{output 09-recursion-and-specs/demos/EuclidRefused}}

Lean tried two things. First structural recursion on `a`, then on `b`: neither works, because `euclid b (a % b)` is not a call on a piece of either. Then it tried the arguments themselves as measures, `a` and `b`, and could not prove that either one shrinks at the call. REASON reads the table.
:::

:::misconception M41 src=chapters/09-recursion-and-specs/demos/EuclidRefused.lean
A function that you can see ends is not yet accepted. Lean accepts structural recursion as written. For anything else it needs a number that shrinks at every call and a proof that it shrinks, and the proof is often yours to give.
:::

:::reveal b
`#guard` passes, as it did when chapter 01 tested `gcdSub`, and `decide` is stuck. Both lines are in `demos/WfIrreducible.lean`, and the error is pinned there under `#guard_msgs`:

```lean src=chapters/09-recursion-and-specs/demos/WfIrreducible.lean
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

"Reduction got stuck at `(gcdSub 12 18).beq 6`": `decide` could not open `gcdSub` to compute it. The lab's proof shows the way that works: one call at a time, through the equation.

And `ack 4 2` is far out of reach. Even `ack 3 3`, whose value is small, takes {{fact 09-recursion-and-specs/demos/AckermannTotal#calls33 eval}} calls (`ackCalls` in the same demo counts them), and REASON shows how fast that count grows.
:::

:::misconception M93 src=chapters/09-recursion-and-specs/demos/WfIrreducible.lean
A definition Lean accepted is not therefore computed by `rfl` and `decide`. When Lean needed a measure to accept it, the definition stays closed inside proofs by default. Test it with `#guard`; prove things about it with its equation.
:::

:::misconception M78 src=chapters/09-recursion-and-specs/demos/AckermannTotal.lean
A total function is not a fast function. Lean's acceptance says that every call ends, and nothing about how many calls that takes.
:::

## REASON

If you picked "the decrease is plain to see", you expected Lean to accept what you can see. Lean accepts what it can prove. This lesson is about the proof it wants, and about what you get once it has one.

### Two ways to be accepted

The first way is the one from {{lesson 02-03}} (or {{lesson 02-00}} on the fast lane): **structural recursion**, where every recursive call is on a piece of an argument, such as the tail of a list or `n` inside `n + 1`. Pieces of pieces run out, so the calls stop, and Lean accepts such a definition without asking anything.

The second way is a **measure**: a value computed from the arguments that gets smaller at every recursive call, in an order where nothing gets smaller forever (a *well-founded* order), most often a natural number. This is **well-founded recursion**. Lean tries it when the first way fails, and the message of commit a shows both attempts. Read it from the top:

- "Cannot use parameter a" (and `b`): the call `euclid b (a % b)` is not on a piece of either argument.
- "Could not find a decreasing measure": Lean tried each argument as a measure. The table has a row per recursive call, labelled by the line and columns of the call in the file, and a column per candidate; `?` means every proof Lean tried failed. The `b` column should work, but Lean's own prover cannot show `a % b < b`.

So nothing is wrong with Euclid. The decrease is true; Lean needs to be handed its proof.

### When nobody has a proof

The chapter began with the Collatz walk: halve an even number, send an odd `n` to `3 * n + 1`. Lean refused it. Read its message from the top, as for Euclid:

{{output 09-recursion-and-specs/demos/CollatzRefused}}

- "failed to infer structural recursion": `collatz (n / 2)` is not a call on a piece of `n`.
- "failed to prove termination": Lean then took `n` as the measure. It proved `n / 2 < n` on its own, so that call is not listed; for the odd branch it printed the goal it could not prove, with the branch's hypotheses (`n ≤ 1` and `n % 2 = 0` are both false). The "possible solutions" follow every such failure; they are generic.
- That goal, `3 * n + 1 < n`, is false for every odd `n` above 1, so the measure `n` cannot work. Whether any measure works is the same question as whether every walk reaches `1`: every start anyone has tried does, and nobody has proved that all do.

:::math src=https://doi.org/10.2307/2322189
Whether the walk reaches 1 from every positive start is the open 3x + 1 problem. J. C. Lagarias, "The 3x + 1 problem and its generalizations", *American Mathematical Monthly* 92 (1985).
:::

No cleverer checker would succeed: Lean asks for a proof that nobody has. {{lesson 09-04}} runs such functions anyway.

### A measure, named and proved

:::familiar math
Why does a shrinking natural number force the calls to stop? Below 0 there is nothing, so an endless chain of calls would need an endless chain of ever smaller natural numbers, and none exists. The well-founded recursion theorem then gives the definition's equation exactly one solution, one function. Not every equation has one: in {{lesson 09-04}}, `spin`'s has none and `findFrom`'s has many.
:::

:::figure I23 caption="What you're looking at: the calls of euclid 21 15, each with a smaller measure b, down to b = 0. Below, a measure that is an expression, and a candidate measure that grows at a Collatz call." misread="the measure must be the argument itself"

:::math src=https://lean-lang.org/doc/reference/4.36.0/Definitions/Recursive-Definitions/#well-founded-recursion
An order is *well-founded* when every chain of steps down it is finite; `<` on ℕ is the standard example (the well-ordering of ℕ). The reference manual, "Well-founded recursion", shows how Lean builds a definition from such an order.
:::

You name the measure with `termination_by` after the definition, and often Lean finds one by itself. `sumFrom i n` adds `i`, `i + 1`, … up to `n - 1`: `i` grows, `n` stays, and Lean accepts it anyway. `termination_by?` asks which measure it used (`demos/MeasureFound.lean`):

```lean src=chapters/09-recursion-and-specs/demos/MeasureFound.lean
/--
info: Try this:
  [apply] termination_by n - i
-/
#guard_msgs in
def sumFrom (i n : Nat) : Nat :=
  if i < n then i + sumFrom (i + 1) n else 0
termination_by?
```

The measure is `n - i`, the steps left: an expression of the arguments, not an argument. For Euclid, naming the measure is not enough. `demos/EuclidMeasure.lean` pins what Lean says to `termination_by b`:

```lean src=chapters/09-recursion-and-specs/demos/EuclidMeasure.lean
/--
error: failed to prove termination, possible solutions:
  - Use `have`-expressions to prove the remaining goals
  - Use `termination_by` to specify a different well-founded relation
  - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
a b : Nat
h✝ : ¬b = 0
⊢ a % b < b
-/
#guard_msgs in
def euclidMeasureOnly (a b : Nat) : Nat :=
  if b = 0 then a else euclidMeasureOnly b (a % b)
termination_by b
```

Read the goal: the measure at the call, `a % b`, must be smaller than the measure before it, `b`. The hypothesis says the call sits in the `else` branch, where `b = 0` is false. Its dagger `✝` reads "inaccessible": Lean made the name up, and you cannot type it, but `assumption` can find it.

`decreasing_by` is where you give the proof. This course states the decrease as a lemma, whose statement is the goal Lean printed, and hands the lemma to `decreasing_by`:

```lean
/-- The remainder is smaller than the divisor, when the divisor is not 0. -/
theorem rem_lt (a b : Nat) (h : ¬b = 0) : a % b < b :=
  Nat.mod_lt a (by omega)

/-- Euclid's algorithm, with the measure `b` and the proof that it shrinks. -/
def euclid (a b : Nat) : Nat :=
  if b = 0 then a else euclid b (a % b)
termination_by b
decreasing_by exact rem_lt a b (by assumption)
```

`(by assumption)` finds the inaccessible `h✝ : ¬b = 0` and passes it as `h`. The lemma itself rests on a library fact about remainders, {{name Nat.mod_lt}}. Its `#check` card, from `demos/PrintSpecs.lean`:

```lean src=chapters/09-recursion-and-specs/demos/PrintSpecs.lean
/-- info: Nat.mod_lt (x : Nat) {y : Nat} (hy : 0 < y) : x % y < y -/
#guard_msgs in
#check Nat.mod_lt
```

Read it as: for any `x`, and any `y` above 0, `x % y` is less than `y`. `omega` turns `¬b = 0` into `0 < b`.

:::fold Write something before opening: why does `euclid` need a hypothesis to shrink, and where in the definition does it come from?
`a % b < b` is false when `b` is 0, since no natural number is below 0. The decrease holds only on the branch where the call happens, the `else` of `if b = 0`. Lean records the branch condition as `h✝`, and the lemma takes it as `h`. A measure has to shrink only at the calls, under the conditions that lead to them.
:::

:::fold Write something before opening: `gcdSub`, from commit b, ends with `termination_by a + b` and `decreasing_by all_goals omega`. How many goals does `decreasing_by` face, and why the measure `a + b`?
Two: Lean prints one decrease goal per recursive call, and `gcdSub` has two. `all_goals omega` runs `omega` on each of them. The call `gcdSub a (b - a)` makes `b` smaller and leaves `a`; the call `gcdSub (a - b) b` does the opposite. So neither `a` alone nor `b` alone shrinks at both calls, but their sum does.
:::


### Same shape, two worlds

Both examples have three parts: a measure, a lemma that it shrinks under the branch condition, and a `decreasing_by` that applies the lemma.

:::two-handed code name="the counting loop"
`sumFrom` with its measure written out, from `examples/CountingLoop.lean`. The counter moves up, and the steps left, `n - i`, go down:

```lean
theorem steps_left_shrink (i n : Nat) (h : i < n) : n - (i + 1) < n - i := by
  omega -- @at d1

/-- `sumFrom i n` is `i + (i + 1) + … + (n - 1)`, or 0 when `i` is at least `n`. -/
def sumFrom (i n : Nat) : Nat :=
  if i < n then i + sumFrom (i + 1) n else 0
termination_by n - i
decreasing_by exact steps_left_shrink i n (by assumption) -- @at dec
```

The branch condition is `i < n`, the lemma's `h`. `omega` proves the lemma: it is linear arithmetic over the natural numbers, where `-` stops at 0.
:::

:::two-handed math name="every other number"
Add every other number from `n` down: `n + (n - 2) + (n - 4) + …`, ending at `1` or `0`. From `examples/EveryOther.lean`; the call is on `n - 2`, and the measure is `n` itself:

```lean
/-- Two less is less, when there are at least two to take away. -/
theorem minus_two_lt (n : Nat) (h : ¬n < 2) : n - 2 < n := by
  omega -- @at d1

/-- `everyOther n` is `n + (n - 2) + (n - 4) + …`, down to `1` or `0`. -/
def everyOther (n : Nat) : Nat :=
  if n < 2 then n else n + everyOther (n - 2)
termination_by n
decreasing_by exact minus_two_lt n (by assumption) -- @at dec
```

The branch condition is `¬n < 2`, the lemma's `h`: without it, `0 - 2` is `0`, which is not smaller than `0`. `everyOther 9` is {{fact 09-recursion-and-specs/examples/EveryOther#odd9 eval}}, the sum of the first five odd numbers, a square, as every sum of the first `k` odd numbers is.
:::

For the counting loop, here is the goal Lean hands to `decreasing_by`, generated from the file. Compare it with the statement of `steps_left_shrink`:

:::state 09-recursion-and-specs/examples/CountingLoop@dec before

They are the same, hypothesis and all. That is the recipe for any decrease: write `termination_by`, read the goal Lean prints, state it as a lemma, prove the lemma, and apply it in `decreasing_by`.

:::paper
Claim: if i < n, then n − (i + 1) < n − i. Since i < n, the difference n − i is at least 1, and n − i = (n − (i + 1)) + 1, so n − (i + 1) is one less than n − i. The hypothesis is needed: when i ≥ n, both differences are 0, since subtraction of natural numbers stops at 0.
:::

### Accepted is not fast

Lean accepts `ack` with no help. Its measure is the pair `(m, n)` of its arguments in dictionary order: a pair is smaller when its first number is smaller, or the first is equal and the second smaller. Every call lowers the pair, and nothing falls forever in this order (a fold below says why). How long it takes is another matter. `ackCalls` in `demos/AckermannTotal.lean` counts the calls:

| Call | Calls made |
|---|---|
| `ack 2 3` | {{fact 09-recursion-and-specs/demos/AckermannTotal#calls23 eval}} |
| `ack 3 3` | {{fact 09-recursion-and-specs/demos/AckermannTotal#calls33 eval}} |
| `ack 3 8` | {{fact 09-recursion-and-specs/demos/AckermannTotal#calls38 eval}} |

:::deeper
Why does nothing fall forever in dictionary order? Think of rows `m` with places `n`. Within a row, `n` falls only finitely often before you must drop a row; a drop may send `n` as high as it likes, but only finitely many rows lie below. So every chain of ever smaller pairs ends.
:::

:::math src=https://doi.org/10.1090/S0002-9904-1948-09121-2
In this form, `ack 3 n` is 2^(n + 3) − 3 and `ack 4 n` is a tower of n + 3 twos, minus 3, so `ack 4 2` is 2^65536 − 3, about twenty thousand decimal digits long. R. M. Robinson, "Recursion and double recursion", *Bull. AMS* 54 (1948), after W. Ackermann (1928) and R. Péter (1935).
:::

### Accepted is not computed by `rfl`

Commit b showed `decide` stuck on `gcdSub 12 18 = 6`, and `rfl` fails the same way. A definition by well-founded recursion is **irreducible by default**: tactics such as `rfl` and `decide` do not unfold it, even on inputs such as `12` and `18`.

:::deeper
Read, do not write: `decide +kernel` hands the question to the kernel, which does unfold such a definition (the elaborator and the kernel are two different checkers, {{lesson 00-04}}); it arrives in 23-05, and the graded items of this chapter refuse it.
:::

:::lean src=chapters/09-recursion-and-specs/demos/WfIrreducible.lean
`decide` is stuck on `gcdSub 12 18 = 6`, while `#guard gcdSub 12 18 == 6` passes. The reference manual, "Controlling Reduction": definitions that use well-founded recursion are irreducible by default (https://lean-lang.org/doc/reference/4.36.0/Definitions/Recursive-Definitions/#reducibility).
:::

Here is the test written as a theorem, `demos/WfRfl.lean`:

```lean
theorem gcdSub_12_18 : gcdSub 12 18 = 6 := rfl
```

:::read-the-error 09-recursion-and-specs/demos/WfRfl
- Lean underlines `rfl`, on line {{fact 09-recursion-and-specs/demos/WfRfl first_error_line}} of the file. The `#guard` line before it passed.
- "has type `?m = ?m`" is what `rfl` offers, a proof that something equals itself; "is expected to have type" names the goal.
- The real cause: to match `gcdSub 12 18` with `6`, Lean would have to unfold `gcdSub`, and by default it does not unfold a definition by well-founded recursion. The statement is true; `rfl` cannot see it.
- The fix: test the program with `#guard`, which runs the compiled code; prove the fact through the equation, as in the lab.
:::

Figure I908 sets the chapter's five kinds of recursive definition side by side: every one runs, and what a proof can do with each differs. {{lesson 09-04}} fills in the last three rows.

:::figure I908 caption="What you're looking at: five kinds of recursive definition. Each runs under #eval; the prove lane says whether rfl computes it, whether rw has an equation, and what the logic sees. The dimmed rows come next lesson." misread="a definition Lean accepts can always be computed inside a proof"

The equation is a theorem Lean proves for every definition: the call equals the body. `demos/WfIrreducible.lean` prints it for `gcdSub`:

```lean src=chapters/09-recursion-and-specs/demos/WfIrreducible.lean
/--
info: gcdSub.eq_1 : ∀ (a b : Nat),
  gcdSub a b = if a = 0 then b else if b = 0 then a else if a < b then gcdSub a (b - a) else gcdSub (a - b) b
-/
#guard_msgs in
#check @gcdSub.eq_1
```

`rw [gcdSub]` rewrites with this equation, replacing one call by the body. The lab did that for `euclid`, then used `show` to name the next call:

:::state 09-recursion-and-specs/examples/StepByEquation@q1 after

`show euclid 15 6 = 3` is accepted because everything except `euclid` still computes: the test `15 = 0` and the remainder `21 % 15`. If you want `rfl` and `decide` to compute a function by default, structural recursion is the reliable route; {{lesson 09-04}} gets it with a fuel argument.

### Past the `if`: `split`

A statement about every input needs a way past the `if` in the body. The tactic {{tactic split}} takes a goal that contains `if c then x else y` and makes two goals: case `isTrue`, with the hypothesis `c` and `x` in place of the `if`, and case `isFalse`, with `¬c` and `y`. (If you did {{lesson 09-01}}, this is the same `split`.) From `examples/EuclidSteps.lean`:

```lean
theorem euclid_zero (a : Nat) : euclid a 0 = a := by
  rw [euclid] -- @at z1
  split -- @at z2
  · rfl -- @at z3
  · contradiction -- @at z4
```

:::state 09-recursion-and-specs/examples/EuclidSteps@z2 after

In case `isTrue` the goal is `a = a`, closed by `rfl`. Case `isFalse` holds the false hypothesis `¬0 = 0`, and `contradiction` closes it. The Core exercise uses the same moves on the counting loop and on `gcdSub`.

:::not-proved
`euclid_zero` and `rem_lt` are facts about the functions in their file. A termination proof says that every call ends: not after how many calls or how long, and nothing about memory or stack depth when the compiled program runs. Nothing here says that `euclid` returns a greatest common divisor; that is a separate theorem. `#guard` lines check the inputs they name, and nothing else. Axioms of `euclid_zero`'s file: {{fact 09-recursion-and-specs/examples/EuclidSteps axioms}}, Lean's standard axioms. The kernel is the trusted base.
:::

:::deeper
Where do those axioms come from? `demos/EuclidAxioms.lean` traces them: `propext` and `Quot.sound` come from `omega` in `rem_lt`. A copy of `euclid` whose decrease proof uses no `omega` depends on no axiom; its equation, which `rw` uses, brings `Quot.sound`.
:::

:::from-code
A termination check is a compile-time check, not a timeout. A timeout stops one run that takes too long; a termination proof covers every run, before any runs. They answer different questions: Ackermann's function passes the check and still outlasts any timeout you would set, and the Collatz walk has passed every test anyone has run while no measure for it is known. The decrease lemma is a loop variant, the number you would name in a code review to argue that a `while` loop ends.
:::

:::from-math
A measure is the usual way to show that a recursive definition is well defined: map each call to a smaller element of a well-founded order. Lean's `termination_by` allows any well-founded order, such as the dictionary order on pairs that makes `ack` end; induction along such an order is Noetherian induction. For Euclid's algorithm, Lamé's theorem bounds the number of steps, with consecutive Fibonacci numbers as the worst case (Knuth, *The Art of Computer Programming*, vol. 2, §4.5.3). That is a statement about speed, which `termination_by` never makes.
:::

## IN YOUR EDITOR

Open `chapters/09-recursion-and-specs/examples/StepByEquation.lean` and put the cursor at the end of the second `rw [euclid]` line (line {{fact 09-recursion-and-specs/examples/StepByEquation#q3 line}}). Before you look, say which `if` the Infoview will show, with which two numbers in its test and its call. Then compare:

:::state 09-recursion-and-specs/examples/StepByEquation@q3 after

Now try what does not work: below the theorem, add `example : euclid 21 15 = 3 := by decide`, read Lean's message, and delete the line again.

:::fold Write something before opening: what will Lean say to `decide` on `euclid 21 15 = 3`?
`demos/EuclidMeasure.lean` pins it:

```lean src=chapters/09-recursion-and-specs/demos/EuclidMeasure.lean
/--
error: Tactic `decide` failed to reduce
  @decide (euclid 21 15 = 3) (instDecidableEqNat (euclid 21 15) 3)
to `true` or `false`.

After unfolding the instances `instDecidableEqNat` and `Nat.decEq`, reduction got stuck at
  (euclid 21 15).beq 3
-/
#guard_msgs in
example : euclid 21 15 = 3 := by decide
```

The same message as for `gcdSub` in commit b: `decide` could not open `euclid`, which is irreducible by default.
:::

Then run this lesson's checks from the repository root:

```sh
./prove check 09-03
```

Each exercise reports "starter state" until you fill its GAPs. The worked file itself checks clean:

:::expected 09-recursion-and-specs/examples/StepByEquation

## PRACTICE

The Warm-up has two loops, each with a supplied measure and a `decreasing_by` that calls a lemma; you prove the two lemmas. The Core gives you a complete model and a changed function. In the code variant, a loop whose counter skips ahead; in the math variant, the gcd by subtraction, with facts proved through its equation. The read-the-state item has you read the goal Lean prints for Euclid's algorithm, then predict it for a version with the arguments swapped.

- Warm-up `09-03-ex1` in the browser: {{live 09-recursion-and-specs/exercises/03-ex1-measures-that-shrink/Shrinking}}
- Core `09-03-ex2` in the browser: {{live 09-recursion-and-specs/exercises/03-ex2-a-loop-that-skips/StepLoop}}
- Core `09-03-ex2m` in the browser: {{live 09-recursion-and-specs/exercises/03-ex2m-subtraction-gcd/GcdSubFacts}}

Do either Core variant; both count.

:::exercises

## EXPLAIN IT

Open `chapters/09-recursion-and-specs/NOTES.md` (run `./prove notes 09` first if it does not exist yet) and answer the three prompts under 09-03, about the Core exercise you did (`09-03-ex2` or `09-03-ex2m`).

Compare your answers with "09-03 check your explanation" in `chapters/09-recursion-and-specs/HINTS.md`.

## CARDS

```card
id: 09-03-a
q: What must a measure do at every recursive call, and what does Lean give you to prove it?
a: It must be a value computed from the arguments, in a well-founded order (most often a natural number), that is smaller at the call than before it. Lean prints the decrease as a goal, with the condition of the branch that makes the call as a hypothesis (for Euclid, `¬b = 0`); `decreasing_by` proves it, here with a lemma of the same statement.
```

```card
id: 09-03-b
q: Why does `decide` fail on `gcdSub 12 18 = 6` while `#guard gcdSub 12 18 == 6` passes?
a: `gcdSub` is defined by well-founded recursion, so it is irreducible by default: `rfl` and `decide` do not unfold it, and `decide` gets stuck. `#guard` runs the compiled program, which computes it. A proof goes through the equation `gcdSub.eq_1`, one `rw` per call.
```
