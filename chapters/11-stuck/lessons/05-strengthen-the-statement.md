---
id: 11-05
title: Strengthen the statement
minutes: 36
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 11-stuck/demos/TrackerStuck
figures: [I1103]
recall: [08-04-a, 11-01-a, 11-01-b]
skills: [reading-goals, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what to change when an induction step needs the claim at a different accumulator ({{lesson 08-04}}), the four kinds of stuck ({{lesson 11-01}}), and how to read `omega`'s "possible counterexample" (also {{lesson 11-01}}). This lesson is about kind (c), what the proof carries is too weak.

## COMMIT

A request tracker counts three things: requests `submitted`, requests `completed`, and requests still `inFlight` (sent on, not yet answered). Here is the model, from `demos/TrackerStuck.lean`:

```lean src=chapters/11-stuck/demos/TrackerStuck.lean
/-- Three counters of a request tracker. -/
structure Tracker where
  submitted : Nat
  completed : Nat
  inFlight : Nat

/-- What can happen to the tracker: a request arrives, or one in flight completes. -/
inductive Event where
  | submit
  | complete

/-- One event. A completion with nothing in flight changes nothing. -/
def step (s : Tracker) : Event → Tracker
  | Event.submit => { s with submitted := s.submitted + 1, inFlight := s.inFlight + 1 }
  | Event.complete =>
    if 0 < s.inFlight then { s with completed := s.completed + 1, inFlight := s.inFlight - 1 }
    else s

/-- The tracker after a run of events, newest first, starting from all zeros. -/
def run : List Event → Tracker
  | [] => { submitted := 0, completed := 0, inFlight := 0 }
  | e :: es => step (run es) e
```

A `Tracker` is a **record**: one value with three named fields ({{lesson 02-01}}, or {{lesson 02-00}} on the fast lane). `{ s with completed := s.completed + 1, … }` is a copy of the record `s` with the listed fields changed and the others kept. In `run`, `e :: es` is the list whose newest event is `e` and whose older events are `es`, so `run (e :: es)` means: run `es`, then apply event `e`. The claim: no run completes more requests than it submits. Its proof by induction on the run is in the same file.

```commit
id: a
kind: choice
prompt: The proof that no run of the tracker completes more requests than it submits is stuck at the completion step. A teammate proposes proving the stronger claim "completed plus in-flight equals submitted" first. What happens?
choice: x | Harder: the stronger claim has more to prove at every step. | misc=M96
choice: z | Nothing changes: the stuck step still knows only `completed ≤ submitted`. | misc=strengthen-keeps-hypothesis
choice: y | It can go through: what you prove is also the hypothesis at each step. | correct
choice: w | Pointless: `omega` printed a possible counterexample there, so the claim is false. | misc=M40
feedback: x | Outside an induction, yes: the same hypotheses and a bigger goal. Inside one, the claim you prove is also the hypothesis you get back at the next step, so a stronger claim hands the step more information. The lab and REASON show that it is exactly the information the stuck step lacks.
feedback: z | The hypothesis of the step is the statement you prove, at the run one event shorter. Prove `completed + inFlight = submitted`, and the step's hypothesis says that too, including how many requests are in flight.
feedback: w | `omega`'s possible counterexample is about one step, not the claim ({{lesson 11-01}}). To show the claim false you need a run that completes more than it submits, a counterexample to the theorem ({{lesson 11-02}}). There is none: this lesson proves the claim.
```

The stuck step is the completion case with a request in flight. There the hypothesis says `completed ≤ submitted` (read "completed is at most submitted"; `≤` is typed `\le`), the case adds `0 < inFlight`, and the goal says `completed + 1 ≤ submitted`.

```commit
id: b
kind: choice
prompt: In the stuck step, the hypothesis says completed ≤ submitted and something is in flight; the goal says completed + 1 ≤ submitted. Which state satisfies the hypothesis and breaks the goal? States are written (submitted, completed, in flight).
choice: y | (5, 6, 1) | misc=bad-state-ignores-hypothesis
choice: x | (5, 5, 1) | correct
choice: z | (0, 0, 0) | misc=stuck-goal-false
feedback: y | It breaks the goal, but it breaks the hypothesis too: six completed is more than five submitted. A state the hypothesis rules out cannot arrive at this step. Looking for a state where the claim itself already fails is looking for a counterexample to the theorem; here you want a state the hypothesis allows.
feedback: z | Nothing is in flight, so this case does not apply to it: the case's own hypothesis says something is in flight. With nothing in flight, a completion changes nothing, and the other case closes. The start state never troubles the proof.
```

## LAB

:::lab proof-theater model=11-stuck/demos/TrackerStuck caption="What you're looking at: the weak claim's induction on the tracker, one tactic at a time. Every case closes except one: a completion with a request in flight."
Each event's case opens with a long `show` line. In the case for `e :: es` the goal is about `run (e :: es)`; `show` restates it as a statement about `step (run es) e`, which is the same by the definition of `run` (`show` came in {{lesson 04-04}}).

Before you step, predict. After `cases e with`, how many cases are there, and which event does each hold? After `by_cases h`, what does `h` say in each case? Then step to the last `omega` of case `pos` and read `ih`, `h` and the goal side by side.
:::

:::reveal a
"It can go through." The claim `completed + inFlight = submitted` is proved in `examples/TrackerStrong.lean` with the same tactics as the stuck attempt, and every case closes. In the stuck case its hypothesis says how many requests are in flight, which is exactly what the step needs. The original claim then follows from it in two lines. REASON shows both.
:::

Here is the stuck step: the hypothesis `ih`, the case hypothesis `h`, and the goal that `omega` could not prove.

:::state 11-stuck/demos/TrackerStuck@s10 before

:::misconception M40 src=chapters/11-stuck/examples/TrackerStrong.lean
A stuck induction step does not make the claim false. Here the claim is true for every run, and the stronger claim in `examples/TrackerStrong.lean` proves it. The hypothesis was too weak: it allowed states that no run reaches. Prove more, and the step goes through.
:::

:::reveal b
`(5, 5, 1)`. It satisfies the hypothesis (five completed, five submitted), something is in flight, and after one more completion six are completed out of five submitted. `demos/BadStates.lean` runs the stuck case as a test on each state: it returns {{fact 11-stuck/demos/BadStates#b551 eval}} for `(5, 5, 1)`, {{fact 11-stuck/demos/BadStates#b561 eval}} for `(5, 6, 1)` and {{fact 11-stuck/demos/BadStates#b000 eval}} for `(0, 0, 0)`. One completion from `(5, 5, 1)` gives {{fact 11-stuck/demos/BadStates#next551 eval}}.
:::

## REASON

### Stronger is not harder

If you picked "harder: the stronger claim has more to prove", you were right about most proofs and wrong about this one. Outside an induction, a stronger claim does need more: the same hypotheses face a bigger goal. Inside an induction the claim plays two roles at once, and the second role changes the count.

### The statement is the hypothesis

A proof by induction on the run proves a statement `P` about every list of events in two parts ({{lesson 08-02}}): `P` holds for the empty run, and for every run `es` and event `e`, `P es` gives `P (e :: es)`. In the second part, `P es` is the induction hypothesis: the statement you are proving, at the run one event shorter. It is the only fact about `run es` the induction gives you for free, so whatever you choose to prove is exactly what the step gets back. That is why the fix changes the statement.

That is where a weak statement hurts. The tracker's claim says only `completed ≤ submitted`, and in the step it is all you know about the state before the event. It does not say how many requests are in flight, so it cannot promise that one more completion still fits.

A stronger statement costs more at the end of the step, where its goal says more, and gives more at the start, where its hypothesis says more. When the extra is what the step needs, it goes through where the weaker one stopped.

You met the smallest case in {{lesson 11-01}}: `ticket n ≠ 7` stopped, because `ticket k ≠ 7` allows a previous ticket of 5, and `ticket n = 2 * n` went through.

### Find the bad state

Kind (c) has a test: find a **bad state**, values that what the proof carries allows, that break the stuck goal, and that no real run reaches. Lean's report is a start, but here it leaves out one field; the proof state gives the bad state:

:::read-the-error 11-stuck/demos/TrackerStuck
- Lean underlines `omega` in case `pos` on line {{fact 11-stuck/demos/TrackerStuck first_error_line}}: the completion with a request in flight. Every other case closed.
- "A possible counterexample may satisfy the constraints": the `where` lines say `a` is the number completed and `b` the number in flight (`↑` is read "cast"). `submitted` does not appear.
- So derive the state from the proof state (in the editor, at the `omega` line): `ih` says completed is at most submitted, `h` says something is in flight, and the goal needs completed plus one at most submitted. Completed equal to submitted, with one in flight, satisfies `ih` and `h` and breaks the goal. Neither the code nor `omega` is at fault: the hypothesis allows that state.
- The fix is a statement whose hypothesis rules the state out: prove more.
:::

Take one such state, `(5, 5, 1)`: five submitted, five completed, one in flight. Can any run reach it? Every submitted request has completed or is still in flight, so completed plus in flight should equal submitted; here it is `6`, not `5`. `demos/BadStates.lean` writes that rule as a test, `balanced`. On this state it returns {{fact 11-stuck/demos/BadStates#bal551 eval}}. On the tracker after a real run of five events, {{fact 11-stuck/demos/BadStates#aRun eval}}, it returns {{fact 11-stuck/demos/BadStates#aRunBal eval}}.

The claim is true (the next section proves it), and what the proof carries is too weak: kind (c). Values that came from a real input would instead mean kind (a) or (b) ({{lesson 11-02}}).

:::fold Write something before opening: why is a state no run reaches still a problem for the proof?
The induction step must work for every state its hypothesis allows, because the step does not know which run it is in. Lean checks the step once, for an arbitrary `es`, with `ih` as the only fact it is given about `run es`. If some state satisfies `ih` and breaks the goal, the step cannot be proved from `ih` alone, when the fields of `run es` are treated as unknown numbers, whether or not a run ever gets there. (Definitions, lemmas or a separately proved invariant could add facts; finding the one to add is the repair.) On paper the same thing happens: "assume the claim for k; show it for k + 1" must work from every situation the assumption describes.
:::

### Prove more

"More" comes in three forms:

1. **An exact value instead of a property:** `ticket n = 2 * n` instead of `ticket n ≠ 7`.
2. **A stronger invariant**, a property every reachable state keeps: `completed + inFlight = submitted` instead of `completed ≤ submitted`.
3. **A generalized variable:** {{lesson 08-04}} proved a loop's claim for every accumulator, not only the one in the context.

Then derive the claim you wanted from the stronger one, usually in one step.

Here is the stuck case again, for the stronger claim, `balanced` in `examples/TrackerStrong.lean`:

:::state 11-stuck/examples/TrackerStrong@s10 before

Now `ih` pins the number in flight, `h` says it is at least one, and `omega` closes the goal (on `Nat`, `inFlight - 1` stops at zero, which is why it needs `h`).

The line before it, `simp only [step, ite_eq_left h]`, does two jobs: `ite_eq_left h` ({{lesson 11-01}}) replaces the `if` by its first branch, and `simp only` reads the field out of the updated record, `{ s with completed := s.completed + 1, … }.completed` becoming `s.completed + 1`. `rw` does only the first. In `demos/TrackerRw.lean`, after `rw [step, ite_eq_left h]` the goal still holds the record:

:::state 11-stuck/demos/TrackerRw@r1 after

`omega` treats each field of that record as an unknown number, and fails.

The claim you wanted follows from `balanced` in two lines:

```lean
theorem completed_le_submitted (es : List Event) :
    (run es).completed ≤ (run es).submitted := by
  have h := balanced es -- @at t1
  omega -- @at t2
```

:::figure I1103 caption="What you're looking at: three nested sets of tracker states. Steps from inside the strong claim's region stay inside; one step from commit b's bad state, allowed by the weak claim and never reached, breaks the claim." misread="a stronger statement is always harder to prove"

The same move works on a service and on a sum:

:::two-handed code name="the request tracker"
The weak claim, `completed ≤ submitted`, admits the bad state `(5, 5, 1)`. The invariant `balanced` rules it out, survives each event, and gives the weak claim in two lines:

```lean
theorem balanced (es : List Event) :
    (run es).completed + (run es).inFlight = (run es).submitted := by
```

Its proof has the shape of the stuck one; only the statement changed. A loop invariant in code works the same way: you write the invariant, and the property you care about follows from it.
:::

:::two-handed math name="the sum of odd numbers"
The sum of the first `n` odd numbers, 1 + 3 + ⋯ + (2n − 1), is a perfect square. `demos/SumOddStuck.lean` defines it and tries an induction:

```lean src=chapters/11-stuck/demos/SumOddStuck.lean
/-- The sum of the first `n` odd numbers. -/
def sumOdd : Nat → Nat
  | 0 => 0
  | n + 1 => sumOdd n + (2 * n + 1)
```

It proves "there is a `k` with `sumOdd n = k * k`" by induction. In the step it offers `k + 1` with `refine` ({{lesson 06-04}}), which leaves `omega` an equation, the next sum against `(k + 1) * (k + 1)`, with only `hk`, the square the hypothesis gave (the state after this example). `omega` stops:

{{output 11-stuck/demos/SumOddStuck}}

Two things go wrong at once. First, the hypothesis gives some square `k * k` for `sumOdd m`, with nothing tying `k` to `m`: kind (c). At `m = 1` it allows a sum of `0 · 0`, and then the next sum, `0 + 3`, is not a square: the test `isSquare` in `demos/BadStates.lean` returns {{fact 11-stuck/demos/BadStates#sq3 eval}} on it. The real sums are {{fact 11-stuck/demos/BadStates#sums eval}}. Second, the `where` lines name the products `↑k * ↑k` and `↑(k + 1) * ↑(k + 1)` as separate atoms, so `omega` cannot multiply them out: kind (d), two missing lemmas. So carry which square it is, and supply the facts that multiply out:

```lean
theorem sumOdd_eq (n : Nat) : sumOdd n = n * n := by
  induction n with -- @at s1
  | zero => rfl -- @at s2
  | succ m ih =>
    show sumOdd m + (2 * m + 1) = (m + 1) * (m + 1) -- @at s3
    rw [ih, Nat.add_mul, Nat.mul_add] -- @at s4
    omega -- @at s5
```

The two distributive laws (`demos/CheckCardsStrengthen.lean`):

```lean
/-- info: Nat.add_mul (n m k : Nat) : (n + m) * k = n * k + m * k -/
#guard_msgs in
#check Nat.add_mul

/-- info: Nat.mul_add (n m k : Nat) : n * (m + k) = n * m + n * k -/
#guard_msgs in
#check Nat.mul_add
```

They multiply `(m + 1) * (m + 1)` out, so that both sides hold the same product `m * m`, one unknown to `omega` ({{lesson 10-02}}). The original claim then takes `n` as its witness: `⟨n, sumOdd_eq n⟩`.
:::

The step of the sum that `omega` could not finish, after `k + 1` was offered:

:::state 11-stuck/demos/SumOddStuck@s6 before

:::paper
The tracker. Claim: after every run, completed + in flight = submitted. By induction on the run. The empty run has all three counters at 0. Now assume the claim for a run, and add one event. A submission adds 1 to submitted and 1 to in flight, so both sides grow by 1. A completion with a request in flight adds 1 to completed and takes 1 from in flight, so the left side is unchanged, and so is submitted. A completion with nothing in flight changes nothing. So the claim holds after the event. Since in flight is never negative, completed ≤ submitted after every run.
:::

:::not-proved
`balanced` is about a model: three counters and two kinds of event. It has no timeouts, no retries, no failed requests, no concurrency, and no bound on any counter. A real service's code is not this `step`; relating a model to code that runs is chapter 25's subject, on the Software path. The theorem also trusts the definition of `run`: if the real tracker started from a saved state instead of all zeros, it would say nothing about it. Axioms of the tracker proof: {{fact 11-stuck/examples/TrackerStrong axioms}}.
:::

:::from-code
This is the loop-invariant rule. An invariant you write for a loop must survive one iteration from any state it allows, not only from the states your tests reach; otherwise the verifier rejects it, as `omega` rejected the weak claim. Strengthening the invariant until it survives is the daily work of verifying loops and state machines. Chapter 26, on the Software path, calls a bad state a counterexample to induction; chapter 22 does loops.
:::

:::from-math
Pólya named this the inventor's paradox (*How to Solve It*, 1945): the more ambitious plan may have more chances of success. A classic case: induction cannot show that 1 + 1/4 + ⋯ + 1/n² < 2 directly, since a hypothesis "the sum is below 2" allows a sum as close to 2 as you like. The stronger "the sum is at most 2 − 1/n" goes through, because 1/(n+1)² ≤ 1/n − 1/(n+1).
:::

## IN YOUR EDITOR

Open `chapters/11-stuck/demos/TrackerStuck.lean` and put the cursor at the end of the `simp only [step, ite_eq_left h]` line in case `pos` (line {{fact 11-stuck/demos/TrackerStuck#s9 line}}). The Infoview shows:

:::state 11-stuck/demos/TrackerStuck@s9 after

The `if` and the record are gone, and the goal is plain arithmetic about three fields. Look for the state `ih` and `h` allow and the goal forbids. Then open `chapters/11-stuck/examples/TrackerStrong.lean`, put the cursor on the same step of `balanced`, and compare the hypotheses. Check this lesson's exercises from the repository root:

```sh
./prove check 11-05
```

To check the worked file on its own, run `./prove check chapters/11-stuck/examples/TrackerStrong.lean`. You should see:

:::expected 11-stuck/examples/TrackerStrong

## PRACTICE

**Warm-up** (`11-05-ex1`, about 5 minutes): a counter that starts at 1 and moves up 3 at a time never shows 3. Prove its exact value first, then the claim. In the browser: {{live 11-stuck/exercises/05-ex1-carry-the-exact-value/StepsOfThree}}

**Core, code** (`11-05-ex2`, about 8 minutes): a shared printer's queue never prints more jobs than were added. Prove the stronger claim, printed plus waiting equals added, case by case, then the weak one. `examples/TrackerStrong.lean` is the model. In the browser: {{live 11-stuck/exercises/05-ex2-the-print-queue/PrintQueue}}

<!-- lint-allow: number reason=minutes of practice, not a count of numbers -->
**Core, math** (`11-05-ex2m`, about 8 minutes): the sum of the first `n` even numbers is a product of two consecutive numbers. Prove which product it is, then name the witness. In the browser: {{live 11-stuck/exercises/05-ex2m-the-sum-of-even-numbers/SumOfEvens}}

Do either Core variant; both count.

**Stretch** (`11-05-ex3`, off the clock, about 15 minutes): money moves between two accounts in two steps and pays a fee. The claim that the accounts never hold more than the deposit does not survive one step on its own. Write the invariant that does, and prove the three facts an invariant needs: it holds at the start, every step keeps it, and it gives the claim. In the browser: {{live 11-stuck/exercises/05-ex3-write-the-invariant/WriteTheInvariant}}

**Read the proof state** (`11-05-st`, off the clock): a shuttle timetable and a stuck induction. Find the bad state, say whether a run reaches it, and pick the statement to prove first.

:::exercises

## EXPLAIN IT

Open `chapters/11-stuck/NOTES.md` (run `./prove notes 11` first if it does not exist yet) and answer the three prompts under 11-05, about the Core exercise you did (`11-05-ex2` or `11-05-ex2m`).

Compare your answers with "11-05 check your explanation" in `chapters/11-stuck/HINTS.md`.

## CARDS

```card
id: 11-05-a
q: Why can proving a stronger statement be easier in an induction?
a: The statement is also the hypothesis at the next step; a stronger statement gives you more to work with.
```

```card
id: 11-05-b
q: How do you show that what the proof carries (the induction hypothesis) is too weak?
a: Find a bad state: values it allows that break the stuck goal, though no real run reaches them.
```
