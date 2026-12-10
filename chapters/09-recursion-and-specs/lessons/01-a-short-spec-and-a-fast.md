---
id: 09-01
title: A short spec and a fast implementation
minutes: 40
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [split]
constructs: [Nat.gcd, Nat.gcd_dvd_left, Nat.gcd_dvd_right, Nat.dvd_gcd, Nat.dvd_zero, Nat.dvd_mod_iff]
requires: []
lens: both
lab: proof-theater
lab_model: 09-recursion-and-specs/examples/FibTwoWays
figures: [I906, I907, I24]
recall: [08-04-a, 07-05-a, 02-03-b|02-00-a]
skills: [intent, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back before you start: one from {{lesson 08-04}} on an induction whose hypothesis was about the wrong accumulator, one from {{lesson 07-05}} on what `omega` does with a term it does not understand, and one from {{lesson 02-03}} (or {{lesson 02-00}} on the fast lane) on why a recursive function stops. This lesson uses all three.

## COMMIT

The Fibonacci numbers start `0, 1`, and each later one is the sum of the two before it. Read off that sentence, the definition is short:

```lean
def fib : Nat → Nat
  | 0 => 0
  | 1 => 1
  | n + 2 => fib n + fib (n + 1)
```

```commit
id: a
kind: number
prompt: To compute `fib (n + 2)`, `fib` calls `fib n` and `fib (n + 1)`, and each of those calls does the same, down to `fib 0` and `fib 1`. Counting the first call, how many calls of `fib` does computing `fib 25` make in total?
answer: {{fact 09-recursion-and-specs/examples/FibTwoWays#calls25 eval}}
band: exact | Right. Every call above `fib 1` makes two more, so the calls form a tree, and the tree grows as fast as the numbers `fib` computes. Figure I906 in REASON draws the tree for `fib 5`.
band: close | Close: you saw that the calls branch. The reveal has the exact count, and figure I906 in REASON draws the tree for `fib 5`.
band: low | Too few. If you said about 25, you counted one call per number from 25 down to 0, the way a loop runs; `fib` makes two calls at each level, and both of them branch again. If you said about `fib 25`, {{fact 09-recursion-and-specs/examples/FibTwoWays#fib25 eval}}, you tied the count to the value, the right instinct, but the tree has about twice as many calls as `fib 26`, the next Fibonacci number. Figure I906 in REASON draws the tree for `fib 5`. | misc=calls-too-few
band: high | Too many. If you said about 2 to the power 25, you let every call branch twice all the way down. `fib n` reaches the bottom sooner than `fib (n + 1)`, so the tree is lopsided and smaller than a full binary tree; figure I906 in REASON shows the short side. | misc=calls-overshoot
band: other | The right scale, outside 10 %. If you said about `fib 26`, {{fact 09-recursion-and-specs/examples/FibTwoWays#fib26 eval}}, you tied the count to the value, the right instinct; the tree has about twice that many calls. If you said more than the answer but less than twice it, you let a few too many calls branch. The reveal has the exact relation. | misc=calls-about-fib
```

The second prediction is about a different pair of functions. `countIf p xs` counts the elements of the list `xs` that pass a test `p`; `countLoop` counts the same with a running count `acc`, an accumulator ({{lesson 08-04}}). After induction on `xs` and a rewrite with both definitions and the induction hypothesis `ih`, the proof that they agree reaches this goal:

:::state 09-recursion-and-specs/examples/CountTwoWays@c3 after

```commit
id: b
kind: choice
prompt: The test `p x` gives a `Bool`, `true` or `false`; inside an `if`, Lean shows it as the statement `p x = true`. Does `omega` close this goal?
choice: y | No: to `omega`, each `if` is an unknown number. | correct
choice: x | Yes: apart from the `if`s it is sums and one equation, which is `omega`'s territory. | misc=omega-sees-if
choice: z | Not directly; `simp` first, and then `omega` closes it. | misc=simp-splits-if
feedback: x | `omega` handles sums and equations of natural numbers, but an `if` is not arithmetic. Like `x * y` in {{lesson 07-05}}, it becomes an atom, a letter `omega` knows nothing about. Nothing then ties the two `if`s together, although both test `p x`.
feedback: y | Right. The goal is true, but `omega` cannot see why: the two `if`s become two unrelated unknowns. REASON shows its message, and the tactic that takes an `if` apart.
feedback: z | `simp` makes no progress on this goal: it does not take apart an `if` whose test it cannot decide. `demos/SimpLeavesIf.lean` pins Lean's answer. The tactic for the job is `split`, in REASON.
```

## LAB

The lab proves a fact about `fibLoop`, a loop that computes Fibonacci numbers fast. It holds two neighbouring Fibonacci numbers `a` and `b`, and each step moves one place along: the pair `(a, b)` becomes `(b, a + b)`. Its first argument, `k`, counts the steps left.

```lean
def fibLoop : Nat → Nat → Nat → Nat
  | 0, a, _ => a
  | k + 1, a, b => fibLoop k b (a + b)
```

The fact is `fibLoop_eq`: started at `fib n` and `fib (n + 1)` with `k` steps to go, the loop returns `fib (n + k)`. A fact like this, true at the start and kept true by every step, is the loop's **invariant**.

:::figure I907 caption="What you're looking at: the loop's window (a, b) on two neighbouring Fibonacci numbers, at the start, after one step, and after k steps, when it returns a." misread="the invariant holds only at the start position 0"

:::lab proof-theater model=09-recursion-and-specs/examples/FibTwoWays caption="What you're looking at: fibLoop_eq, the loop's invariant, proved one tactic at a time, then fibFast_eq, which uses it. Lean's goals at each step. Step with Next and Previous, or the arrow keys."
Before the `induction` line, say how many goals you expect after it. In the second case, read the hypothesis: what does it say, and why does it start with `∀ (n : Nat)`? Then step on to `rw [h2, ih (n + 1)]` and say why `ih` is used at `n + 1`.
:::

:::reveal a
The file counts the calls with a function of its own, `fibCalls`, that follows the same recursion as `fib` and adds one per call. For `fib 25`:

- `fibCalls 25` is {{fact 09-recursion-and-specs/examples/FibTwoWays#calls25 eval}};
- `fib 25` itself is {{fact 09-recursion-and-specs/examples/FibTwoWays#fib25 eval}}.

The count is larger than the number being computed. The theorem `fibCalls_eq` in the file says exactly how: `fibCalls n + 1 = 2 * fib (n + 1)`, for every `n`. So the work grows as fast as the Fibonacci numbers do. Figure I906, at the start of REASON, draws the calls for `fib 5`. The loop `fibLoop` makes one call per step, about `n` calls in all.
:::

:::reveal b
No. The goal is true, and `omega` still fails on it: it turns each `if` into an unknown, and two unknowns need not agree. The section on `split` in REASON reads its message line by line and takes the `if`s apart.
:::

## REASON

If you said about 25 calls in commit a, you priced `fib` like a loop, one call per step. `fib` makes two calls, and each makes two more, until it reaches `fib 0` or `fib 1`:

:::figure I906 caption="What you're looking at: every call of fib 5, labelled by its argument; circles call fib twice, squares stop. Below, fibLoop with five steps to go calls itself once per step." misread="a recursive function always makes one call per step"

The calls on `2` and `3` are made more than once: the tree repeats work. As a program, `fib` is slow. As a description of the Fibonacci numbers, it is hard to beat.

### Two definitions of one function

`fib` is read off the problem, and a reader can check it against the sentence. A definition like this is a **specification**, or **spec**: it says what the right answer is, and says nothing about how to compute it fast.

`fibFast` is an **implementation**: it says how the answer is computed. It starts the loop of the lab at the first two Fibonacci numbers and takes `n` steps:

```lean
/-- The fast version: start the loop at the first two Fibonacci numbers and take `n` steps. -/
def fibFast (n : Nat) : Nat := fibLoop n 0 1
```

Why does `fibLoop` count as a loop although it is recursive? It calls itself last, with nothing left to do once that call returns. So the calls form a row, one per step, as at the bottom of figure I906, and the compiler (the program that turns Lean code into machine code) runs them as a loop. `#eval fibFast 100` prints {{fact 09-recursion-and-specs/examples/FibTwoWays#fast100 eval}}. The spec could not get there in practice: by `fibCalls_eq`, computing `fib 100` takes more calls than that number itself.

:::fold Write something before opening: the file has the line `#guard (List.range 21).all (fun n => fibFast n == fib n)`, which runs both functions on each `n` from `0` to `20` and passes. What does it establish?
That the two agree on those 21 inputs, and nothing about any other. `n = 21` was never run, and nothing in the passing line rules out a difference at a larger `n`. It says nothing about speed either: `#guard` checks that an expression evaluates to `true`, and a slow function passes as well as a fast one. And it does not show that `fib` is right: it compares the two functions with each other, so two functions with the same mistake would pass. Whether `fib` says what you meant is checked by reading it.
:::

A **bridge theorem** says more than a test: the implementation equals the spec on every input.

:::figure I24 caption="What you're looking at: the spec fib and the implementation fibFast, joined by the theorem fibFast_eq for every n. Below, tests check some inputs; the theorem covers every input." misread="the spec must be efficient"

Only the implementation runs. The spec is read by people and by proofs, so it may be as slow as it likes; its job is to be clear enough that a reader can see it is right.

:::familiar code
If you write programs: this is a naive version against an optimised one, such as a memoised Fibonacci, usually checked by running both on many inputs. The bridge theorem makes that comparison for every input at once.
:::

:::familiar math
If you write proofs: this is a recursive definition against a faster way to compute it, such as a closed form. That they agree is a theorem, proved by induction; here the faster way is a loop.
:::

### Proving the bridge: what the loop keeps true

Induction on `n` in `fibFast_eq` gets nowhere: `fibFast` never calls itself; `fibLoop` does, with new values in `a` and `b`. So the claim to prove by induction is the invariant, about `fibLoop` started at any two neighbouring Fibonacci numbers:

```lean
theorem fibLoop_eq (k n : Nat) : fibLoop k (fib n) (fib (n + 1)) = fib (n + k) := by
  induction k generalizing n -- @at s1
  next => rfl -- @at s2
  next k ih =>
    show fibLoop k (fib (n + 1)) (fib n + fib (n + 1)) = fib (n + (k + 1)) -- @at s3
    have h2 : fib n + fib (n + 1) = fib (n + 1 + 1) := rfl -- @at s4
    rw [h2, ih (n + 1)] -- @at s5
    have h3 : n + 1 + k = n + (k + 1) := by omega -- @at s6
    rw [h3] -- @at s7
```

At `n = 0` it is `fibFast`. The induction is on `k`, the steps left. One step moves the start from `n` to `n + 1`, as figure I907 shows, so the step needs the hypothesis at `n + 1`: the accumulator problem of {{lesson 08-04}}, with the same cure, `generalizing n`. The lines `next => …` and `next k ih => …` take the two cases in order and name what `induction` left unnamed ({{lesson 05-04}}). Here is the second case before and after `show`:

:::state 09-recursion-and-specs/examples/FibTwoWays@s3 both

Before `show`, the loop still has `k + 1` steps to go from the pair `fib n`, `fib (n + 1)`. After it, the loop has taken that one step: `k` steps to go, from the pair `fib (n + 1)`, `fib n + fib (n + 1)`. `show` changes how the goal is written, not what it says, and Lean accepts it by computing one step of `fibLoop`. `h2` is the definition of `fib` read from right to left, so `rfl` proves it. `ih (n + 1)` is the hypothesis at the next start. After both rewrites:

:::state 09-recursion-and-specs/examples/FibTwoWays@s5 after

The sides differ only in how the sum is grouped; `h3`, by `omega`, and `rw [h3]` finish. The bridge takes the invariant at `0`:

```lean
theorem fibFast_eq (n : Nat) : fibFast n = fib n := by
  have h := fibLoop_eq n 0 -- @at b1
  rw [Nat.zero_add n] at h -- @at b2
  exact h -- @at b3
```

:::fold Write something before opening: why does `rw [Nat.zero_add n] at h` name `n`?
After `have`, `h` holds two sums that start with `0`: `fib (0 + 1)` and `fib (0 + n)`. Without the argument, `rw` rewrites the first sum it finds, `0 + 1`, and `0 + n` stays, so `exact h` fails. `demos/ZeroAddFirst.lean` pins what Lean says:

```lean
/--
error: Type mismatch
  h
has type
  fibLoop n (fib 0) (fib 1) = fib (0 + n)
but is expected to have type
  fibFast n = fib n
-/
#guard_msgs in
example (n : Nat) (h : fibLoop n (fib 0) (fib (0 + 1)) = fib (0 + n)) :
    fibFast n = fib n := by
  rw [Nat.zero_add] at h
  exact h
```

`0 + 1` was harmless: Lean computes it to `1` by itself. `0 + n` does not compute, because addition recurses on its second argument and `n` is unknown ({{lesson 07-01}}). Writing {{name Nat.zero_add}} `n` leaves `rw` only one sum it can match, `0 + n`.
:::

### Taking an `if` apart: `split`

Back to the goal of commit b. Here are the two counts behind it, the spec and the loop with its accumulator `acc`:

```lean
/-- The spec: how many elements of `xs` pass the test `p`. -/
def countIf (p : Nat → Bool) : List Nat → Nat
  | [] => 0
  | x :: xs => (if p x then 1 else 0) + countIf p xs

/-- The implementation: the same count with an accumulator `acc`, one element at a time. -/
def countLoop (p : Nat → Bool) : List Nat → Nat → Nat
  | [], acc => acc
  | x :: xs, acc => countLoop p xs (if p x then acc + 1 else acc)
```

If you said yes in commit b, you read the goal as arithmetic. It is arithmetic around two `if`s, and `omega` does not finish it:

:::read-the-error 09-recursion-and-specs/demos/OmegaSeesIfAsAtom
- Lean underlines the `omega` at the end of the `cons` case, line {{fact 09-recursion-and-specs/demos/OmegaSeesIfAsAtom first_error_line}} of the demo. The lines before it all succeeded.
- `omega` first replaced each term it does not understand by a letter; the `where` block lists them. `a` is `acc`; `b` is the whole `if` that came from `countIf`, and `d` the whole `if` that came from `countLoop`; `c` is the rest of the count, `countIf p xs`, which appears on both sides and cancels. "A possible counterexample may satisfy the constraints" means that some numbers for those letters meet every constraint. That is a counterexample to the problem `omega` saw, with the `if`s as free letters, not to the theorem. The last constraint, `a + b - d ≥ 1`, says that `acc` plus the first `if` is larger than the second `if`: the two sides of the goal differ. The arrow `↑` is read "cast": `omega` works over integers, and this marks a natural number seen as one.
- The real cause: `omega` treats each `if` as an atom, an unknown number it knows nothing about, the way it treats `x * y` ({{lesson 07-05}}). It cannot see that both `if`s test the same `p x`, so it lets `b` be `1` while `d` is `acc`. The theorem is true; `omega` was asked a question outside its territory.
- The fix: take the `if`s apart first, then call `omega` in each case. The tactic for that is `split`.
:::

{{tactic split}} works on a goal that contains `if c then t else e` and makes two goals: one with `t` in place of the `if` and a new hypothesis `c`, one with `e` and the hypothesis `¬c`, read "not c". Lean names the two goals `isTrue` and `isFalse`, after the two ways the test can come out. The new hypothesis has a name you cannot type, marked with a dagger `✝` ({{lesson 07-03}}); `omega` reads it anyway. The goal before and after `split` in `examples/CountTwoWays.lean`:

:::state 09-recursion-and-specs/examples/CountTwoWays@c4 both

One `split` took apart both `if`s. It splits on the test of the first `if` it finds, and then replaces every `if` in the goal with that same test, here `p x = true`, by its branch for that case. An `if` with a different test would stay, and need a second `split`.

:::lean src=chapters/09-recursion-and-specs/examples/CountTwoWays.lean
`split` takes one test apart, into a goal with the test as a hypothesis and a goal with its negation. In state `c4` both `if`s test `p x = true`, so both are resolved, and `omega` closes each case.
:::

:::two-handed code name="the match counter"
A server log is a list of status codes; a code of 500 or more is a server error. `countLoop (fun code => 500 ≤ code) statusLog 0` counts them in one pass: {{fact 09-recursion-and-specs/examples/CountTwoWays#errors eval}} on the log in the file. The bridge covers every log and every starting count:

```lean
theorem countLoop_eq (p : Nat → Bool) (xs : List Nat) (acc : Nat) :
    countLoop p xs acc = acc + countIf p xs := by
  induction xs generalizing acc -- @at c1
  next => rfl -- @at c2
  next x xs ih =>
    rw [countLoop, countIf, ih] -- @at c3
    split -- @at c4
    · omega -- @at c5
    · omega -- @at c6
```

`generalizing acc` because the loop changes `acc` before it calls itself; `split` because both definitions branch on `p x`.
:::

:::two-handed math name="the even counter"
How many even numbers lie in `0, 1, …, n`? The spec counts them one number at a time; the closed form says `n / 2 + 1`, where `/` rounds down. The symbol `%` is read "mod": `n % 2` is the remainder after dividing by 2.

```lean
/-- The spec: count the even numbers among `0, 1, …, n`, one number at a time. -/
def evensUpTo : Nat → Nat
  | 0 => 1
  | n + 1 => (if (n + 1) % 2 = 0 then 1 else 0) + evensUpTo n
```

```lean
theorem evensUpTo_eq (n : Nat) : evensUpTo n = n / 2 + 1 := by
  induction n -- @at e1
  next => rfl -- @at e2
  next n ih =>
    rw [evensUpTo, ih] -- @at e3
    split -- @at e4
    · omega -- @at e5
    · omega -- @at e6
```

After `split`, one case knows that `n + 1` is even, the other that it is odd; `omega` handles `%` and `/` by a fixed number, so it finishes both.
:::

Same shape in both worlds: a spec with an `if` in its recursive case, a faster form, and induction, `split`, `omega`.

:::fold Write something before opening: in the even counter, why is no `generalizing` needed?
`evensUpTo` has no accumulator: its recursive call is on `n` with nothing else changing, so the hypothesis at `n` is exactly what the step needs. `generalizing` is for arguments that the recursive call changes.
:::

### A spec can be a property, not a function

A spec need not compute at all. Take the greatest common divisor, the gcd. The symbol `∣` is read "divides" and typed `\mid`. Mathematics says what the gcd is without saying how to find it: a common divisor that every common divisor divides.

```lean
/-- `d` is a common divisor of `a` and `b`, and every common divisor `e` divides `d`. -/
def IsGcd (d a b : Nat) : Prop := d ∣ a ∧ d ∣ b ∧ ∀ e, e ∣ a → e ∣ b → e ∣ d
```

`IsGcd` cannot be run: it tells you how to recognise `d`, not how to find it.

:::fold Write something before opening: could two different numbers both meet `IsGcd` for the same `a` and `b`?
No, and that matters: a spec that two different answers could meet would be a weak one, the theme of this chapter. If `d` and `d'` both meet it, the third clause of each says that each divides the other, and two natural numbers that divide each other are equal. (On the integers, `d` and `-d` would both pass.) So every function that meets `IsGcd` computes the same number.
:::

Core Lean has such a function, {{name Nat.gcd}}, and a bridge theorem says it meets the spec for every pair:

```lean
/-- Core's `Nat.gcd` meets the divisibility spec, for every pair. -/
theorem gcd_isGcd (a b : Nat) : IsGcd (Nat.gcd a b) a b :=
  ⟨Nat.gcd_dvd_left a b, Nat.gcd_dvd_right a b, fun _ ha hb => Nat.dvd_gcd ha hb⟩
```

The bridge never looks inside `Nat.gcd`: three library facts about it are enough, one per clause. Here are their cards, with the card of `Nat.gcd` and two runs, from `demos/PrintSpecs.lean`. In a card, `m.gcd n` is another way to write `Nat.gcd m n`, and braces mark arguments Lean works out itself.

```lean
/-- info: Nat.gcd (m n : Nat) : Nat -/
#guard_msgs in
#check Nat.gcd

/-- info: 21 -/
#guard_msgs in
#eval Nat.gcd 1071 462

/-- info: 0 -/
#guard_msgs in
#eval Nat.gcd 0 0
```

```lean
/-- info: Nat.gcd_dvd_left (m n : Nat) : m.gcd n ∣ m -/
#guard_msgs in
#check Nat.gcd_dvd_left

/-- info: Nat.gcd_dvd_right (m n : Nat) : m.gcd n ∣ n -/
#guard_msgs in
#check Nat.gcd_dvd_right

/-- info: Nat.dvd_gcd {k m n : Nat} : k ∣ m → k ∣ n → k ∣ m.gcd n -/
#guard_msgs in
#check Nat.dvd_gcd
```

- {{name Nat.gcd_dvd_left}}: the gcd divides the first number, the first clause of `IsGcd`.
- {{name Nat.gcd_dvd_right}}: it divides the second number, the second clause.
- {{name Nat.dvd_gcd}}: a number `k` that divides both divides the gcd, the third clause.

The Stretch proves the same spec for Euclid's algorithm, written out in its file.

:::fold Write something before opening: why not say "the largest number that divides both", with `≤`?
That reading is a spec too:

```lean
/-- `d` is a common divisor of `a` and `b`, and every common divisor `e` is at most `d`. -/
def GreatestDiv (d a b : Nat) : Prop := d ∣ a ∧ d ∣ b ∧ ∀ e, e ∣ a → e ∣ b → e ≤ d
```

It fails at `0` and `0`: every number divides `0`, so there is no largest one. `no_greatest_zero` in `examples/GcdSpec.lean` proves it with {{name Nat.dvd_zero}}, which says that every number divides `0`:

```lean
/-- info: Nat.dvd_zero (a : Nat) : a ∣ 0 -/
#guard_msgs in
#check Nat.dvd_zero
```

```lean
theorem no_greatest_zero : ¬ ∃ d, GreatestDiv d 0 0 := by
  intro h -- @at z1
  obtain ⟨d, _, _, hle⟩ := h -- @at z2
  have hbig := hle (d + 1) (Nat.dvd_zero (d + 1)) (Nat.dvd_zero (d + 1)) -- @at z3
  omega -- @at z4
```

`IsGcd` has an answer there, `0`, because every number divides `0` (`zero_isGcd_zero` in the same file), and `Nat.gcd 0 0` returns it. Away from `0` and `0` the two specs agree. If `IsGcd d a b` holds and `a` or `b` is not `0`, then `d` is not `0`, and every common divisor divides `d`, so it is at most `d`: `d` is also the largest.
:::

:::math src=https://mathcs.clarku.edu/~djoyce/elements/bookVII/propVII2.html
Euclid, *Elements*, Book VII, Proposition 2, finds the greatest common measure of two numbers, and its corollary states that any number that measures both also measures the greatest common measure. That corollary is the third clause of `IsGcd`.
:::

:::fold Write something before opening: Euclid replaces the pair `(a, b)` with `(b, a % b)`. Why does that keep the common divisors?
A number that divides `b` divides `a % b` exactly when it divides `a`, because `a` and `a % b` differ by a multiple of `b`. Core states it as {{name Nat.dvd_mod_iff}}, the fact the Stretch needs:

```lean
/-- info: Nat.dvd_mod_iff {k m n : Nat} (h : k ∣ n) : k ∣ m % n ↔ k ∣ m -/
#guard_msgs in
#check Nat.dvd_mod_iff
```
:::

:::deeper
How does `Nat.gcd` compute? `#print` shows its definition, and one word in it matters for this chapter:

```lean
/--
info: @[irreducible] def Nat.gcd : Nat → Nat → Nat :=
fun m n => Nat.gcd._unary ⟨m, n⟩
-/
#guard_msgs in
#print Nat.gcd
```

`@[irreducible]` means irreducible by default: tactics such as `rfl` and `decide` do not unfold the definition unless you ask. The reason is how Lean accepted its recursion, the subject of {{lesson 09-03}}. On numerals there is a way around it: Lean computes `Nat.gcd` of two given numbers by a built-in shortcut, so `decide` and `rfl` both prove `Nat.gcd 1071 462 = 21`. On an unknown number there is no shortcut, and `rfl` cannot open `Nat.gcd a 0`. `demos/PrintSpecs.lean` pins all three.
:::

:::paper
Claim: for every `n`, the number of even numbers among `0, 1, …, n` is `n / 2 + 1`. By induction on `n`. For `n = 0` the only number is `0`, which is even, and `0 / 2 + 1 = 1`. Suppose the claim holds for `n`. The count for `n + 1` is the count for `n`, plus one if `n + 1` is even. If `n + 1` is even, then `n` is odd, so `(n + 1) / 2 = n / 2 + 1` and the count rises by one, as the formula does. If `n + 1` is odd, then `(n + 1) / 2 = n / 2`, and neither changes.
:::

:::not-proved
`fibFast_eq` says that `fibFast n` and `fib n` are the same number for every natural number `n`. It says nothing about speed: no theorem in the file bounds the time either takes. It says nothing about overflow either, because `Nat` has no largest value; a version with fixed-width machine integers would need its own theorem. It is about these two Lean definitions as the kernel reads them, not about the compiled code that `#eval` runs. It trusts `fib` to say what you meant. Axioms: {{fact 09-recursion-and-specs/examples/FibTwoWays axioms}}.
:::

:::from-code
Memoisation is a third way to make `fib` fast: cache each answer. It would need its own bridge theorem, and the spec would not change. That is the pattern of this chapter. Write the spec once, plainly, then prove each optimisation against it. A test suite compares the two on the inputs someone thought of; `fibFast_eq` compares them on all of them. Tests stay useful for what no theorem covers: speed, and the code around the function.
:::

:::from-math
`fib` is well defined by the recursion theorem. Each call is on `n` or `n + 1` inside `n + 2`, a piece of the argument, so Lean accepts it as structural recursion ({{lesson 02-03}}, or {{lesson 02-00}} on the fast lane). Recursion on any smaller number is equally well defined mathematically, but then Lean asks for a proof that the argument shrinks ({{lesson 09-03}}). `IsGcd` reads "greatest" in the divisibility order, where `a` is below `b` when `a ∣ b`. In that order every number divides `0`, so `0` is the top element, and `IsGcd 0 0 0` holds while `GreatestDiv` has no answer at `0` and `0`.
:::

## IN YOUR EDITOR

Open `chapters/09-recursion-and-specs/examples/FibTwoWays.lean` and put the cursor at the end of the line `induction k generalizing n` in `fibLoop_eq`. Before you look, say how many cases the Infoview will list, and what the hypothesis of the second case starts with. Then compare:

:::state 09-recursion-and-specs/examples/FibTwoWays@s1 after

Then delete `generalizing n` from that line, read what Lean says at `ih (n + 1)`, and put it back.

:::fold Write something before opening: what will Lean say at `ih (n + 1)` without `generalizing n`?
`demos/FibNoGeneralize.lean` is the file with `generalizing n` deleted:

{{output 09-recursion-and-specs/demos/FibNoGeneralize}}

Without `generalizing n`, `ih` is an equation about the one `n` of the goal, not a statement for every start. An equation is not a function, so it cannot be applied to `n + 1`: "Function expected" names exactly that.
:::

Run this lesson's checks from the repository root:

```sh
./prove check 09-01
```

Each exercise reports "starter state" until you fill its GAPs. The worked example itself checks clean:

:::expected 09-recursion-and-specs/examples/FibTwoWays

## PRACTICE

The Warm-up finishes a proof whose `split`s are already written: read each case, then close it. The Core asks for a bridge of your own, with a complete model in the file that does not fit unchanged. In the code variant, a loop that adds the amounts over a threshold tests before it calls itself, so its goal holds two different recursive calls. In the math variant, a count of the numbers past a bound has an `if` in its base case, so the base case is no longer `rfl`. The read-the-state item has two `if`s with different tests in one goal. The Stretch, off the clock, proves that Euclid's algorithm meets `IsGcd`, with `Nat.dvd_mod_iff`, whose card is in the REASON fold on Euclid's step.

- Warm-up `09-01-ex1` in the browser: {{live 09-recursion-and-specs/exercises/01-ex1-distance-both-ways/NatDist}}
- Core `09-01-ex2` in the browser: {{live 09-recursion-and-specs/exercises/01-ex2-total-over-a-threshold/OverLoop}}
- Core `09-01-ex2m` in the browser: {{live 09-recursion-and-specs/exercises/01-ex2m-numbers-past-a-bound/AtLeastUpTo}}

Do either Core variant; both count.

:::exercises

## EXPLAIN IT

Open `chapters/09-recursion-and-specs/NOTES.md` (run `./prove notes 09` first if it does not exist yet) and answer the three prompts under 09-01, about the Core exercise you did (`09-01-ex2` or `09-01-ex2m`).

Compare your answers with "09-01 check your explanation" in `chapters/09-recursion-and-specs/HINTS.md`.

## CARDS

```card
id: 09-01-a
q: A spec like `fib` is far too slow to run. Why is it still a good spec?
a: A spec only has to say what the right answer is, precisely enough to check by reading. Only the implementation runs, and a bridge theorem such as `fibFast_eq` ties the two together on every input.
```

```card
id: 09-01-b
q: What does `split` do to a goal that contains `if c then a else b`?
a: It makes two goals: one with the `if` replaced by `a` and a hypothesis `c`, one with `b` and a hypothesis `¬c`. Then a tactic such as `omega`, which treats an `if` as an unknown, can finish each case.
```
