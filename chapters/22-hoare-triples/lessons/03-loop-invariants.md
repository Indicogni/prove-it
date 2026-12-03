---
id: 22-03
title: Loop invariants
minutes: 40
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 22-hoare-triples/demos/RetryInvariant#retry_exact
figures: [I78, I2202]
recall: [22-02-a, 08-04-a, 22-01-b]
skills: [intent, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: how the weakest precondition flows backward through a program ({{lesson 22-02}}), what to do when an induction hypothesis is too weak to carry the step ({{lesson 08-04}}), and why Lean refuses an evaluator for while loops that has no budget ({{lesson 22-01}}). The first two matter most today. This lesson is about the one statement whose `wp` you cannot compute by substitution, and the answer is an induction whose hypothesis you choose.

## COMMIT

Every program you proved so far ran each statement at most once. A loop runs its body again and again, as many times as the state asks for. The tool for a loop is an **invariant**: a statement about the variables that holds before the loop starts and still holds after every pass of the body. You choose it; Lean checks it.

Here is a retry loop, from a client that resends a request until it has used its allowance. `Retry` is a record with two fields, `tries` and `limit` (`demos/RetryInvariant.lean`):

```lean
/-- Send again while fewer than `limit` attempts were made. -/
def retryLoop : Cmd Retry :=
  Cmd.loop (fun s => s.tries < s.limit) (Cmd.assign fun s => { s with tries := s.tries + 1 })
```

Read it as `while tries < limit do tries := tries + 1`.

```commit
id: a
kind: choice
prompt: The retry loop starts in a state with `tries = 0` and should stop with `tries = limit`. Which invariant lets you prove that?
choice: x | `tries ≤ limit` | correct
choice: y | `tries < limit` | misc=M61
choice: z | `tries = limit` | misc=invariant-is-postcondition
choice: w | `True` | misc=M96
choice: v | `tries = 0` | misc=invariant-is-precondition
feedback: x | Right. It holds before the loop (0 is at most any limit), each pass keeps it (one more try, taken while below the limit, lands at most on the limit), and at the exit it meets the failed condition `¬(tries < limit)`, which leaves only `tries = limit`.
feedback: y | The condition holds before each pass, not after the last one. A pass that starts at `tries = limit - 1` ends at `tries = limit`, where `tries < limit` is false, so "each pass keeps the invariant" fails on that pass. It also fails before the loop, for a client whose limit is 0.
feedback: z | That is what you want at the exit, but an invariant must hold everywhere on the loop, before the first pass too. A client with `tries = 0` and `limit = 3` breaks it there: "the precondition gives the invariant" fails.
feedback: w | `True` survives every pass, but it carries nothing to the exit. There you know `True` and `¬(tries < limit)`, which allows `tries = 5` with `limit = 3`, so "at the exit the invariant gives `tries = limit`" fails. An invariant that is easy to keep can be too weak to give the result at the exit.
feedback: v | It holds before the first pass, and the first pass breaks it: the body adds one to `tries`. An invariant has to survive the body, and the precondition rarely does.
```

The second loop does nothing at all, forever. It runs over the same record, but never reads or changes it (`demos/SpinForever.lean`):

```lean
/-- Spin: while true, do nothing. -/
def spin : Cmd Retry :=
  Cmd.loop (fun _ => True) Cmd.skip
```

```commit
id: b
kind: choice
prompt: The same file proves `Triple (fun _ => True) spin (fun _ => False)`, and Lean accepts the proof. What does this triple tell you about the result of `spin`?
choice: x | It tells you nothing, because no run of `spin` ever finishes. | correct
choice: y | `spin` stops when its budget runs out, in a state where `False` holds. | misc=budget-returns-partial
choice: z | `spin` stops sooner or later: a proved triple includes that it finishes. | misc=triple-means-terminates
choice: w | Some start state leads `spin` to an end state that meets `False`. | misc=triple-claims-a-run
feedback: x | Right. A triple speaks about the runs that finish. `spin` has none, so a claim about all of them holds for any postcondition, `False` included.
feedback: y | Running out of budget gives `none`, not a state, and a triple speaks only about runs that return `some`. So the runs that run out are not checked at all, and no state is ever claimed to meet `False`.
feedback: z | The triple does not say that a run ends; it says what holds if one does. `spin` never stops, and the triple is true anyway.
feedback: w | No state meets `False`, so no run can end in one. The triple is true because no run of `spin` ends at all, not because some run ends in an impossible place.
```

## LAB

:::lab proof-theater model=22-hoare-triples/demos/RetryInvariant#retry_exact caption="What you're looking at: the proof that the retry loop stops with tries = limit, with the invariant tries ≤ limit, one tactic at a time."
The lab opens on `RetryInvariant.retry_exact`; the file starts with the chapter's language and its rules, so the declaration menu lists their proofs too. The first line of `retry_exact` applies the chapter's rule for loops, `loop_rule`, with the invariant `tries ≤ limit`. The rule asks for three proofs about the invariant: one before the loop, one for a single pass, one at the exit. Before that line, predict how many goals it leaves and what each says about `tries` and `limit`. Then step through each goal and note which hypotheses it gets.
:::

:::reveal a
`tries ≤ limit`. The lab shows its three obligations closing; each wrong choice breaks one of the three obligations: `tries < limit` and `tries = 0` the step, `True` the finish, `tries = limit` the start. `demos/ConditionAsInvariant.lean` tries `tries < limit`, with the precondition `tries < limit` so that the start holds; after `simp only [wp]` its middle obligation is {{goals 22-hoare-triples/demos/ConditionAsInvariant@c1}}, which `omega` cannot prove. In `demos/RetryInvariant.lean`, the lab's file, the same line leaves {{goals 22-hoare-triples/demos/RetryInvariant@r3}}, and `omega` closes it. The feedback on each choice gives a state where its obligation fails.
:::

:::misconception M61 src=chapters/22-hoare-triples/demos/ConditionAsInvariant.lean
The loop condition is the test made before each pass. The invariant is what holds at every point of the loop, the exit included. At the exit the condition is false, by the meaning of exit, so the condition of a loop that stops cannot be its invariant. REASON shows the obligation that fails and Lean's message.
:::

:::reveal b
It tells you nothing about a result. Run it with a small budget, `exec 10 spin …`, and you get {{fact 22-hoare-triples/demos/SpinForever#spin10 eval}}; with a large one, `exec 100000 spin …`, you get {{fact 22-hoare-triples/demos/SpinForever#spin100k eval}}. The same file proves `spin_never`: for every budget, `exec` returns `none`. No run finishes, so the triple has nothing to check. REASON comes back to this file in "A loop that never stops".
:::

## REASON

### Why `wp` stops at a loop

In {{lesson 22-02}} the weakest precondition `wp c Q` worked backward from the postcondition `Q`: an assignment substituted, a branch split, a sequence composed. One implication, "the precondition implies the result", then finished the proof, and nothing ran.

A loop breaks that recipe. Here is the line of `wp` for a loop, in the chapter's `demos/TinyLang.lean`:

```lean
  | Cmd.loop t c, Q => fun s => ∀ fuel s', exec fuel (Cmd.loop t c) s = some s' → Q s'
```

It restates the question: "every finished run of the loop ends in `Q`". `wp` cannot compute a loop by a fixed stack of substitutions, because the number of passes varies. A sequence of statements has a fixed length, so its `wp` is a fixed stack of substitutions. A loop runs its body once from one state, a thousand times from another and never from a third, and no fixed stack covers all of them. The condition exists all the same; the deeper section "The loop's wp as a fixed point" says what it is.

So for a loop you supply something finite instead: the invariant, a statement about the state that you claim holds every time the loop is about to test its condition. Three small proofs about it give the triple, however many passes a run takes.

:::fold Write something before opening: list the values of tries in one run of the retry loop, from tries = 0 with limit = 3. Which of commit a's five candidates hold at every one of them?
The run passes through `tries` = 0, 1, 2 and 3, and stops at 3, where the test fails. `tries ≤ limit` holds at all four. `tries < limit` fails at 3, the exit. `tries = limit` fails at 0, 1 and 2. `tries = 0` fails at 1, 2 and 3. `True` holds at all four, but at the stop it tells you nothing about 3.
:::

### The loop rule: three obligations

The chapter proves one theorem about loops, `loop_rule`, in `TinyLang`:

```lean
theorem loop_rule {σ : Type} (P inv Q : σ → Prop) (t : σ → Prop) [DecidablePred t] (c : Cmd σ)
    (start : ∀ s, P s → inv s)
    (step : ∀ s, inv s → t s → wp c inv s)
    (finish : ∀ s, inv s → ¬ t s → Q s) :
    Triple P (Cmd.loop (fun s => decide (t s)) c) Q := by
```

Read it aloud. Take a precondition `P`, an invariant `inv`, a postcondition `Q`, a loop condition `t` and a loop body `c`. Three proofs give the triple `P`, `while t do c`, `Q`:

- **`start`**, before the loop: every state that meets `P` meets the invariant.
- **`step`**, on each pass: from every state that meets the invariant and the condition, the body ends in a state that meets the invariant again. It is written with `wp`, so the body, which has no loop inside, goes through the machinery of {{lesson 22-02}}.
- **`finish`**, at the exit: every state that meets the invariant and fails the condition meets `Q`.

`[DecidablePred t]` asks Lean for a way to compute, in any state, whether `t` holds; the loop needs that to run. Square brackets mark an argument you never write: Lean finds it by instance search ({{lesson 02-05}}).

:::lean src=chapters/22-hoare-triples/demos/TinyLang.lean
A condition written as a `Prop` is stored in the program as `decide (…)`, a `Bool`: `search_loop_shape` proves by `rfl` that `search` is the program with `decide` inserted. `loop_rule` takes the `Prop` back out, so `step` and `finish` mention `t s` and `¬ t s`.
:::

:::figure I78 caption="What you're looking at: a while loop as a ring. The condition is a diamond tested before each pass; the invariant is a band round the whole ring. Start enters the ring, step goes round it, finish leaves it." misread="the invariant is the loop condition"

:::fold Write something before opening: why are three proofs enough for every run, however many passes it takes?
Follow one run. `start` puts the invariant in place before the first test. Each pass begins with the invariant and the condition both true, and `step` says the invariant is back when the pass ends. When the test fails at last, the invariant still holds, and `finish` turns the pair into `Q`. The proof of `loop_rule` in `TinyLang` is this argument written as an induction on the budget `fuel`.
:::

:::familiar math
An invariant is an induction hypothesis on the number of passes: `start` is the base case, `step` the induction step, and `finish` the corollary you wanted. Choosing it is the same art as strengthening an induction hypothesis ({{lesson 08-04}}). The postcondition alone is often too weak to survive a pass, and a stronger statement can be the one that goes through, because the step gets to assume it.
:::

Here are the three obligations for the retry loop with `tries ≤ limit` (`demos/RetryInvariant.lean`, the lab's file):

```lean
theorem retry_exact :
    Triple (fun s => s.tries = 0) retryLoop (fun s => s.tries = s.limit) := by
  apply loop_rule _ (fun s => s.tries ≤ s.limit) _ -- @at r0
  · intro s h -- @at r1
    omega
  · intro s hinv ht -- @at r2
    simp only [wp] -- @at r3
    omega
  · intro s hinv ht -- @at r4
    omega
```

`apply loop_rule _ (fun s => s.tries ≤ s.limit) _` names the invariant; the underscores tell Lean to read the precondition and the postcondition off the goal, as with `seq_rule` in {{lesson 22-02}}. It leaves {{fact 22-hoare-triples/demos/RetryInvariant#r0 goals_after}} goals, tagged with the names of the three hypotheses. The start is {{goals 22-hoare-triples/demos/RetryInvariant@r1}}, and `omega` closes it from `h : s.tries = 0`. The step, before and after `simp only [wp]` pushes the assignment through:

:::state 22-hoare-triples/demos/RetryInvariant@r3 both

The finish, where `hinv` and `ht` pin `tries` to `limit`:

:::state 22-hoare-triples/demos/RetryInvariant@r4 after

### The condition is not the invariant

If you picked `tries < limit`, you took the test of the loop for the fact the loop keeps. `demos/ConditionAsInvariant.lean` makes that choice. Its precondition is `tries < limit`, so the start holds. Here is the step after `simp only [wp]`:

:::state 22-hoare-triples/demos/ConditionAsInvariant@c1 after

`hinv` and `ht` are one statement under two names, because the invariant and the condition are the same. The goal asks that one more try stays below the limit, and `omega` refuses:

:::read-the-error 22-hoare-triples/demos/ConditionAsInvariant
- Lean underlines `omega` in the step, on line {{fact 22-hoare-triples/demos/ConditionAsInvariant first_error_line}}: the arithmetic failed, not the rule or the program.
- "A possible counterexample may satisfy the constraints" lists what `omega` could not rule out. `a` stands for `s.tries`, and `↑` (read "cast") moves it from `Nat` into the integers, where `omega` works.
- Read the report with the state: the goal fails exactly when `tries + 1 = limit`, on the last pass. For any value of `tries`, a limit of `tries + 1` makes that pass happen, which is why the counterexample puts no bound on `tries` beyond `a ≥ 0`.
- The fix is a different invariant, not a different tactic: `tries ≤ limit` leaves room for the last pass.
:::

The failure is general. At the exit the condition is false; that is what exit means. The invariant must hold there too, so an invariant that implies the condition cannot hold at any exit: either no run from the precondition stops, or the start or the step fails, as the step does here. A good invariant must not imply the condition, so that it can survive the last pass, and with the failed condition it must give `Q`: `tries ≤ limit` and `¬(tries < limit)` leave only `tries = limit`.

### Two loops, one rule

The rule does not care what the loop computes: here it is on a search and on a sum.

:::two-handed code name="the request-ID search"
`search` from {{lesson 22-01}} scans a batch of request IDs for a key and raises the flag `found` at the first match. Soundness says that a raised flag is right: the cell at `i` holds the key. The invariant is that postcondition itself. It holds after `i := 0, found := false`, because the flag is down. A pass either raises the flag at a matching cell, or moves past a cell that does not match and leaves the flag down.

```lean
theorem search_sound :
    Triple (fun _ => True) search (fun s => s.found = true → readAt s.arr s.i = s.key) := by
  unfold search -- @at s1
  apply seq_rule _ (fun s => s.found = true → readAt s.arr s.i = s.key) _ -- @at s2
  · apply triple_of_wp -- @at s3
    intro s h -- @at s4
    simp only [wp] -- @at s5
    intro hf -- @at s6
    cases hf -- @at s7
  · apply loop_rule _ (fun s => s.found = true → readAt s.arr s.i = s.key) _ -- @at s8
    · intro s h -- @at s9
      exact h -- @at s10
    · intro s hinv ht -- @at s11
      simp only [wp] -- @at s12
      split -- @at s13
      · next hk => -- @at s14
        intro _ -- @at s15
        simpa using hk -- @at s16
      · next hk => -- @at s17
        intro hf -- @at s18
        obtain ⟨_, hnf⟩ := ht -- @at s19
        rw [hnf] at hf -- @at s20
        cases hf -- @at s21
    · intro s hinv ht -- @at s22
      exact hinv -- @at s23
```

The program is an assignment followed by a loop, so `seq_rule` ({{lesson 22-02}}) cuts it in two, with the invariant as the middle condition. `triple_of_wp` proves the first half: after the assignment the flag is `false`, and `cases` closes a goal that assumes `false = true` (no proof of that equation exists, see the fold below). `loop_rule` proves the second half, and its finish is `exact hinv`, because the invariant is the postcondition.
:::

:::two-handed math name="the odd squares"
The sum of the first `n` odd numbers is `n * n`: `1 + 3 + 5 + … + (2n - 1) = n * n`. As a loop: `i := 0; sum := 0; while i < n do (sum := sum + 2 * i + 1; i := i + 1)`. The invariant `i ≤ n ∧ sum = i * i` says that the loop has added the first `i` odd numbers and has not run past `n`.

```lean
theorem oddSum_square : Triple (fun _ => True) oddSum (fun s => s.sum = s.n * s.n) := by
  unfold oddSum -- @at o1
  apply seq_rule _ (fun s => s.i ≤ s.n ∧ s.sum = s.i * s.i) _ -- @at o2
  · apply triple_of_wp -- @at o3
    intro s h -- @at o4
    simp only [wp] -- @at o5
    simp -- @at o6
  · apply loop_rule _ (fun s => s.i ≤ s.n ∧ s.sum = s.i * s.i) _ -- @at o7
    · intro s h -- @at o8
      exact h -- @at o9
    · intro s hinv ht -- @at o10
      simp only [wp] -- @at o11
      grind -- @at o12
    · intro s hinv ht -- @at o13
      grind -- @at o14
```

The first half, after `simp only [wp]`, reads {{goals 22-hoare-triples/examples/OddSquares@o5}}: the arithmetic half, about zeros, has already been computed, and `simp` closes what is left. The step is the identity `i * i + (2 * i + 1) = (i + 1) * (i + 1)`. After `simp only [wp]` it reads {{goals 22-hoare-triples/examples/OddSquares@o11}}. `omega` treats a product of two variables as an unknown number ({{lesson 11-01}}), so `grind` closes it. The finish needs both halves: `i ≤ n` and `¬(i < n)` give `i = n`, and then `sum = i * i` is the claim. Without `i ≤ n` the finish fails, though no run ever passes `n`: the invariant has to say so. A run with `n = 5` returns {{fact 22-hoare-triples/examples/OddSquares#run5 eval}}.
:::

The step of the request-ID search has a branch inside. After `simp only [wp]`, the `if` in the program has become an `if` in the goal:

:::state 22-hoare-triples/examples/SearchSound@s12 after

The first branch reads `True → …`: there the assignment sets `found` to `true`, so the premise `s.found = true` of the invariant became `True`, and `intro _` discards it. The branch carries `decide (…) = true`, the `Bool` form of the condition, and `split` makes one goal per branch. In the first, the cell matches and the flag goes up; `simpa using hk` turns `hk` back into `readAt s.arr s.i = s.key` (`simp only [wp, decide_eq_true_eq]` would remove the `decide` from the goal instead). In the second, the cell does not match, `i` moves on, and the goal asks about the next cell.

:::fold Write something before opening: nothing says the next cell holds the key. How does the second branch close?
It does not need the next cell. The loop condition `ht` says the flag is down, `s.found = false`, so the premise `s.found = true` of the goal is impossible. `rw [hnf] at hf` turns `hf` into `false = true`, and `cases hf` closes the goal: `false` and `true` are different constructors of `Bool`, so no proof of `false = true` exists, and `cases` finds no case to handle.
:::

:::fold Write something before opening: inside the loop half of `search_sound`, some goal names start with `h₂`. Where does that come from?
From `seq_rule`. Its second hypothesis is named `h₂`, so goals coming from the loop half are tagged with it. Right after `apply loop_rule`, the goals read {{goals 22-hoare-triples/examples/SearchSound@s8}}. Here the start and the finish carry the prefix, as `h₂.start` and `h₂.finish`. A tag tells you which hypothesis of which rule a goal is proving.
:::

:::fold Write something before opening: neither branch of the search's step used hinv. Is the invariant doing anything?
Yes, at the finish: `exact hinv` is the whole proof there. In the step, each pass rebuilds the invariant from the condition, because the condition says the flag is down, and a pass either raises it at a matching cell or leaves it down. The retry loop is the usual case: its step needs `hinv`, and `omega` uses it.
:::

### The same three obligations, on your own code

Your `for` loops from chapter 20 have invariants too. `countErrors` from {{lesson 20-05}} counts the server errors in a batch, and step one of that lesson turned it into a fold. `examples/CountErrorsInvariant.lean` gives a fold its own loop rule, with `start`, `step` and `finish`:

```lean
theorem fold_rule (f : Nat → Nat → Nat) (inv : List Nat → Nat → Prop) (Q : Nat → Prop)
    (xs : List Nat) (init : Nat)
    (start : inv xs init)
    (step : ∀ c rest n, inv (c :: rest) n → inv rest (f n c))
    (finish : ∀ n, inv [] n → Q n) :
    Q (xs.foldl f init) := by
```

Here `inv rest n` reads "with the codes `rest` still to read, the count so far is `n`". The invariant for `countErrors` is that the count so far, plus the errors still ahead, is the total:

```lean
theorem countErrors_correct (codes : Array Nat) :
    countErrors codes = errorsIn codes.toList := by
  rw [countErrors_eq_foldl] -- @at e0
  apply fold_rule _ (fun rest n => n + errorsIn rest = errorsIn codes.toList) -- @at e1
    (fun n => n = errorsIn codes.toList)
  · show 0 + errorsIn codes.toList = errorsIn codes.toList -- @at e2
    omega
  · intro c rest n hinv -- @at e3
    simp only [errorsIn] at hinv -- @at e4
    split <;> split at hinv <;> omega
  · intro n hinv -- @at e5
    simp only [errorsIn] at hinv -- @at e6
    omega
```

`apply fold_rule` leaves {{fact 22-hoare-triples/examples/CountErrorsInvariant#e1 goals_after}} goals, the same three as for `Cmd`. The step, after `simp only [errorsIn]`:

:::state 22-hoare-triples/examples/CountErrorsInvariant@e4 after

:::fold Write something before opening: `fold_rule` is proved by induction on the list. Where does the invariant travel from one pass to the next?
In the induction hypothesis. In the `cons` case, `ih` says that from any count `n` with `inv rest n`, the fold over `rest` ends in `Q`. `step` turns `start` into such a count, `f init c`, and `ih` takes it from there; the `nil` case is `finish`. In {{lesson 20-05}}, `foldl_errors` was stated for every starting count `acc`, with the result `acc + errorsIn cs`: the same invariant, read from the other side. Generalizing the accumulator there was choosing an invariant.
:::

### A loop that never stops

The proof of `spin_false` in `demos/SpinForever.lean` uses the invariant `True`:

```lean
theorem spin_false : Triple (fun _ => True) spin (fun _ => False) := by
  apply loop_rule _ (fun _ => True) _
  · intro s _
    trivial
  · intro s _ _
    trivial
  · intro s _ ht
    exact absurd trivial ht
```

:::built-but 22-hoare-triples/demos/SpinForever prompt="The file holds spin_false, a triple with False after spin, and it builds green. What did Lean check, and what does the triple tell you about the result of spin?"
Lean checked the three obligations with the invariant `True`. The start and the step hold, because `True` always holds. The finish asks for `False` from `True` and the failed condition `¬True`, and `¬True` is impossible, so {{name absurd}} closes it. The triple is true and tells you nothing about the result of `spin`, because `spin` has none: no budget is enough (`spin_never`).
:::

A triple in this chapter speaks only about runs that finish: it is the partial correctness of {{lesson 22-02}}. It is silent about runs that never stop, and a loop that never stops meets every triple, even one with `False` after it. Total correctness adds a second promise: every run from a state that meets `P` does stop.

:::figure I2202 caption="What you're looking at: start states that meet P, at the left. Three runs finish in states that meet Q; one run loops and never ends. The triple checks the finished runs only." misread="a proved triple says the program stops"

So `search_sound` would hold just as well for a search that looped forever on some batch. If you need the search to answer, you need the second promise too.

:::deeper
Total correctness adds one obligation: a **measure**, a natural number computed from the state that every pass makes smaller, as `termination_by` asked for in {{lesson 09-03}}. A natural number cannot shrink forever, so the loop stops. For the retry loop the measure is `limit - tries`. For the search it is `arr.length - i`, plus one while the flag is down, since a pass that raises the flag leaves `i` where it is. Program verifiers call such a measure a **variant**. In Dijkstra's terms, as the deeper section of {{lesson 22-02}} said, this chapter's `wp` is the weakest liberal precondition; total correctness is his plain weakest precondition.
:::

:::deeper The loop's wp as a fixed point
The loop's line of `wp` is a real condition, even if no fixed stack of substitutions computes it. Write F(X) for the condition "if the test holds, `wp body X`; if not, `Q`". A state meets the loop's weakest liberal precondition exactly when it meets F of it: one more pass, or the exit. It is the greatest such condition, the greatest fixed point of F. An invariant I with its `step` and `finish` obligations satisfies I ⊆ F(I), a post-fixed point, and every post-fixed point lies inside the greatest fixed point. So `loop_rule` is fixed-point induction, the same move as the strengthened induction hypothesis of {{lesson 08-04}}: you cannot compute the set, so you name one inside it that you can check.
:::

:::paper
The request-ID search is sound. Let I be the statement "if the flag is up, the cell at index i holds the key". Before the loop the flag is down, so I holds. Take a pass that starts with I, with i inside the array and the flag down. If the cell at i holds the key, the pass raises the flag, and I holds because that cell holds the key. Otherwise the pass increases i and leaves the flag down, and I holds because its premise is false. So I holds after every pass. When the loop stops, I still holds, and I is the claim.
:::

:::not-proved scope=system
`search_sound` is about `search`, a value of the chapter's `Cmd` model, run by `exec` over a `List Nat`. It says nothing about whether the search stops, how long it takes or how much memory it uses; the budget `fuel` bounds nesting depth, not time or cost. It does not cover the service's real search, written in another language, or another process changing the batch during the scan. Axioms used: {{fact 22-hoare-triples/examples/SearchSound axioms}}.
:::

:::from-code
An invariant is the comment `// invariant: …` at the top of a loop, made checkable. An `assert` before each test checks it on the runs you try; `loop_rule` checks it on every run that finishes, without running any. Program verifiers ask for this annotation on every loop and check it at the same three places: on entry, on each pass and at the exit.
:::

:::from-math
Floyd (1967) attached assertions to the edges of a flowchart, and Hoare (1969) wrote the rule for `while` as {I ∧ b} c {I} ⟹ {I} while b do c {I ∧ ¬b}. `loop_rule` is that rule with the rule of consequence applied on both sides: `start` is P ⇒ I, and `finish` is I ∧ ¬b ⇒ Q.
:::

## IN YOUR EDITOR

Open `chapters/22-hoare-triples/examples/SearchSound.lean` and put the cursor at the end of line {{fact 22-hoare-triples/examples/SearchSound#s11 line}}, the `intro s hinv ht` that opens the step. The Infoview shows:

:::state 22-hoare-triples/examples/SearchSound@s11 after

Move down one line, past `simp only [wp]`, and compare: the `wp` of the branch has turned into an `if` whose two sides are the two cases of the step. Then check this lesson's exercises from the repository root:

```sh
./prove check 22-03
```

To check the worked file on its own, run `./prove check chapters/22-hoare-triples/examples/SearchSound.lean`. You should see:

:::expected 22-hoare-triples/examples/SearchSound

## PRACTICE

**Warm-up** (`22-03-ex1`): a worker drains a queue of jobs. The invariant `pending + done = total`, the start and the finish are written for you; prove the step.

**Core, code** (`22-03-ex2`): the counting job of `22-01-ex2` comes back. Prove that its count of slow requests never exceeds the size of the batch. You choose the invariant.

**Core, math** (`22-03-ex2m`): a loop adds `1 + 2 + … + n`. Prove Gauss's closed form, `2 * t = n * (n + 1)`. You choose the invariant; its step multiplies two variables.

Do either Core variant; both count.

**Read the proof state** (`22-03-st`, off the clock): a teammate's invariant for an upload loop fails one obligation. Read their attempt in the editor, name the obligation, copy a hypothesis as Lean prints it, say what the invariant is missing, then prove the triple they stated.

:::exercises

## EXPLAIN IT

Open `chapters/22-hoare-triples/NOTES.md` (run `./prove notes 22` first if it does not exist yet) and answer the three prompts under 22-03, about the Core exercise you did (`22-03-ex2` or `22-03-ex2m`).

Compare your answers with "22-03 check your explanation" in `chapters/22-hoare-triples/HINTS.md`.

## CARDS

```card
id: 22-03-a
q: Name the three obligations of the loop rule, and where each one sits in a run of the loop.
a: `start`, before the loop: the precondition gives the invariant. `step`, on each pass: the invariant and the condition give the invariant again after the body. `finish`, at the exit: the invariant and the failed condition give the postcondition.
```

```card
id: 22-03-b
q: Checking `demos/ConditionAsInvariant.lean`, Lean prints "omega could not prove the goal: a possible counterexample may satisfy the constraints", then `a ≥ 0` with `a := ↑s.tries`. An assistant summarises: "omega says `tries < limit` is false for every value of tries." Is the summary accurate?
a: No. Read the report with the state: the goal fails exactly when `tries + 1 = limit`, on the last pass, and holds on every earlier pass. For any value of `tries`, a limit of `tries + 1` makes that pass happen, which is why the counterexample puts no bound on `tries` beyond `a ≥ 0`. The invariant `tries < limit` fails to survive the last pass; `tries ≤ limit` does survive it.
```
