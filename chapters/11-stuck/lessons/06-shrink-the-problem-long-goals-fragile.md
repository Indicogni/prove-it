---
id: 11-06
title: "Shrink the problem: long goals, fragile names and the minimal working example"
minutes: 37
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [trace_state, rename_i, set_option (pp)]
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 11-stuck/demos/DaggerNames
figures: [I155]
recall: [04-01-b, 10-01-b, 11-05-a|08-04-a]
skills: [reading-goals, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: the dagger in a name ({{lesson 04-01}}), two `simp` lemmas that undo each other ({{lesson 10-01}}), and proving more to make an induction step go through ({{lesson 11-05}}, or {{lesson 08-04}}, where generalizing the accumulator was the same move).

Two ideas of this chapter recur below. A **helper lemma** is a fact about one piece of a goal, proved on its own and used by name (on the core paths, {{lesson 11-04}}). **Strengthening the statement** means proving more, so that what an induction hands back at each step is enough ({{lesson 11-05}}, or the generalizing of {{lesson 08-04}} on the express path).

## COMMIT

Two names for the same function, and two lemmas that rewrite each into the other, both proved by `rfl` (`demos/LoopLimits.lean`):

```lean
/-- Two times `n`. -/
def double (n : Nat) : Nat := 2 * n

/-- Two times `n`, under a second name. -/
def twice (n : Nat) : Nat := 2 * n

/-- `double` may be rewritten to `twice`. -/
theorem double_eq_twice (n : Nat) : double n = twice n := rfl

/-- `twice` may be rewritten to `double`. -/
theorem twice_eq_double (n : Nat) : twice n = double n := rfl
```

A **limit** is a bound Lean sets on its own work, so that a runaway computation stops with a message instead of running forever.

```commit
id: a
kind: choice
prompt: `simp only [double_eq_twice, twice_eq_double]` fails with "maximum recursion depth has been reached / use `set_option maxRecDepth <num>` to increase limit". A teammate raises that limit to 5000. What happens?
choice: x | It passes: the rewriting needed more room than the default gives. | misc=M77
choice: z | It passes: with more room, `simp` sees that the rules undo each other and stops. | misc=M44
choice: y | The same error at 5000: each rule undoes the other. | correct
feedback: x | More room helps work that ends. This rewriting never ends: `double_eq_twice` turns `double n` into `twice n`, and `twice_eq_double` turns it back, forever. A higher limit only moves the point where Lean stops it.
feedback: y | Right. The reveal shows the message at the higher limit.
feedback: z | `simp`'s loop check does flag the pair: read the warnings above the error, which name both lemmas. But it only warns, and keeps rewriting until the recursion limit stops it, so more room changes nothing.
```

`induction n` without `with` gives the new variable and the induction hypothesis no names you chose. `%` is read "mod": `t % 2` is the remainder when `t` is divided by 2.

```commit
id: b
kind: choice
prompt: In a proof about the ticket machine of 11-01, after `induction n` (no `with`), the Infoview shows the hypothesis `a✝ : ticket n✝ % 2 = 0`. The next line is `have h := a✝`. What does Lean do?
choice: y | It refuses the line: no line can type a name with a dagger. | correct
choice: x | It accepts the line: `a✝` is the name the Infoview gives that hypothesis. | misc=dagger-is-name
choice: z | It accepts the line if you enter the dagger as `\dag`, so that the name matches exactly. | misc=dagger-typed-as-dag
feedback: x | The Infoview shows `a✝` so that you can tell the hypotheses apart. The dagger says the name is inaccessible: Lean will not let a line refer to it.
feedback: y | Right. {{lesson 04-01}} met the same dagger on `x✝`; REASON shows four ways to give the hypothesis a name first.
feedback: z | However you enter the symbol, `✝` is not part of any name a line can write. The hypothesis needs a name you choose: `rename_i`, `case`, `next` or `with`.
```

## LAB

:::lab proof-theater model=11-stuck/demos/DaggerNames caption="What you're looking at: one claim about the ticket machine, proved twice by induction with no names given. The first proof prints the state before rename_i, the second after. Step through and watch the names."
The ticket machine prints 0, 2, 4, … The claim is that every ticket is even: `ticket n % 2 = 0`. Two tactics in this file are new. `trace_state` changes nothing in the proof: it copies the current state into Lean's messages, the output listed under the file, where the comment above each theorem pins it. `rename_i k ih` gives names to the hypotheses whose names have a dagger. Before you step past `induction n`, write down the names you expect the second case to show.
:::

:::reveal a
The same error at the higher limit. `demos/LoopLimits.lean` pins both runs with `#guard_msgs`; this is the second one, with the limit raised to 5000:

```lean
/--
warning: Possibly looping simp theorem: `double_eq_twice`

Note: Possibly caused by: `twice_eq_double`

Hint: You can disable a simp theorem from the default simp set by passing `- theoremName` to `simp`.
---
warning: Possibly looping simp theorem: `twice_eq_double`

Note: Possibly caused by: `double_eq_twice`

Hint: You can disable a simp theorem from the default simp set by passing `- theoremName` to `simp`.
---
error: Tactic `simp` failed with a nested error:
maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
set_option maxRecDepth 5000 in
example (n : Nat) : double n = 2 * n := by
  simp only [double_eq_twice, twice_eq_double]
```

Read the warnings above the error: `simp` names the two lemmas that may loop. The fix is to remove one of them, not to raise the limit:

```lean
/-- The loop removed: one direction is enough. -/
theorem double_eq (n : Nat) : double n = 2 * n := by
  simp only [double_eq_twice]
  rfl
```
:::

:::misconception M77 src=chapters/11-stuck/demos/LoopLimits.lean
"Raise the limit" is advice Lean prints at any limit: the error's advice is the same for a loop and for long work that would end. Read the warnings above it first. For a loop, more room changes nothing. For work that does end, more room hides the real cost and often a better proof. REASON shows both cases.
:::

:::reveal b
Lean refuses the line. {{lesson 04-01}} found the same with `x✝`, and `demos/DaggerTyped.lean` shows it for this proof:

{{output 11-stuck/demos/DaggerTyped}}

The parser cannot read `✝` as part of a name and stops there; what it did read, `a`, names nothing. The hypothesis exists; only its name is out of reach.
:::

## REASON

Sometimes you cannot even read what is stuck: a name will not type, the goal fills the screen, a limit stops the work, or you need someone else's eyes. Figure I58 of 11-01 marks a side exit you can take at any point: shrink the problem. This lesson gives four tools, each on a small example of its own: names on the ticket machine's parity proof, restating on the ticket step and the refund tower, limits on a loop and on the 2000th ticket, and a minimal example from 11-01's stuck refund.

### Names you cannot type

If you picked "it accepts the line", you read the Infoview's `a✝` as a name. It is a label. When a tactic makes a hypothesis you did not name, Lean invents a name and marks it **inaccessible** with the dagger `✝` (read "dagger"): shown so you can tell hypotheses apart, refused when a line types it.

Every ticket should be even. Here is the lab's first proof (`demos/DaggerNames.lean`):

```lean
theorem ticket_even (n : Nat) : ticket n % 2 = 0 := by
  induction n
  · rfl
  · trace_state -- @at d1
    rename_i k ih -- @at d2
    show (ticket k + 2) % 2 = 0 -- @at d3
    omega
```

At the `trace_state` line, the state of the step is:

:::state 11-stuck/demos/DaggerNames@d1 after

`n✝` is the number before the step and `a✝` the induction hypothesis: the claim for `n✝`. `rename_i k ih` names them `k` and `ih`:

:::state 11-stuck/demos/DaggerNames@d2 after

Four ways give names, and they do the same job:

- `induction n with | zero => … | succ k ih => …` names them where they are made (chapter 08);
- `case succ k ih => …` names them as you enter a case by its name (05-04);
- `next k ih => …` names them as you enter the next case, whatever its name (05-04);
- `rename_i k ih`, new today, names the last inaccessible hypotheses, in the order the Infoview lists them: the move for daggers that someone else's proof, or a tactic, left behind.

A proof that uses `ih` without ever naming it fails (`demos/DaggerUnknown.lean`):

:::read-the-error 11-stuck/demos/DaggerUnknown
- Lean underlines `ih` in `have h := ih`, on line {{fact 11-stuck/demos/DaggerUnknown first_error_line}}.
- "Unknown identifier `ih`" means that nothing in scope has that name: no hypothesis, no variable, no definition. The hypothesis is there, under the name `a✝`.
- The cause is earlier, at `induction n`: without `with`, nothing ever gave the name `ih`.
- The fix: `induction n with` and name both cases, or `rename_i k ih` as the first line of the step.
:::

A name matters when a line writes the hypothesis: `have h := ih`, `exact … ih`, `rw [ih]`. `omega` reads every hypothesis in the context, named or not; the next line you write may not.

:::fold Write something before opening: `trace_state` changes nothing in the proof. Why have it at all?
The Infoview shows the state only where your cursor is, and only on your screen. `trace_state` puts the state into Lean's messages: the Infoview's messages panel shows it, `#guard_msgs` pins it as in this lesson's files, and you can copy it into a question. A state in a message is evidence someone else can read without running your file.
:::

### Restate the goal

A goal is long when you unfolded more than the step needs. `show` (04-04) replaces the goal by the form you write, after checking that the two are definitionally equal ({{lesson 11-03}}). Then a helper lemma about one layer does the work.

:::two-handed math name="the ticket parity"
The ticket parity's step has the same shape at a small size. The goal is about `ticket (k + 1)`, and `ih` about `ticket k`. `show` writes one step of the machine and no more:

```lean
theorem ticket_even' (n : Nat) : ticket n % 2 = 0 := by
  induction n
  · rfl
  · rename_i k ih -- @at e1
    trace_state -- @at e2
    show (ticket k + 2) % 2 = 0
    omega
```

Now the goal speaks about `ticket k`, the same unknown as `ih`, and `omega` finishes.
:::

:::two-handed code name="the refund tower"
Three refunds in a row: `refundFixed` adds one refund without passing the cap, and `refundAll` applies a list of them (on the core paths, from {{lesson 11-01}} and {{lesson 11-04}}). `examples/RefundTower.lean` unfolds only `refundAll`, by writing the goal it wants, and keeps each refund closed:

```lean
theorem three_refunds (balance a b c : Nat) :
    refundAll 100 balance [a, b, c] ≤ 100 := by
  show refundFixed (refundFixed (refundFixed balance a 100) b 100) c 100 ≤ 100 -- @at s1
  exact refundFixed_le_cap (refundFixed (refundFixed balance a 100) b 100) c 100 -- @at s2
```

`refundFixed_le_cap` (on the core paths, the lemma {{lesson 11-04}} extracted; here it is in the file, proved) assumes nothing about the balance before the refund, so one use, on the outermost refund, closes the goal: whatever the inner refunds produced, the last one ends within the cap.
:::

After `show`, the ticket step and the refund tower read:

:::state 11-stuck/demos/DaggerNames@d3 after

:::state 11-stuck/examples/RefundTower@s1 after

What the refund tower avoids: `demos/LongGoal.lean` unfolds every definition at once, with `simp only [refundAll, refundFixed]`, and leaves every `if` inside the ones before it:

<!-- lint-allow: long-goal reason=the lesson shows the long goal that its show restatement then avoids -->
:::state 11-stuck/demos/LongGoal@s1 after

Restate the hypotheses too. `demos/RestateEven.lean` defines `isEven n : Prop := n % 2 = 0`. Restating only the target after `intro h` leaves `h : isEven n`, and `omega` does not look inside definitions (`demos/RestateTarget.lean`):

{{output 11-stuck/demos/RestateTarget}}

The report knows nothing about `n % 2`: it never read `h`. Restate the whole goal, the hypothesis included:

```lean
/-- The whole goal restated, the hypothesis included. -/
theorem even_add_two (n : Nat) : isEven n → isEven (n + 2) := by
  show n % 2 = 0 → (n + 2) % 2 = 0 -- @at w1
  omega -- @at w2
```

A restatement that says something else is refused by `show` itself (`demos/RestateWrong.lean`):

{{output 11-stuck/demos/RestateWrong}}

:::lean src=chapters/11-stuck/demos/RestateEven.lean
`show t` succeeds only when `t` and the goal are definitionally equal: the same after unfolding definitions and computing. It never changes what is to be proved.
:::

:::deeper
**Hidden arguments.** Sometimes two statements print almost the same and Lean says they do not match. The printer hides arguments Lean fills in for you: the type, and the **instance** that says how to do an operation for that type (an instance is a piece of code Lean finds by type, here the one that says what a numeral means for `Nat`). `demos/ExplicitView.lean` offers a fact about the list `[1, 2]` of natural numbers for the same-looking list of integers:

```lean
/--
error: Type mismatch
  h
has type
  1 ∈ [(1 : Nat), 2]
but is expected to have type
  1 ∈ [(1 : Int), 2]
-/
#guard_msgs in
example (h : (1 : Nat) ∈ [1, 2]) : (1 : Int) ∈ [1, 2] := by
  exact h
```

Here the default message already marks the difference, `(1 : Nat)` against `(1 : Int)`, as it often does. `set_option pp.explicit true in`, put before a command, is the fallback when two sides print the same: it prints every hidden argument. `@` marks a function with every argument written out, and `OfNat.ofNat … (nat_lit 1)` is how a numeral such as `1` is stored:

```lean
/--
error: Type mismatch
  h
has type
  @Membership.mem Nat (List Nat) (@List.instMembership Nat)
    (@List.cons Nat (@OfNat.ofNat Nat (nat_lit 1) (instOfNatNat (nat_lit 1)))
      (@List.cons Nat (@OfNat.ofNat Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) (@List.nil Nat)))
    (@OfNat.ofNat Nat (nat_lit 1) (instOfNatNat (nat_lit 1)))
but is expected to have type
  @Membership.mem Int (List Int) (@List.instMembership Int)
    (@List.cons Int (@OfNat.ofNat Int (nat_lit 1) (@instOfNat (nat_lit 1)))
      (@List.cons Int (@OfNat.ofNat Int (nat_lit 2) (@instOfNat (nat_lit 2))) (@List.nil Int)))
    (@OfNat.ofNat Int (nat_lit 1) (@instOfNat (nat_lit 1)))
-/
#guard_msgs in
set_option pp.explicit true in
example (h : (1 : Nat) ∈ [1, 2]) : (1 : Int) ∈ [1, 2] := by
  exact h
```

Compare the explicit forms from the left: the first argument that differs, `Nat` against `Int` in `@Membership.mem`, is the cause.
:::

### Limits are not fixes

Two limits matter here. The **recursion depth** (`maxRecDepth`) bounds how deeply nested Lean's work may go; **heartbeats** (`maxHeartbeats`) count the work done on one declaration, in a unit that does not depend on your machine's speed. At a limit, Lean cannot know whether more room would help, so it suggests raising the limit, and two cases look the same.

**A loop never finishes.** Commit a was one. Find the loop instead: the warnings name the lemmas that may loop, and `simp?` (10-01) lists what `simp` used. Remove one direction.

**Finite but large work finishes with more room.** Back to the ticket machine: `demos/RaisedLimit.lean` computes the 2000th ticket by unfolding the machine 2000 times:

```lean
/--
error: Tactic `simp` failed with a nested error:
maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : ticket 2000 = 4000 := by
  simp only [ticket]
```

With the limit raised, the same line finishes:

```lean
/-- The same unfolding, with the limit raised: it finishes. -/
theorem ticket_2000_raised : ticket 2000 = 4000 := by
  set_option maxRecDepth 100000 in
  simp only [ticket]
```

It builds, but the option hides the cost from the next reader, and the proof covers one ticket. The same file has another route:

```lean
/-- A different route: the general fact, proved once for every `n`. -/
theorem ticket_eq (n : Nat) : ticket n = 2 * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    show ticket k + 2 = 2 * (k + 1)
    omega

/-- The 2000th ticket, from the general fact. -/
theorem ticket_2000 : ticket 2000 = 4000 := by
  rw [ticket_eq]
```

No limit is raised, and `ticket_eq` covers every ticket: the usual answer to large work is a lemma.

`set_option maxHeartbeats 0` turns the heartbeat cap off. It does nothing for a loop that stops at the recursion limit: `demos/LoopLimits.lean` pins commit a's loop with the cap off, and the message is the one the reveal showed. For finite work it hides the cost. The course's checks flag `set_option` in every exercise (`./prove check 11-ai1` shows the warning) and refuse it in gates.

:::deeper
**The heartbeat message.** `demos/HeartbeatBudget.lean` sets a budget far below Lean's default, on purpose, to show the message on finite work:

```lean
/--
error: Tactic `simp` failed with a nested error:
(deterministic) timeout at `simp`, maximum number of heartbeats (200) has been reached

Note: Use `set_option maxHeartbeats <num>` to set the limit.

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
set_option maxHeartbeats 200 in
example : total (countDown 100) = 4950 := by
  simp only [countDown, total]

set_option maxHeartbeats 2000 in
/-- The same proof with ten times the budget. -/
theorem total_countDown_100 : total (countDown 100) = 4950 := by
  simp only [countDown, total]
```

"Deterministic" means the count, not the clock.
:::

### The minimal working example

When none of this helps, ask, with a **minimal working example** (MWE): the smallest file that fails the same way as yours and runs on its own ("working" means it runs, not that it succeeds).

:::figure I155 caption="What you're looking at: four frames. A long file whose last proof fails; the parts that step does not use crossed out; the stuck goal lifted into a small standalone example; and that example checked before you share it." misread="more context helps the helper"

The recipe:

1. Copy the file to a scratch file. Work on the copy.
2. Delete everything the failing step does not use: other theorems, lemmas, definitions, and imports it does not need. After each deletion, run it again.
3. State the stuck goal as its own `example`, with exactly the hypotheses Lean shows at the failing step.
4. Replace your definitions by the smallest ones that still fail, or drop them when the stuck goal no longer mentions them.
5. Check that it fails the same way, on its own, with no imports beyond what it needs.
6. Add `trace_state` before the failing step, and write down the Lean version and the full message. This course's Lean is {{version lean}}.
7. Run it at live.lean-lang.org (the playground's current Lean) and say which version you used.

The stuck refund of 11-01 failed at its first `omega` here:

:::state 11-stuck/demos/FourStuck@a3 before

As an MWE it is `demos/RefundMwe.lean`, a file with no imports and no definitions:

```lean
example (balance amount cap : Nat) (h : balance ≤ cap) (hc : amount ≤ cap) :
    balance + amount ≤ cap := by
  trace_state -- @at m1
  omega -- @at m2
```

It fails with 11-01's message, the same constraints in the same order:

{{output 11-stuck/demos/RefundMwe}}

Open it in your browser: {{live 11-stuck/demos/RefundMwe}}

Making the file answered the question: with `refund` gone, nothing bounds `balance + amount` by `cap`, as 11-01's `refund 80 50 100` showed. Shrinking often shows the cause before anyone else reads it.

Where to ask: the [Lean Zulip](https://leanprover.zulipchat.com), the community's chat; its page on [minimal working examples](https://leanprover-community.github.io/mwe.html) gives the same advice. Never paste code you may not share, such as your employer's code or unpublished research ({{lesson 00-05}}): an MWE in made-up names is enough.

:::fold Write something before opening: a teammate sends you their whole project and says "the proof at the bottom fails". What do you ask them for?
The stuck state and the message, as text, and a file that fails the same way on its own. With the whole project you must first find the failing step, then work out which of the many definitions above it matter. With an MWE you read one goal and its hypotheses. The person who knows the project is the fastest at removing what does not matter.
:::

:::paper
The ticket parity, on paper. Claim: for every `n`, the `n`-th ticket is even. By induction on `n`. The first ticket is 0, which is even. If the `k`-th ticket is even, the next is that ticket plus 2, which is even too. In Lean, a line that writes the hypothesis needs a name for it, which `rename_i k ih` supplies; `omega` reads every hypothesis, named or not.
:::

:::not-proved
`ticket_even` says that every ticket of this definition is even; its axioms are {{fact 11-stuck/demos/DaggerNames axioms}}. It says nothing about a real ticket machine, or about a version of `ticket` someone changes later. `three_refunds` in the refund tower covers three refunds under a cap of 100, not a list of any length (on the core paths, {{lesson 11-04}} proves that). An MWE proves nothing at all: it reproduces a failure. That it fails the same way as your file is a check you make, not a theorem.
:::

:::from-code
An MWE is a minimal reproduction for a bug report: the shortest program that shows the bug, with the version and the full error, and nothing from your codebase. `trace_state` is logging the state at the point of failure.
:::

:::from-math
On paper, a question to a colleague often leaves out a hypothesis you were using without noticing. Lean's state at the failing step does not: it is everything the step has. Send it as text, from `trace_state`, and say what you tried.
:::

## IN YOUR EDITOR

Open `chapters/11-stuck/demos/DaggerNames.lean` and put the cursor at the end of the `trace_state` line of the first proof (line {{fact 11-stuck/demos/DaggerNames#d1 line}}). The Infoview shows the state, and the messages list shows the same text that `trace_state` printed:

:::state 11-stuck/demos/DaggerNames@d1 after

Now delete the `rename_i k ih` line below it, read what Lean reports at the `show` line, and compare it with the read-the-error block of this lesson. Put the line back.

Run this lesson's checks from the repository root:

```sh
./prove check 11-06
```

Each exercise reports "starter state" until you fill its GAPs. Then check the MWE on its own; it is meant to fail, and it fails the way 11-01's refund did:

```sh
./prove check chapters/11-stuck/demos/RefundMwe.lean
```

:::expected 11-stuck/demos/RefundMwe

## PRACTICE

**Warm-up** (`11-06-ex1`, about 5 minutes): an induction with dagger names. Name them with `rename_i`, then pass the induction hypothesis to a supplied lemma by its new name. In the browser: {{live 11-stuck/exercises/06-ex1-name-the-daggers/NameTheDaggers}}

**Core, code** (`11-06-ex2`, about 10 minutes): a playlist builder whose lemma about one track, unlike the refund's, needs a hypothesis. Prove a claim about four tracks without reading the tower of `if`s, then about any list. In the browser: {{live 11-stuck/exercises/06-ex2-the-playlist-tower/PlaylistTower}}

**Core, math** (`11-06-ex2m`, about 8 minutes): parity written with course definitions that `omega` cannot see inside. Restate each goal with `show`. In the browser: {{live 11-stuck/exercises/06-ex2m-restate-the-goal/RestateTheGoal}}

Do either Core variant; both count.

**Read the proof state** (`11-06-st`, off the clock): which names in a printed state a line can type.

:::exercises

## EXPLAIN IT

Open `chapters/11-stuck/NOTES.md` (run `./prove notes 11` first if it does not exist yet) and answer the three prompts under 11-06, about the Core exercise you did (`11-06-ex2` or `11-06-ex2m`). Say what you restated, and which lemma or tactic did the work after the restatement.

Compare your answers with "11-06 check your explanation" in `chapters/11-stuck/HINTS.md`.

## CARDS

```card
id: 11-06-a
q: A tactic fails at a resource limit and the message suggests raising it. What do you check first?
a: Whether the work is a loop (raising the limit changes nothing; read the warnings, find and remove the loop) or finite but large (a lemma usually removes the need). `set_option` is flagged in exercises and refused in gates.
```

```card
id: 11-06-b
q: What goes into a minimal working example?
a: Only what the failing step needs, as a standalone file that fails the same way, with the Lean version and the full message.
```
