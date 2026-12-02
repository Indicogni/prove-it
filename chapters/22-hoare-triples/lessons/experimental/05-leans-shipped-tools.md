---
id: 22-05
title: Lean's shipped tools
minutes: 37
track: mastery
branch: software
lane: none
for_paths: []
experimental: true
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: none
figures: [I80]
recall: [22-02-b, 22-03-a, 02-06-a]
skills: [evidence, acceptance]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

> **Experimental lesson.** Everything in this lesson is experimental in Lean {{version lean}}, the version this course pins, as of {{date build}}. No path includes the lesson, and no gate, required lesson, checkpoint or capstone depends on it. The tools it shows may change their names, their output and the goals they print in a later release, so read it as a report on this pin, not as a reference.

Three cards come back: what a triple proves when no state meets its precondition ({{lesson 22-02}}), the three obligations of the loop rule and where each sits in a run ({{lesson 22-03}}), and what a `do` block over `Option` returns when a step gives `none` ({{lesson 02-06}}). Today the `do` block is the program, a tool writes the three obligations for you, and the habit from the first card applies to a promise written into a definition.

:::figure I80 caption="What you're looking at: the firewall around this lesson. The stable chapter on the left never depends on the experimental tools on the right; this lesson may build on the stable chapter." misread="experimental output is stable"

## COMMIT

In {{lesson 22-01}} to {{lesson 22-04}} you built a small program logic yourself. Lean also ships one, for ordinary `do` code, with a tactic named `vcgen` that does part of a loop proof for you. A proof by `vcgen` builds, and Lean prints a warning: the tool is experimental. A teammate adds one line above the proof:

```lean
set_option experimental.vcgen true
```

```commit
id: a
kind: choice
prompt: The proof built before the line was added, with a warning that vcgen is experimental. What does the new line change?
choice: x | It switches vcgen on; until now the proof was only parsed, not run. | misc=option-enables-tool
choice: y | The warning goes away; the proof is checked exactly as before. | correct
choice: z | Lean now trusts vcgen's result and skips the kernel's check of it. | misc=warning-means-unchecked
choice: w | It fixes the names of the goals vcgen prints, so later releases print the same ones. | misc=M80
feedback: x | The proof built, so the tactic ran: a tactic that does not run leaves its goals open, and Lean reports them. This option changes only what Lean prints about the tactic; the reveal shows the warning's own words.
feedback: y | Right. The warning is a notice about the tool's status, not a verdict on the proof. The theorem is checked by the kernel with or without the line.
feedback: z | No option in this lesson turns the kernel off. Every theorem `vcgen` helps prove is a term that the kernel checks, like a proof you wrote by hand; the lesson shows its axioms.
feedback: w | An option in your file cannot bind a later release of Lean. "Experimental" means the opposite: the tool's behaviour and output may change, and the option does not stop that.
```

The second question is about a **contract**: a promise written into a definition. The clause `ensures r => …`, written after the result type, is read "ensures that the result `r` satisfies …", and Lean tries to prove it while it checks the definition. A teammate picks a request timeout, in milliseconds:

```lean
def pickTimeoutWeak (client server : Nat) : Id Nat
  ensures r => r ≥ 0
  := do
  return 0
```

```commit
id: b
kind: choice
prompt: Does Lean accept pickTimeoutWeak with its ensures clause?
choice: x | No: 0 is below both timeouts, so the clause fails. | misc=M75
choice: y | No: the code ignores both arguments, and Lean checks a timeout picker against what its name says. | misc=M75
choice: z | Yes: every natural number is at least 0, so the clause rules nothing out. | correct
choice: w | Yes, but with a warning that the clause proves nothing. | misc=lean-warns-on-weak-spec
feedback: x | The clause does not say "at least the timeouts". It says `r ≥ 0`, and 0 is at least 0. Lean checks the clause you wrote, not the one the function's job calls for.
feedback: y | Lean reads names as names. `pickTimeoutWeak` could be called `f` and nothing would change; the only promise Lean checks is the `ensures` clause.
feedback: z | Right. A natural number is never below 0, so any code at all meets this clause, including code that returns 0 for every request.
feedback: w | Lean has no check for weak clauses. The warnings these tools print say that they are experimental; they are not a review of your contract, and the demo file switches even those off before this definition.
```

## LAB

<!-- lint-allow: lens reason=an experimental lesson on no path; its one worked loop serves both lenses, and the from-math box reads its invariant as induction on prefixes -->

Run the two demos this lesson rests on, from the repository root:

```sh
./prove check chapters/22-hoare-triples/demos/VcgenLoop.lean
./prove check chapters/22-hoare-triples/demos/ContractCheck.lean
```

:::expected 22-hoare-triples/demos/VcgenLoop

`demos/VcgenLoop.lean` proves a claim about a loop twice, once without the option and once with it. Open it in your editor and hover over each `vcgen`.

:::reveal a
The warning goes away, and nothing else changes. Here is the first proof, with the message pinned above it by `#guard_msgs` (a message that changes makes the demo fail):

```lean
/--
warning: The `vcgen` tactic is an experimental drop-in replacement for `mvcgen` that will eventually replace it; `set_option experimental.vcgen true` acknowledges its experimental status and silences this warning.
-/
#guard_msgs in
theorem totalLatency_spec_first (xs : List Nat) :
    ⦃ True ⦄ totalLatency xs ⦃ fun r => r = xs.sum ⦄ := by
  unfold totalLatency
  vcgen invariants
  · fun pref _ s => s = pref.sum
  all_goals grind
```

The demo then sets the option and repeats the proof word for word as `totalLatency_spec`, which builds with no message. The message says what the option does: it "acknowledges" the status and "silences this warning". The kernel checks both theorems the same way, and `#print axioms` lists {{fact 22-hoare-triples/demos/VcgenLoop axioms}} for the file: the standard axioms, and no axiom that trusts `vcgen`.
:::

:::misconception M80 src=chapters/22-hoare-triples/demos/VcgenLoop.lean
"Experimental" is a promise about the tool, not about your proof. Each theorem the tool helps build is checked by the kernel like any other. What may change in a later release is the tool: which programs it handles, which goals it prints, what it names them and which options it reads. A proof script that works on this pin may need edits on the next one, and only a run on that release can tell you.
:::

:::reveal b
Lean accepts it. In `demos/ContractCheck.lean`, `pickTimeoutWeak` elaborates with no message at all. The clause holds for every result, so the proof Lean finds says nothing about timeouts. The same file holds a correct contract and a wrong one; REASON reads both.
:::

:::misconception M75 src=chapters/22-hoare-triples/demos/ContractCheck.lean
A contract checks the code against what you wrote, not against what you meant. You met this in {{lesson 22-02}} with a payment, and it does not change because the tool is Lean's own: a weak `ensures` clause passes. Before you trust a contract, name one wrong function that it rejects.
:::

:::misconception M60 src=chapters/22-hoare-triples/demos/EmptyPrecondition.lean
The other end of the same mistake: a precondition that no input meets makes every promise hold, as `demos/EmptyPrecondition.lean` showed for a `Cmd` program in {{lesson 22-02}}. A contract can carry a precondition too (a `requires` clause), so the same habit applies to it: find one input that meets it.
:::

## REASON

If you picked "it switches `vcgen` on" or "Lean now trusts `vcgen`", you read the warning as a verdict on the proof. It is a notice about the tool. To see what the tool does, and what it leaves to you, compare it with the logic you built.

### The same idea, shipped

In {{lesson 22-01}} a program was a value of `Cmd σ`, a tree you defined, and its meaning was `exec`, a function you wrote. Lean's library has its own program logic, `Std.WP`, for code you already write: a function in `Id` with a `do` block, as in {{lesson 20-01}}. The file starts with `import Std.WP` and says `open Std.WP` to use its notation. Here is the program from `demos/VcgenLoop.lean`, the total latency of a batch of requests:

```lean
/-- The total latency of a batch of requests, in milliseconds. -/
def totalLatency (xs : List Nat) : Id Nat := do
  let mut s := 0
  for x in xs do
    s := s + x
  return s
```

Its triple is written `⦃ True ⦄ totalLatency xs ⦃ fun r => r = xs.sum ⦄` and read "the triple True, `totalLatency xs`, `r` equals the sum of `xs`". The brackets `⦃` and `⦄` are typed `\{{` and `\}}`. The shape is the one from {{lesson 22-02}}: a precondition, a program, a postcondition. Two things differ. The program is a Lean function, so no `Cmd` tree and no `exec` stand between you and the code. And an `Id` function has no state to read; it returns a value, so the postcondition is a function of that result `r`, and the precondition is a plain proposition.

### vcgen writes the conditions

A **verification condition** is a proposition that you prove instead of the triple: once every condition is proved, the triple follows. Read `vcgen` as "verification condition generator". You give it what it cannot guess, the loop invariant; it reads the program, applies the rules for each statement and hands back the conditions as goals.

Take a retry loop from `examples/BackoffConditions.lean`. A client retries a failed request `n` times and waits 100 ms before each retry. How long does it wait in all?

```lean
/-- The total time a client waits over `n` retries, with 100 ms before each retry. -/
def totalBackoff (n : Nat) : Id Nat := do
  let mut wait := 0
  for _ in List.range n do
    wait := wait + 100
  return wait

/-- `n` retries wait `100 * n` milliseconds in all. -/
theorem totalBackoff_spec (n : Nat) :
    ⦃ True ⦄ totalBackoff n ⦃ fun r => r = 100 * n ⦄ := by
  unfold totalBackoff -- @at b1
  vcgen invariants -- @at b2
  · fun pref _ w => w = 100 * pref.length
  all_goals grind -- @at b3
```

`List.range n` is the list `0, 1, …, n - 1`, so the loop makes `n` passes. The invariant is a function of three arguments: `pref`, the part of the list already read; the part still to read, written `_` because this invariant does not need it; and `w`, the value of `wait` after those passes. It says that after reading `pref`, the wait is 100 ms for each element read.

:::fold Write something before opening: before you look at the goals, which three obligations from 22-03 do you expect, and what will each one say about this loop?
Before the loop: the invariant holds with nothing read and the wait at 0. Each pass: if it holds for `pref`, it holds for `pref` with one more element. At the exit: the invariant for the whole list gives the postcondition. A `for` loop over a list exits when the list runs out, so there is no failed loop condition to use, as there was in `loop_rule`.
:::

After `vcgen`, {{fact 22-hoare-triples/examples/BackoffConditions#b2 goals_after}} goals are open:

:::state 22-hoare-triples/examples/BackoffConditions@b2 after

Match each goal to an obligation by its shape, not by its label: the labels are the tool's and may change.

| Goal | What it asks | Obligation of `loop_rule` ({{lesson 22-03}}) |
|---|---|---|
| target with the empty list and `0` | the invariant before the first pass | `start` |
| hypothesis about `(List.range n).length`, target the postcondition | the invariant for the whole list gives the result | `finish` |
| hypothesis about `pref`, target about `pref ++ [cur]` | one pass keeps the invariant | `step` |

`all_goals grind` closes all of them. Two of them need a fact about lists: the exit needs the length of `List.range n`, and a pass needs the length of `pref ++ [cur]`, one more than the length of `pref`. So `vcgen` did the bookkeeping of `loop_rule`: it wrote the three bullets. It did not choose the invariant, and it left the conditions it could not close; on simple ones it closes some itself.

:::from-math
The invariant is an induction hypothesis about prefixes. Write `I(p)` for "after reading the prefix `p`, the wait is `100 · |p|`". The start goal is `I([])`, the step goal is `I(p) → I(p ++ [c])`, and the finish goal says that `I` of the whole list implies the claim. That is induction on lists read from the left. {{lesson 20-05}} proved loops another way, by rewriting the loop into a fold and inducting on the list; the invariant route asks for the same kind of base case and step, stated about prefixes.
:::

:::from-code
If you put an `assert` at the top of a loop body, a test run checks it on the passes that run in that test. A loop invariant is the same assertion, proved for every pass of every run, and `vcgen` turns it into the goals you must prove.
:::

:::fold Write something before opening: the middle argument of the invariant is "the part still to read". Where is it the whole list, and where is it empty?
It is the whole list before the first pass and empty at the exit. `totalBackoff_spec_rest` in the same file uses it, with the invariant "the wait so far plus 100 ms for each element still to read is `100 * n`". After its `vcgen` step, the targets are {{goals 22-hoare-triples/examples/BackoffConditions@r2}}

In the first, the start, the part still to read is all of `List.range n`; in the hypothesis of the exit goal it is the empty list.
:::

### A weak postcondition still passes

`demos/VcgenLoop.lean` ends with this theorem:

```lean
/-- A postcondition that every natural number meets, with an invariant that says nothing. -/
theorem totalLatency_weak (xs : List Nat) :
    ⦃ True ⦄ totalLatency xs ⦃ fun r => r ≥ 0 ⦄ := by
  unfold totalLatency
  vcgen invariants
  · fun _ _ _ => True
  all_goals grind
```

It builds. The shipped tool behaves as your own `Triple` did in {{lesson 22-02}}: it proves the statement you wrote, and this one would also hold for a function that returns 0 for every batch. `fun r => r = xs.sum` rejects that function on any batch whose sum is not 0, which is the test a postcondition should pass before you trust it.

### Contracts on definitions

A triple is a theorem you state beside the code. A contract puts the promise on the definition itself. `demos/ContractCheck.lean` gives `pickTimeout`, which uses the larger of the client's and the server's timeout, the clause that the result is at least both:

```lean
/-- Use the larger of the client's and the server's timeout, in milliseconds. -/
def pickTimeout (client server : Nat) : Id Nat
  ensures r => r ≥ client ∧ r ≥ server
  := do
  if client ≤ server then return server else return client
```

Lean proves the clause with `vcgen` while it elaborates the definition, and records the result as a theorem named `pickTimeout.spec`. Its pinned `#check`:

```lean
/-- info: ContractCheck.pickTimeout.spec (client server : Nat) :
  ⦃ Lean.Order.top ⦄ pickTimeout client server ⦃ fun r => r ≥ client ∧ r ≥ server ⦄ -/
#guard_msgs in
#check pickTimeout.spec
```

The precondition prints as `Lean.Order.top`, the top of an order on propositions: the definition has no `requires` clause, so the contract asks nothing of the caller. A teammate's version returns the smaller timeout under the same clause. Lean refuses it, and the demo pins the message above the definition, so the file fails to build if the message ever changes:

```lean
/--
error: unproved verification conditions for the contract of `pickTimeoutWrong`; discharge them in a `where finally | spec => ...` section of the definition
case vc2
client server : Nat
h✝ : client ≤ server
⊢ server ≤ client

case vc3
client server : Nat
h✝ : ¬client ≤ server
⊢ client ≤ server
-/
#guard_msgs in
/-- A teammate's version: it returns the smaller timeout. -/
def pickTimeoutWrong (client server : Nat) : Id Nat
  ensures r => r ≥ client ∧ r ≥ server
  := do
  if client ≤ server then return client else return server
```

The message lists the conditions it could not prove, one for each branch of the `if`, each with the hypothesis that the branch was taken. Read the first: when `client ≤ server`, the code returns `client`, and the clause needs `server ≤ client` as well, which fails whenever the server's timeout is larger.

:::lean src=chapters/22-hoare-triples/demos/ContractCheck.lean
On this pin, an `ensures` clause on an `Id`-valued definition is proved when the definition is elaborated: a correct clause yields the theorem `<name>.spec`, a wrong one is rejected with its unproved conditions listed, and a weak one passes.
:::

Contracts need an `Id`-valued definition. `demos/ContractPure.lean` puts the clause of `pickTimeout` on a plain function `Nat → Nat → Nat`:

:::read-the-error 22-hoare-triples/demos/ContractPure
- Lean underlines the start of the definition, line {{fact 22-hoare-triples/demos/ContractPure first_error_line}}, and reports {{fact 22-hoare-triples/demos/ContractPure errors}} errors there. Read the first; the others follow from it.
- "failed to synthesize instance of type class" means Lean searched for an instance and found none. The class is `WP`, named for weakest preconditions: an instance tells `vcgen` how to compute them for one kind of program. The first `Nat` is the kind Lean asked about, and `?m.1` is a placeholder it never filled.
- The real cause is the result type. `Nat` is a number, not a program, so there is nothing to compute a weakest precondition of. The second error, that `vcgen` could not determine the program type, says the same from the tactic's side.
- The fix: give the definition the result type `Id Nat` and a `do` body, as `pickTimeout` in `demos/ContractCheck.lean` has.
:::

:::deeper
**More on contracts.** A contract can also carry a `requires` clause, a precondition the caller must establish; this lesson names it and does not demonstrate it. When `vcgen` and the automation it calls cannot prove a clause that is true, the message of `pickTimeoutWrong` names a section of the definition where you can prove the listed conditions yourself. The `.spec` theorem is how other proofs use the contract: it is a triple like any other, and the kernel checked it when the definition was accepted. Like `vcgen`, the clauses print a warning that they are experimental until the file sets the option the warning names; `demos/ContractCheck.lean` pins both warnings once and then sets both options.
:::

### Legacy you will meet

:::lean src=chapters/22-hoare-triples/demos/MvcgenLegacy.lean
Older Lean code states loop triples in another notation, from `Std.Do` (`import Std.Tactic.Do`), and proves them with a tactic named `mvcgen`. You only need to recognise it. On this pin `mvcgen` still proves the latency loop, with a deprecation warning, and `vcgen` refuses a triple in the old notation. Both messages are pinned:

```lean
/--
warning: syntax 'Lean.Parser.Tactic.mvcgen' has been deprecated: use `vcgen` instead

Note: This linter can be disabled with `set_option linter.deprecated.syntax false`
-/
#guard_msgs in
theorem totalLatency_spec (xs : List Nat) :
    ⦃⌜True⌝⦄ totalLatency xs ⦃⇓ r => ⌜r = xs.sum⌝⦄ := by
  mvcgen [totalLatency] invariants
  · ⇓⟨cur, s⟩ => ⌜s = cur.prefix.sum⌝
  all_goals grind

/-- error: vcgen: could not determine the program type of the goal -/
#guard_msgs in
set_option experimental.vcgen true in
theorem totalLatency_spec_vcgen (xs : List Nat) :
    ⦃⌜True⌝⦄ totalLatency xs ⦃⇓ r => ⌜r = xs.sum⌝⦄ := by
  unfold totalLatency
  vcgen
```

When you meet `mvcgen` in code written for another release, check that release's notes before you port it. What changed between releases is in the [Lean release notes](https://lean-lang.org/doc/reference/latest/releases/); this course does not restate it.
:::

### Why the firewall

Everything above is pinned by demos marked version-scoped, which the course re-runs first on each new Lean release. Output, goal names and options are what the word experimental warns may change, which is why the stable lessons prove loops with the `Triple` and `loop_rule` you wrote: you can read every line of them, and they do not move.

:::paper
Claim: for every `n`, `totalBackoff n` returns `100 * n`. Take as invariant "after reading a prefix of length `k` of `0, 1, …, n - 1`, the wait is `100 · k`". Before the loop, nothing is read and the wait is 0, which is `100 · 0`. If the invariant holds after `k` elements, the next pass adds 100 ms and has read `k + 1` elements, so it holds again. At the exit the whole list, of length `n`, is read, so the wait is `100 · n`. For `n = 3` the function returns {{fact 22-hoare-triples/examples/BackoffConditions#run3 eval}}, as the claim says.
:::

:::not-proved
A proof built with `vcgen` is a kernel-checked theorem like any other; `demos/VcgenLoop.lean` depends on {{fact 22-hoare-triples/demos/VcgenLoop axioms}}. The experimental part is the tool, not the check. The triples are about the Lean functions as written, not about compiled code or how long it runs, and they say only what their postconditions say: `totalLatency_weak` holds for a function that ignores its input. Whether a later release still accepts these proof scripts is not established either.
:::

## IN YOUR EDITOR

Open `chapters/22-hoare-triples/examples/BackoffConditions.lean` and put the cursor at the end of the `unfold totalBackoff` line, line {{fact 22-hoare-triples/examples/BackoffConditions#b1 line}}. The Infoview shows the triple with the program unfolded:

:::state 22-hoare-triples/examples/BackoffConditions@b1 after

This is the `forIn` form of the loop from {{lesson 20-01}}: a starting value, a body that hands the new value on with `ForInStep.yield`, and the value of the last pass returned. `vcgen` reads this form. Move the cursor to the end of the `vcgen invariants` line, then to the `all_goals grind` line, and watch the goals appear and close. To type the triple yourself, `\{{` gives `⦃` and `\}}` gives `⦄`.

Check this lesson's items from the repository root:

```sh
./prove check 22-05
```

The example file itself reports this:

:::expected 22-hoare-triples/examples/BackoffConditions

## PRACTICE

This lesson is on no path, so every item here is off the clock and ungraded on every path. It has no Warm-up or Core: the course's tactic registry has no entry for `vcgen` yet, and practice that counts toward progress uses only registered tools.

- **Read the proof state** (`22-05-st`, 8 minutes): read the conditions `vcgen` leaves in `demos/VcgenLoop.lean`, answer three questions in `ANSWERS.toml`, then prove the three obligations of that loop by hand, without `vcgen`.
- **Stretch** (`22-05-ex3`, 20 minutes; the chapter's single Stretch): the peak latency of a batch, Gate 22's job, written as an `Id` function with a `for` loop. Prove with `vcgen` that no request is slower than the peak, and that on a non-empty batch the peak is one of the latencies. This is not the gate's statement: the gate asks for a `Cmd` program with `loop_rule`.

:::exercises

## EXPLAIN IT

Open `chapters/22-hoare-triples/NOTES.md` (run `./prove notes 22` first if it does not exist yet) and answer the three prompts under 22-05, about the Stretch or the read-the-state item. For the third prompt, separate what the kernel checked from what may change with the tool.

Compare your answers with "22-05 check your explanation" in `chapters/22-hoare-triples/HINTS.md`.

## CARDS

```card
id: 22-05-a
q: What does the option experimental.vcgen change?
a: Only the warning: it acknowledges that vcgen is experimental and silences the notice. The proof is checked by the kernel with or without it; what may change in a later release is the tool's behaviour and output.
```

```card
id: 22-05-b
q: A contract with `ensures r => r ≥ 0` is accepted. What has been verified?
a: That the result is a natural number at least 0, which every result is. Nothing about the function's job. A contract checks what you wrote; name a wrong function it rejects before you trust it.
```
