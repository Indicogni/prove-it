---
id: 42-01
title: Stable and fast proofs
minutes: 42
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [repeat, iterate]
constructs: [diagnostics, profiler, maxHeartbeats]
requires: [11-06]
lens: both
lab: proof-theater
lab_model: 42-proof-engineering/demos/BrittleOnV2#two_charges_bound
figures: [I119, I4253, I164]
recall: [10-01-a, 10-01-b, 11-06-a]
skills: [evidence, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `simp [l]` uses beside `l` and what `simp only [l]` uses ({{lesson 10-01}}), why two `@[simp]` lemmas that undo each other loop ({{lesson 10-01}}), and what to check first when a tactic stops at a limit ({{lesson 11-06}}). The first and the last carry this lesson: one is about what a proof depends on, the other about how much work it costs.

## COMMIT

Think of a textbook. Your homework cites a numbered lemma and "the rules in the index". A new edition keeps every theorem true, but renumbers the lemmas and changes the index, and your citations now point somewhere else. Lean proofs live with the same risk. Three words for it:

- A **library** is a collection of definitions and theorems that other files import and use.
- A **version** is one published state of a library: version 1, then version 2 with some changes.
- A **client** is a file that uses a library, here a file whose proofs cite its lemmas.

A proof that passes today can fail tomorrow with its statement and its text unchanged, because something it depends on moved. This lesson finds what moved, and writes proofs that survive it, at a cost you can measure.

<!-- lint-allow: number reason="version 1" and "version 2" name library releases; they are not counts -->
A small library models a usage quota: a client may use up to `limit` units, and `used` counts what it has used. Here are its two operations and two lemmas, as version 1 ships them (`demos/QuotaHook.lean`). `-` on `Nat` is truncated subtraction: it stops at zero. `@[simp]` in front of a theorem is read "tagged simp": it puts the lemma in the **simp set**, the lemmas a bare `simp` rewrites with ({{lesson 10-01}}).

```lean
/-- Units left before the limit (0 once the limit is passed). -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

@[simp] theorem charge_charge (a b : Nat) (q : Quota) :
    charge b (charge a q) = charge (a + b) q := by
  simp only [charge, Nat.add_assoc]

@[simp] theorem remaining_charge (n : Nat) (q : Quota) :
    remaining (charge n q) = remaining q - n := by
  simp only [remaining, charge]
  omega
```

A client of the library proved that two charges take at most `a + b` off what remains:

```lean
theorem two_charges_bound (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge b (charge a q)) + a + b := by
  simp
  omega
```

```commit
id: a
kind: choice
prompt: Version 2 of the quota library changes one thing in the library. The proof `simp` then `omega` now fails, and Lean underlines the `omega` line. Which line depends on something the library controls, and so is the line to change?
choice: x | The `omega` line: it is the line Lean underlines. | misc=error-line-is-cause
choice: w | Neither: the proof passed against version 1, so it is finished. | misc=M69
choice: y | The `simp` line: the goal it leaves depends on the library's tags. | correct
choice: z | The `omega` line: `simp` is safe, so add a `have` with what `omega` lacks. | misc=M44
feedback: x | Lean reports a failure where it happens, which is not always where it was caused. `omega` worked on the goal it was given, and that goal came from the line above.
feedback: w | It was finished against version 1. A proof passes against one version of what it depends on, and the next version is a new check.
feedback: y | Right. The LAB shows the goal `simp` leaves against version 2, and the reveal compares it with version 1's.
feedback: z | A `have` above `omega` could repair this one goal, but `omega` would still depend on whatever `simp` leaves, and the next change of tags moves that goal again. `simp` only rewrites with true lemmas, yet which lemmas it uses is the library's choice.
```

A heartbeat ({{lesson 11-06}}) is Lean's unit of counted work, and `set_option maxHeartbeats N in` caps the work one declaration may use.

```commit
id: b
kind: choice
prompt: On your laptop, a proof runs out of budget under `set_option maxHeartbeats 400 in`. You run the same file, with the same Lean and the same cap, on a machine twice as fast. What happens?
choice: y | It passes: the faster machine does more work before the cap. | misc=budget-is-time
choice: x | It runs out of budget in the same way. | correct
choice: z | It passes on some runs and not on others, as the machine's load varies. | misc=budget-is-time
choice: w | It runs out; set the cap to 0 there and the proof is fixed. | misc=M77
feedback: y | A faster machine finishes the same work sooner, but the cap counts work, not time. The same work hits the same cap.
feedback: x | Right. The reveal says what a heartbeat counts.
feedback: z | The count does not depend on what else the machine is doing; it depends on what Lean does with this file.
feedback: w | The proof runs out of budget the same way, yes. A cap of 0 removes the limit; the work is still there, and it grows with the next larger input.
```

## LAB

<!-- lint-allow: number reason="version 1" and "version 2" name library releases; they are not counts -->
:::lab proof-theater model=42-proof-engineering/demos/BrittleOnV2#two_charges_bound caption="What you're looking at: the client proof against version 2, step by step. Watch the goal the simp step leaves, then where the error appears."
In this file `remaining_charge` is not tagged `@[simp]`: it is version 2. Before you step past `simp`, write down the goal you expect it to leave. Then step to `omega` and read its message.
:::

Against version 1 the same proof passes. The hook file holds both versions, with the version 2 failure pinned under `#guard_msgs`, so the file as a whole passes. Check it from the repository root:

```sh
./prove check chapters/42-proof-engineering/demos/QuotaHook.lean
```

:::expected 42-proof-engineering/demos/QuotaHook

Here "pass" means that Lean printed exactly the pinned error, no more and no less: the failure is part of what the file checks.

:::reveal a
<!-- lint-allow: number reason="version 1" and "version 2" name library releases; they are not counts -->
The `simp` line. Against version 1, `simp` rewrites with both lemmas and leaves {{goals 42-proof-engineering/examples/TwoChargesOnV1@a1}}, a statement about one unknown number, `remaining q`, which `omega` proves. Against version 2, `remaining_charge` is not in the simp set; `simp` merges the charges and stops, leaving {{goals 42-proof-engineering/demos/BrittleOnV2@b1}}. `simp` made progress, so it reports nothing. `omega` then fails on a goal it cannot read, and Lean underlines `omega`.
:::

:::reveal b
It runs out in the same way. Lean's declaration of the option says that a heartbeat is a number of small memory allocations, counted in thousands (`maxHeartbeats` in `src/lean/Lean/CoreM.lean` of the pinned toolchain). Allocations are work, not time: the same Lean, the same file, the same options and the same way of running it give the same count on any machine, fast or slow, busy or idle. REASON's section on cost shows the budget failing and the fix.
:::

## REASON

### What a proof depends on

If you picked an `omega` answer, you read the underline as the cause; if "neither", you read a proof that passed once as finished. The line whose behaviour changed reported nothing.

The quota is a structure with two fields (`demos/QuotaHook.lean`):

```lean src=chapters/42-proof-engineering/demos/QuotaHook.lean lines=12-15
```

`⟨u, l⟩` is the quota `Quota.mk u l`, whose `used` is `u` and whose `limit` is `l`, in field order. `q.charge n` is `charge n q`, looked up in the namespace of `q`'s type; this lesson's demos write `charge n q`, {{lesson 42-02}} and the exercises `q.charge n`.

A proof depends on more than its statement, and authors change those other things in releases they call compatible:

- A **fragile** proof breaks when the library changes in a way its authors consider compatible, or breaks far from the cause.
- A **stable** proof keeps passing, or fails at the line that names the change.

| What the proof depends on | What changes it | How a fragile proof breaks | The stable form |
|---|---|---|---|
| the simp set | a lemma tagged or untagged | a `simp` in the middle leaves another goal; a later line fails | `simp only […]` from `simp?`, or `simp` only as the last line |
| a lemma's name | a rename | an error inside a search or a `repeat`, far from the name | cite it by name in a step that fails on its own line: the warning, then the error, lands there ({{lesson 42-04}}) |
| a type's constructors | a new constructor | bullets line up with the wrong cases | named alternatives, or one proof text for every case (`<;>`) |
| names Lean invents | any change in the tactic that made them | `rename_i` names the wrong hypothesis | names given where the hypothesis is made |
| the work budget | a new toolchain, a bigger input | a timeout where it used to pass | a lemma for every `n`, measured with a margin |

:::figure I119 caption="What you're looking at: one client proof run against two library versions. The fragile form fails one line below its cause; the stable form names its lemmas and passes, or fails where it names them." misread="a passing proof is finished"

### Terminal and non-terminal simp

A **terminal** `simp` closes its goal. A **non-terminal** `simp` leaves a goal for the next tactic, shaped by every `@[simp]` lemma in scope, which the library decides.

:::read-the-error 42-proof-engineering/demos/BrittleOnV2
- Lean underlines `omega`, on line {{fact 42-proof-engineering/demos/BrittleOnV2 first_error_line}}. The `simp` line above it rewrote something, so for Lean it succeeded.
- `omega` names each term it cannot look inside by a letter, an **atom**, an unknown number: `c` is `remaining q`, `d` is `remaining (charge (a + b) q)`. `↑` is read "cast": `omega` works with integers.
- `c - d - e - f ≥ 1` is the negated goal. Nothing rules it out: `remaining_charge`, which relates `c` and `d`, did not run.
- The fix belongs one line up: tell `simp` which lemmas to use.
:::

:::fold Write something before opening: against version 2, `simp` did less than against version 1 and still reported nothing. When does `simp` report a failure?
When it makes no progress: when no lemma in its set rewrites anything in the goal ({{lesson 10-01}}, `chapters/10-automation/demos/SimpNoProgress.lean`). Here `charge_charge` rewrote the two charges into one, so `simp` succeeded. A non-terminal `simp` that does less than you expected looks, to Lean, like a `simp` that worked. Only the next line can notice, and it notices with its own message, about its own goal.
:::

Ask `simp?` what `simp` did, against each version (`demos/SimpQuestion.lean`):

```lean
/--
info: Try this:
  [apply] simp only [charge_charge, remaining_charge]
-/
#guard_msgs in
open V1 in
example (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge b (charge a q)) + a + b := by
  simp?
  omega
```

```lean
/--
info: Try this:
  [apply] simp only [charge_charge]
-/
#guard_msgs in
open V2 in
example (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge b (charge a q)) + a + b := by
  simp?
  rw [remaining_charge]
  omega
```

A **pinned** `simp` is the `simp only […]` that `simp?` prints against the version where the proof worked: no tag reaches it. The two-charge bound, at the end of REASON, pins version 1's list and passes against both. A pinned list still breaks on a rename, but at the line that names it. A terminal bare `simp` is acceptable: it fails on its own line.

:::misconception M69 src=chapters/42-proof-engineering/demos/QuotaHook.lean
A passing proof passes against today's library, and the library will change. Ask of each line what it depends on that someone else controls.
:::

:::misconception M44 src=chapters/42-proof-engineering/demos/BrittleOnV2.lean
`simp` rewrites with true lemmas ({{lesson 10-01}}), but mid-proof it depends on a set of lemmas that changes between releases. Safe for the statement is not safe for the next line.
:::

### Names that survive change

In version 2 the library's `Event` type, what can happen to a quota, gains a kind between the old two. Here is version 1, and a proof with one bullet per case, in order (`demos/PositionalOnV2.lean`):

```lean src=chapters/42-proof-engineering/demos/PositionalOnV2.lean lines=19-33
```

After `cases e`, each goal is about one event, `apply` computes, and `rfl` closes it. Version 2 adds `refund n` between `charge n` and `reset`; against it, `cases e` makes {{fact 42-proof-engineering/demos/PositionalOnV2#p1 goals_after}} goals:

:::read-the-error 42-proof-engineering/demos/PositionalOnV2
- Lean underlines the `by` at the end of the header, line {{fact 42-proof-engineering/demos/PositionalOnV2 first_error_line}}, not a bullet: a goal was still open when the proof ended.
- The message names that goal by its case, `case reset`, and prints its state.
- The bullets matched goals by position: the first closed `charge`, the second `refund`, and `reset` was left over.
- The fix: name the cases, or write one proof text that every case accepts.
:::

:::figure I4253 caption="What you're looking at: the same two bullets against both versions. A bullet takes the next goal in order, so the new case shifts the second bullet and the last case is left open." misread="a bullet is matched to the case it was written for"

:::fold Write something before opening: the second bullet's `rfl` closed the `refund` case, which no bullet was written for. Why is that worse than an error at that bullet?
Because nothing tells you. The bullet was written for `reset` and proved `refund` instead, and the one error appears at the end of the proof, about `reset`. The message points away from the cause: the bullets bind to cases by their order, and version 2 changed the order. A version 3 in which `refund` needed its own argument would fail inside a bullet that was never meant for it.
:::

Named alternatives (`cases e with | charge n => …`) report a missing case at the `cases` line, by name; `t <;> s` runs `s` on every goal `t` leaves ({{lesson 05-04}}); `CONCEPTS.md` has both, and why `rename_i` is fragile too.

### A tactic that hides failure

{{tactic repeat}}: `repeat t` runs `t` on the first goal until it fails, and never reports the failure. When the library changes, `repeat` passes on whatever it reached, and the next line reports the problem. {{tactic iterate}}: `iterate n t` runs `t` exactly `n` times and fails on its own line if a run fails.

:::lean src=chapters/42-proof-engineering/demos/IterateCounts.lean
`repeat t` never fails; `iterate n t` fails when a run of `t` fails.
:::

:::fold Write something before opening: `constructor` on `p ∧ q` (read "p and q") leaves `p` and `q` ({{lesson 04-02}}). How many goals are open after `repeat constructor` on `p ∧ q ∧ r`, where `p`, `q` and `r` have no structure of their own?
{{fact 42-proof-engineering/demos/RepeatStopsQuietly#r1 goals_after}}: {{goals 42-proof-engineering/demos/RepeatStopsQuietly@r1}}. The first `constructor` split `p ∧ (q ∧ r)` into `p` and `q ∧ r`. `repeat` ran `constructor` again on the first goal, `p`, where it fails, and stopped there without a message. `q ∧ r` was never its first goal, so it was never split. Use `repeat` only to rewrite until nothing changes, never right before a tactic that needs one exact shape.
:::

### What a proof costs

Lean meters the work it does to check each declaration. Its option declaration (`src/lean/Lean/CoreM.lean`) describes a heartbeat as a number of small memory allocations, counted in thousands. The default cap per declaration on this pin is {{fact 42-proof-engineering/demos/HeartbeatUnit#decl eval}} heartbeats, and each instance search has its own cap of {{fact 42-proof-engineering/demos/HeartbeatUnit#search eval}} (`demos/HeartbeatUnit.lean`). The model has three parts:

- The same Lean, file, options and way of running give the same count on any machine, fast or slow.
- The editor and `./prove` can differ a little, and a new Lean more: a budget needs a margin.
- The count meters the elaborator, the part of Lean that runs tactics. The kernel, which checks the finished proof, keeps its own count against the same cap and evaluates far more cheaply. So `decide +kernel`, which skips the elaborator and asks the kernel to evaluate the claim directly (taught in 23-05 on the software paths), sidesteps the elaborator's count, not every count; budget items refuse it (the fold after the timeout below shows why).

`demos/DecideBudget.lean` sets a cap far below the default and checks every case of a claim about triangular numbers, `tri n = 0 + 1 + ⋯ + n`:

```lean
/--
error: (deterministic) timeout at `whnf`, maximum number of heartbeats (100) has been reached

Note: Use `set_option maxHeartbeats <num>` to set the limit.

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
set_option maxHeartbeats 100 in
example : ∀ n < 80, tri n ≤ n * n := by
  decide
```

`whnf` (weak head normal form) computes a term until its outermost shape is known. "Deterministic" is commit b's point: the same run stops at the same place. The triangle bound, at the end of REASON, proves the claim under the same cap from one lemma.

:::deeper
Lean hands the kernel the same `maxHeartbeats` value (`src/lean/Lean/AddDecl.lean` passes it on), and the kernel counts its own work against it, starting again at zero. `demos/KernelOwnBudget.lean` (read only) runs the same claim under the same cap of 100 with `decide +kernel`. Lean accepts it with no message: the kernel's own count for the eighty cases stays below the cap. The same file then asks the kernel for one closed claim about a much larger number, under the same cap, and the kernel runs out:

```lean src=chapters/42-proof-engineering/demos/KernelOwnBudget.lean lines=23-27
```

So the kernel is metered too, by a count of its own. A budget item asks how much work the elaborator does on your proof; a proof that moves the work to the kernel's cheaper count answers a different question, so the course's budget items refuse `decide +kernel`.
:::

**Where the work went.** `set_option diagnostics true` makes Lean count what it did: which `simp` lemmas fired, which definitions and instances it used, how often. `demos/WhereTheWorkWent.lean` proves `tri 30 = 465` by unfolding `tri`:

```lean src=chapters/42-proof-engineering/demos/WhereTheWorkWent.lean lines=53-57
```

Its pinned `[simp]` counts:

```lean src=chapters/42-proof-engineering/demos/WhereTheWorkWent.lean lines=26-31
```

`simp` used `tri` once for each of `tri 30`, `tri 29`, …, `tri 0`, and `Nat.reduceAdd`, Lean's built-in procedure for adding numerals, added the numbers. One run cannot show which counter grows, so the file runs the same proof at twice the input, `tri_60`:

```lean src=chapters/42-proof-engineering/demos/WhereTheWorkWent.lean lines=66-71
```

Both counters about doubled, for different reasons. `tri` is your own definition: each unfolding is a step of the repetition. `Nat.reduceAdd` grows only because it adds the numbers each unfolding produces; remove the unfoldings and it goes too. The rule: **the counter that grows with the input and names your own definition is the repetition to remove.** The same goal from Gauss's formula, `tri_30'`, prints nothing.

:::figure I164 caption="What you're looking at: one budget. Checking every case runs past the limit; one lemma for every n fits. At twice the input both counters double; the one that names your own definition is the one to act on." misread="a slow proof needs a higher limit"

:::fold Write something before opening: some work never appears as a tactic line. Instance search finds the instances of type classes ({{lesson 02-05}}). If a search took one step for every number up to `n`, which counter in the diagnostics would grow, and what would you put in place of the search?
The `[type_class]` counter, which counts the instances a search used; and a lemma for every `n`, offered to the search as an instance, so that it has one step to take. The next paragraphs show both on a pinned file.
:::

**Work no tactic line shows.** Instance search is work too, with its own budget per search, `synthInstance.maxHeartbeats`. In `demos/InstanceSearchCost.lean`, the class `Counted n` holds Gauss's formula at `n`, and two instances build it: one for `0`, and one from `Counted n` to `Counted (n + 1)` by the step lemma `Counted.step`. `checked n` asks for `Counted n`, so the search climbs from `Counted 0`, one step per number:

```lean src=chapters/42-proof-engineering/demos/InstanceSearchCost.lean lines=17-33
```

For `checked 40`, the `[type_class]` counter counts the uses of the step instance:

```lean src=chapters/42-proof-engineering/demos/InstanceSearchCost.lean lines=35-48
```

It grows with the input and names your own instance. At `checked 400`, under a search budget of 50, the search runs out:

```lean src=chapters/42-proof-engineering/demos/InstanceSearchCost.lean lines=50-63
```

The fix is the triangle's, in a form the search can use. `counted_all` proves `Counted n` for every `n` once, by induction, each case built from the one before by `Counted.step`. Made a **local instance**, one that holds only in its section, it answers every `Counted n` in one step:

```lean src=chapters/42-proof-engineering/demos/InstanceSearchCost.lean lines=65-80
```

Counts say what was repeated; Lean's two profilers, `set_option profiler true` and `set_option trace.profiler true`, say how long each kind of work took. The fold below says what each prints, and IN YOUR EDITOR has you run one.

:::deeper
`set_option profiler true` reports only the steps that took longer than `profiler.threshold`, 100 ms by default (`src/lean/Lean/Util/Profile.lean`), so on a small proof it shows nothing in the editor. With the threshold set to `0` it reports every step, one line each, naming the kind of work, such as `simp`, `typeclass inference` or the kernel's `type checking`, with a time. Run from a terminal with `lake env lean <file>`, it also prints totals per kind of work on the terminal's error output (stderr). `set_option trace.profiler true` prints the same work as a tree of steps, each with its time, above a cut-off that `trace.profiler.threshold` sets. Times vary between runs, so the course never quotes them: read the kinds of work.
:::

The fixes: a lemma for every `n`; `simp only` with it; a local instance from it; sealing a definition ({{lesson 42-02}}). Not a higher cap: `./prove check` flags `set_option maxHeartbeats 0` even on a correct proof (`demos/HeartbeatsOff.lean`):

:::expected 42-proof-engineering/demos/HeartbeatsOff

The report's "time limit" is the heartbeat budget, a count of work, not of time.

:::misconception M77 src=chapters/42-proof-engineering/demos/HeartbeatsOff.lean
A higher limit does not end a loop ({{lesson 11-06}}); for work that ends, it hides the cost until the next larger input. Find the counter that grows and remove the repetition.
:::

### Cite the lemma, not the search

Both fixes replace a search whose result you do not control with a lemma you name.

:::two-handed code name="the two-charge bound"
The pinned proof, word for word, against both versions (`demos/SimpQuestion.lean`):

```lean
open V1 in
/-- The pinned proof against version 1. -/
theorem two_charges_bound_v1 (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge b (charge a q)) + a + b := by
  simp only [charge_charge, remaining_charge]
  omega

open V2 in
/-- The same pinned proof against version 2. -/
theorem two_charges_bound_v2 (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge b (charge a q)) + a + b := by
  simp only [charge_charge, remaining_charge]
  omega
```

The search was the simp set; the proof now names its two lemmas, which both versions have.
:::

:::two-handed math name="the triangle bound"
The same claim as the timeout, under the same cap (`demos/DecideBudget.lean`):

```lean
set_option maxHeartbeats 100 in
/-- The same claim under the same budget, from the lemma. -/
theorem tri_le_below_80 : ∀ n < 80, tri n ≤ n * n := by
  intro n _
  exact tri_le n
```

The search was every case below the bound; the proof now cites `tri_le` (`tri n ≤ n * n` for every `n`), proved once in the file from Gauss's formula under the default budget. That cost does not grow with the bound.
:::

:::paper
The two-charge bound. Two charges of `a` and `b` are one charge of `a + b` (`charge_charge`). After a charge of `a + b`, what remains is what remained before, minus `a + b`, cut off at zero (`remaining_charge`). So the claim is `x ≤ (x − (a + b)) + a + b` for `x` the units remaining: if `x ≥ a + b` both sides are equal, and otherwise the right side is `a + b`, more than `x`. The paper proof cites exactly the `simp only` list: pinning writes down what the proof uses.
:::

:::not-proved
<!-- lint-allow: number reason="version 1" and "version 2" name library releases; they are not counts -->
The pinned proof passes against version 1 and version 2, not a version 3 that renames or restates a listed lemma (it fails at that line). One proof text for every case holds for the events that exist now; an event that changes the limit makes the statement false. A heartbeat verdict holds for this Lean only. Axioms of the pinned proofs: {{fact 42-proof-engineering/demos/SimpQuestion axioms}}.
:::

:::from-code
`simp only` from `simp?` is a lockfile for a search: the search ran once, and its result is written into the source. Heartbeats are like a benchmark that counts executed instructions instead of wall-clock time: two CI machines with the same toolchain agree on the count, so a budget can fail a build without depending on machine speed. Instance search is dependency injection resolved at compile time; a local instance is an explicit binding that skips the resolution.
:::

:::from-math
Mathlib has a command that reports one declaration's heartbeats: `#count_heartbeats in` placed before a theorem (`math/chapters/42-proof-engineering/demos/CountHeartbeatsTri.lean`). Open that file in your editor and compare the counts for `decide` at two bounds with the count for the lemma route. The course prints none of them: the editor and `./prove` differ slightly, so a budget with a margin is the stable measurement. On paper nobody checks eighty cases by hand when a formula covers them all. In Lean the habit has a price tag: a proof that checks every case pays again on every build.
:::

## IN YOUR EDITOR

Open `chapters/42-proof-engineering/demos/BrittleOnV2.lean` and put the cursor at the end of the `simp` line of `two_charges_bound` (line {{fact 42-proof-engineering/demos/BrittleOnV2#b1 line}}). The Infoview shows the goal that `omega` receives:

:::state 42-proof-engineering/demos/BrittleOnV2@b1 after

Now replace `simp` by `simp?` and read the suggestion: it is version 2's, pinned in REASON, without `remaining_charge`. Type `simp only [charge_charge, remaining_charge]` instead and watch the error disappear. Undo your edits.

Then open `demos/WhereTheWorkWent.lean`. Copy `theorem tri_30` and its `simp [tri]` line to the end of the file, before `end WhereTheWorkWent`, without the `#guard_msgs` and `set_option` lines above it, and rename the copy `tri_30_profiled`. Put two lines directly above the copy: `set_option profiler true in` and `set_option profiler.threshold 0 in`. The Infoview now shows, at the copy, one line per step of work, each naming its kind and a time. Read the kinds, not the times: which kinds of work did checking `tri 30` involve? Then replace the two lines by `set_option trace.profiler true in` and `set_option trace.profiler.threshold 0 in`: the same work appears as a tree of steps. Undo your edits.

Then check this lesson's exercises from the repository root:

```sh
./prove check 42-01
```

Each item reports "starter state" until you fill its GAPs. The Warm-up, for example:

:::expected 42-proof-engineering/exercises/01-ex1-pin-the-simp/PinTheSimp

**Working without the Infoview.** The Core code item imports a library that exists only in the grader's workspace, so your editor shows no goals there. Three routes work, each checked on that item: read the library source (version 1 is `examples/QuotaLib.lean` plus what its README lists); put `trace_state` on its own line in a proof and run `./prove check 42-01-ex2`, which prints the goal at that line as an "information" message; or leave `simp?` in and run the check, which prints the suggestion and then refuses the `simp?` until you replace it. The grader prints only the messages of the version that failed, not a passing version's warnings. And when the check names a version, read Lean's message first: a typo fails against every version, and the check still names the first.

## PRACTICE

**Warm-up** (`42-01-ex1`, about 5 minutes): ask `simp?`, pin its list and finish the arithmetic, in two client claims against a copy of version 1.

**Core, code** (`42-01-ex2`, about 8 minutes): client claims that `./prove` checks against version 1 and version 2 of the quota library, one of which adds a kind of event. A proof that passes only against version 1 fails, and the check names the version.

**Core, math** (`42-01-ex2m`, about 8 minutes): two claims about triangular numbers under a heartbeat budget far below Lean's default. Checking every case does not fit; you state the lemmas that do.

Do either Core variant; both count.

<!-- lint-allow: number reason="version 2" names a library release; it is not a count -->
**Read the proof state** (`42-01-st`, off the clock): a teammate's proof against a version 2 that renamed one lemma. Find the line that changed what it did, the line Lean reports, and the name that went away.

:::exercises

## EXPLAIN IT

Open `chapters/42-proof-engineering/NOTES.md` (run `./prove notes 42` first if it does not exist yet) and answer the three prompts under 42-01, about the Core exercise you did (`42-01-ex2` or `42-01-ex2m`). Under "What this proof does not establish", say which library change, or which larger input, would break your proof, and on which line it would fail.

Compare your answers with "42-01 check your explanation" in `chapters/42-proof-engineering/HINTS.md`.

## CARDS

```card
id: 42-01-a
q: Why is a non-terminal `simp` fragile?
a: The goal it leaves depends on every `@[simp]` lemma in scope, which the library controls, and the next tactic depends on that goal.
```

```card
id: 42-01-b
q: What does `repeat t` do when `t` fails on the first try?
a: Nothing, and it says nothing: `repeat` never fails. `iterate n t` fails instead.
```
