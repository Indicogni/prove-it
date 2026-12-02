---
id: 10-04
title: "`try?` and the suggestion workflow"
minutes: 38
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [try?, try, first]
constructs: []
requires: []
lens: both
lab: tactic-predictor
lab_model: 10-automation/examples/ClampSuggestions
figures: [I67]
recall: [10-01-b, 10-03-a, 04-06-a]
skills: [evidence, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: one from {{lesson 10-01}} about `simp`, one from {{lesson 10-03}} about a `grind` failure on the clamp, and one from {{lesson 04-06}} about where Lean underlines a mistake. All three return today. `simp?` was the first tactic that printed a proof line for you to paste; `grind` needs to be told about your definitions; and the end of this lesson reads an error that Lean reports in a place you may not expect.

## COMMIT

This lesson adds a tactic that writes proofs for you. {{tactic try?}} (read "try question mark") runs a list of automation tactics on your goal and prints the calls that closed it. The goal here is the upper bound of `clampBackoffMs`, the clamp of {{lesson 10-03}}: below `minMs` it returns `minMs`, above `maxMs` it returns `maxMs`, and otherwise the raw delay.

```commit
id: a
kind: choice
prompt: For `clampBackoffMs rawMs minMs maxMs ≤ maxMs`, given `minMs ≤ maxMs`, `try?` prints four calls, in the order below, and each of them closed the goal. Which one do you keep, so that a reader can check what the proof depends on?
choice: x | `grind [= clampBackoffMs]` | misc=accept-first-suggestion
choice: y | `grind only [clampBackoffMs, #5cb9, #99a5]` | misc=anchors-are-names
choice: z | `grind only [clampBackoffMs]` | correct
choice: w | `grind => instantiate only [clampBackoffMs]; cases #5cb9 <;> cases #99a5` | misc=script-shows-work
feedback: x | It was printed first, it works, and the course's check accepts it, but the `=` in it is a modifier this course has not taught, so you could not say what it adds. The order of the list is not a ranking.
feedback: y | It names the most, but `#5cb9` and `#99a5` are not lemmas. They are anchors, names `grind` invents to refer to a term during its own search. Nothing in your file carries them, so no reader can check what they refer to.
feedback: z | Right. It names the one definition the proof needs, and `only` says "use nothing else". Every word in it is one {{lesson 10-03}} taught.
feedback: w | It spells out steps, but it is a script in `grind`'s own small language, which this course has not taught, and it refers to the same invented anchors. Showing steps you cannot read explains nothing.
```

The second prompt is about a combinator: a tactic that takes other tactics as its inputs. {{tactic first}} takes a list of alternatives, separated by `|`, and runs them in order until one succeeds.

```commit
id: b
kind: choice
prompt: `first | omega | decide` tries `omega`, and if it fails, tries `decide`. On a goal where both fail, which error does Lean show you?
choice: x | omega's: the alternative tried first. | misc=first-shows-first
choice: y | decide's: the alternative tried last. | correct
choice: z | Both, one after the other. | misc=first-shows-all
feedback: x | `first` moves on as soon as `omega` fails, and it does not keep omega's message. When the last alternative fails too, that failure is the one it reports.
feedback: y | Right. `first` keeps only the last failure. If you program, it is a chain of `try`/`catch` blocks where each `catch` starts the next attempt: the exception that escapes is the last one.
feedback: z | `first` is one tactic, and a failed tactic reports one error. The earlier failures are dropped, whatever they said. The reveal shows the message.
```

## LAB

:::lab tactic-predictor model=10-automation/examples/ClampSuggestions caption="What you're looking at: three goals from this lesson and, for each, calls that try? printed plus closers from earlier lessons; Lean ran every call on that goal, and the lab shows what each one did."
Start with the clamp's upper bound. Before each call, predict: does it close the goal, leave a goal behind, or fail? Then do the same for the lengths goal and for `2 * n ≠ 7`. For every call that closes a goal, ask a second question: could you say what it did?
:::

:::reveal a
`grind only [clampBackoffMs]`. Every call that `try?` prints closed the goal when it ran, so "it works" cannot choose between them. Here is the list for the clamp's upper bound, pinned in `demos/TrySuggestions.lean`:

```lean
/--
info: Try these:
  [apply] grind [= clampBackoffMs]
  [apply] grind only [clampBackoffMs, #5cb9, #99a5]
  [apply] grind only [clampBackoffMs]
  [apply] grind =>
    instantiate only [clampBackoffMs]
    cases #5cb9 <;> cases #99a5
-/
#guard_msgs in
example (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  try?
```

Read each call as a reviewer would.

- `grind [= clampBackoffMs]` names the definition, with a modifier, `=`, that this course has not taught. It works, and you could not say what the `=` adds.
- `grind only [clampBackoffMs, #5cb9, #99a5]` adds `#5cb9` and `#99a5`: anchors, names `grind` invents to refer to a term, here the two conditions it split on. Nothing in your file has those names, so no reader can check what they refer to.
- `grind only [clampBackoffMs]` names exactly the definition the proof needs, and `only` says "use nothing else".
- `grind => …` is a script in `grind`'s own small language, which this course has not taught.

The one to keep is `grind only [clampBackoffMs]`: the call you can read in full, that says what the proof depends on. The lab showed the other side of the list too: plain `grind` and `omega` fail on this goal, because neither was told what `clampBackoffMs` means ({{lesson 10-03}}).
:::

:::reveal b
decide's. Here is what `./prove check` prints for `demos/FirstLastError.lean`, where `first | omega | decide` meets the chapter's claim `x - 1 + 1 = x`:

{{output 10-automation/demos/FirstLastError}}

The message is decide's refusal of a goal with a variable in it ({{lesson 10-02}}). `omega` failed too, and its report is gone. REASON reads this error line by line.
:::

## REASON

### A list of proofs, not a list of guesses

If you picked the call with `#5cb9` or the script, you read more words as more explanation. A call explains only what you can read. `try?` itself is closer to a test runner than to a search engine: it runs each tactic on its list against your goal, keeps the runs that closed the goal, and prints them as calls you can paste. Every call it prints has already worked once.

It does one more thing that you can miss: when a call works, `try?` keeps that proof. A theorem whose whole proof is `try?` is finished, and `#print axioms` ({{lesson 03-03}}) shows no `sorryAx` in it (`demos/TryCloses.lean`):

```lean
/-- info: 'TryCloses.two_mul_ne_seven' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms two_mul_ne_seven
```

So you could stop there. The workflow of this lesson exists because a proof that says `try?` tells the next reader nothing: not which tactic ran, not what it needed, not whether it will still work after a library upgrade. You keep `try?` for the moment of asking, and you replace it with a call you chose.

If you picked the first call, you read the list as a ranking. It is not one. Here is the list for the lengths goal of the lab:

```lean
/--
info: Try these:
  [apply] simp +arith
  [apply] simp +arith only [List.length_append]
  [apply] grind
  [apply] grind only [= List.length_append]
  [apply] grind => instantiate only [= List.length_append]
-/
#guard_msgs in
example (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  try?
```

The first call uses `+arith`, an option of `simp` that adds arithmetic. Pasted into a course exercise, it fails: the course's check (`./prove check`) refuses the `+arith` option because the course has not introduced it. The tactic policy is a test a call can fail even after it closed the goal, which is why "it works" is never the whole check.

:::lean src=chapters/10-automation/demos/TrySuggestions.lean
`try?` prints only calls that closed the goal when it ran them, and the order of the list says nothing about which call to keep. Its suggestions may use syntax this course has not taught: options such as `+arith`, modifiers such as `=`, anchors such as `#5cb9`, and `grind =>` scripts.
:::

### Ask, read, shrink, explain

The workflow has four stations. You have seen the first, **ask**: run `try?` in place of the proof. The second, **read**, asks three questions of every call on the list:

1. Has the course taught everything in it? The course's check refuses an option it has not introduced, such as `+arith`, and a library lemma it has not introduced. It does not refuse every modifier or anchor: `=` and `#5cb9` pass the check, so this part of the test is yours.
2. What does it name? A call that names the definitions and lemmas the proof uses tells a reader what the proof depends on.
3. Can you say why it works? If you cannot, you have a proof but no explanation.

The third station, **shrink**, keeps the smallest proof you can read that names what it uses, and deletes `try?`. It may be two lines. The fourth, **explain**, is one sentence: why the goal holds.

:::figure I67 caption="What you're looking at: the four stations of the suggestion workflow, top to bottom; READ has three checks, and a call that fails one of them is rejected even though it closed the goal." misread="accept suggestions unread"

One rule decides what to keep. A `grind only [names]` call in which the course has taught every word is an acceptable shrink. Prefer the two-line form, a `simp only` rewrite and then a decider, when the proof has two steps of different kinds and a reader needs to see which step does what. The two goals of this lesson land on different sides of that rule.

You have done this before. `simp?` in {{lesson 10-01}} printed a `simp only […]` call for you to paste in place of `simp`: the same workflow for one tactic. `try?` asks several tactics at once.

Now read and shrink the lengths list. The first two calls use `+arith`, which the course's check refuses. Plain `grind` passes, and it names nothing. The last two name `List.length_append`, the library lemma that {{lesson 07-05}} introduced and {{lesson 08-02}} proved by hand: the length of `xs ++ ys` is the length of `xs` plus the length of `ys`. But they add a modifier and a script this course has not taught. So take the second call apart instead. Drop `+arith`: what is left, `simp only [List.length_append]`, rewrites the length of the append into a sum and leaves a goal in linear arithmetic, which `omega` closes. The pinned file keeps that version:

```lean
theorem length_append_comm (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  simp only [List.length_append]
  omega
```

It is longer than `grind`, and it names the one lemma it uses. Without the modifier, `grind only [List.length_append]` closes the goal too (`demos/GrindOnlyLengths.lean`), and it also names its lemma: by the rule above it is an acceptable shrink. The pinned file keeps the two-line version because this proof has two steps of different kinds, a rewrite of the length and then arithmetic, and each line shows one of them.

:::fold Write something before opening: the shrunk call is longer to type than `grind`. Why keep it?
Because it names what the proof depends on, so a reader learns the reason from the proof itself: the length of an append is a sum, and the rest is arithmetic. It also breaks loudly. If `List.length_append` changes or disappears in a later library version, this proof fails on the line that names it, and the message points at the change. A bare `grind` that stops working fails with a long report about what it tried, and you have to find the change yourself.
:::

### When `try?` finds nothing

Give `try?` the chapter's opening claim, `x - 1 + 1 = x`, and it prints no list. The first line of its message, pinned in `demos/TryNothing.lean`:

```lean src=chapters/10-automation/demos/TryNothing.lean
error: Tactic `try?` failed: consider using `grind` manually, or `try? +missing` for partial proofs containing `sorry`
```

The advice is to try harder. Do not take it yet. In {{lesson 10-02}} you found why no tactic closes this goal: the claim is false at `x = 0`. A failing `try?` is a prompt to test inputs, not to search harder: evaluate the claim on small values, starting with 0, before you open a longer search.

### Two combinators: `try` and `first`

`try?` is not the same as {{tactic try}}. `try t` runs the tactic `t` and carries on whether `t` worked or not. That makes it useful for an optional step, and dangerous: it hides a failure. In `demos/TryHidesFailure.lean` a teammate meant to rewrite the length of an append and named the wrong lemma:

```lean
theorem length_append_comm (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  try simp only [List.length_cons]
  omega
```

`simp only [List.length_cons]` matches nothing in the goal, so it fails, and `try` swallows the failure. The error appears one line later, on `omega`:

{{output 10-automation/demos/TryHidesFailure}}

Read the `where` lines: `omega` saw `(xs ++ ys).length` as an atom, an unknown number of its own. The real mistake is on the line above, which reported nothing.

`first | a | b` runs `a`; if `a` fails, it runs `b` on the original goal. It succeeds with the first alternative that succeeds. When every alternative fails, it reports only the last failure:

:::read-the-error 10-automation/demos/FirstLastError
- Lean underlines `decide`, inside the `first` block, on line {{fact 10-automation/demos/FirstLastError first_error_line}}. The underline marks the alternative whose failure was kept, not the line where the trouble began.
- "Expected type must not contain free variables" is decide's refusal: the goal mentions `x`, and `decide` only evaluates closed claims ({{lesson 10-02}}). The hint names `+revert`, an option this course does not use.
- `omega` also failed, earlier, and `first` dropped its report: `first` drops every earlier report. Here omega's would have said only that it found nothing to work with (`demos/FirstOmegaLast.lean`, below); on other goals omega's report lists the atoms it saw, as in the two squares of {{lesson 10-02}}.
- To read omega's report, run `omega` alone, or put it last: `first | decide | omega`. Then `first` keeps omega's failure.
:::

Here is that order, in `demos/FirstOmegaLast.lean`:

{{output 10-automation/demos/FirstOmegaLast}}

omega's report says it found no usable constraints, the report of the hook that {{lesson 10-02}} read: it names no input, and its advice to unfold definitions does not apply, since the goal has none. The claim fails at `x = 0`, and with `0 < x` as a hypothesis `omega` proves it.

The three tactics of this lesson differ in what they do when the tactic inside them fails:

| Tactic | What it runs | When the inner tactics fail |
|---|---|---|
| `try t` | `t`, then carries on either way | no error at all: the failure is hidden |
| `first \| a \| b` | `a`; if it fails, `b` on the original goal | the error of the last alternative only |
| `try?` | a list of automation tactics | an error that names no input; test inputs before you search further |

### One workflow, two goals

:::two-handed math name="three closers for three facts"
Three facts of three shapes: a claim about two numerals, a claim about the remainder of a variable, and an identity about the greatest common divisor, `Nat.gcd`.

```lean
theorem three_facts (n a : Nat) : 7 ∣ 91 ∧ (n % 2 = 0 ∨ n % 2 = 1) ∧ Nat.gcd a 0 = a := by
  refine ⟨?_, ?_, ?_⟩ -- @at t1
  all_goals first | decide | omega | simp -- @at t2
```

`∣` is read "divides". `refine ⟨?_, ?_, ?_⟩` ({{lesson 06-04}}) leaves one goal per fact, and `all_goals` ({{lesson 05-04}}) runs the `first` line on each. On each goal, `first` tries `decide`, then `omega`, then `simp`, in that order, and keeps the first that succeeds; the order decides which closer gets each goal. Say which closed which before you read on.
:::

:::two-handed code name="the clamp suggestions"
The clamp's upper bound, with the call commit a chose. Its definition is in {{lesson 10-03}} and `examples/ClampBackoff.lean`.

```lean
theorem clampBackoffMs_le_max (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  grind only [clampBackoffMs] -- @at u1
```

Ask gave a list. Read set aside the call with made-up names, the script, and the call with a modifier you could not explain. Shrink kept the call that names only the definition: by the rule after I67, the proof is one case split on one definition, with no rewrite step to separate out, so one call already says what it uses. {{lesson 10-03}} gave a second shrunk proof, `fun_cases` followed by `omega` in each case: longer, and it shows the case split. Either one names what the bound depends on: the definition of the clamp, and `hValid`.
:::

After `refine` in three closers for three facts, the goal list is:

:::state 10-automation/examples/ThreeFacts@t1 after

:::fold Write something before opening: which closer closed which goal?
`decide` closed `7 ∣ 91`: no variables, so it can evaluate the claim. On the remainder goal, `decide` refuses the variable `n`, and `omega` closes it, because a remainder by the numeral 2 is in its territory. On the gcd goal, `decide` refuses `a` and `omega` treats `Nat.gcd a 0` as an atom (`demos/GcdIsAnAtom.lean` pins both failures), so `simp` closes it with a library lemma: the gcd of any number and zero is that number. `three_facts_by_hand` in `examples/ThreeFacts.lean` writes one bullet per goal and shows the same match. The `first` line is shorter, and it hides this match: shrink it to bullets when a reader needs to see it.
:::

:::paper
The clamp's upper bound, as you would write it. Let `minMs ≤ maxMs`. The clamp has three branches. If the raw delay is below `minMs`, the result is `minMs`, which is at most `maxMs` by the hypothesis. Otherwise, if the raw delay is above `maxMs`, the result is `maxMs` itself. Otherwise the raw delay is at most `maxMs`, and the result is the raw delay. In every branch the result is at most `maxMs`. This is the sentence `grind only [clampBackoffMs]` should let you write: it names the definition, and the definition's branches are the proof.
:::

:::not-proved
A proof that came from `try?` is a proof like any other: it establishes the statement as written, from the definitions and the axioms it uses, here {{fact 10-automation/examples/ClampSuggestions axioms}}. `try?` adds no trust and removes none. It also explains nothing: a pasted call says which tactic closed the goal, not why the goal holds. `clampBackoffMs_le_max` assumes `minMs ≤ maxMs`; it says nothing about a configuration where the range is empty, nor about the doubling step `nextBackoffMs` or the HTTP client that calls the clamp.
:::

:::from-code
`try?` is an IDE quick-fix list: each entry would make the red squiggle go away. You accept a quick fix only after reading its diff, because "it compiles" is not "it is what I meant". The course's check refusing `+arith` is your project's lint rule refusing a fix the IDE offered. `try t` is an empty `catch` block, with the same risk: the failure surfaces later, somewhere else.
:::

:::from-math
A suggestion is a found proof, not an explanation. The philosophy of mathematical practice separates a proof that certifies, which a checker accepts, from a proof that explains why the result holds. The four colour theorem is the standard contrast: its proofs by computer check every case and were long criticised for explaining little. The shrunk call and the on-paper proof above are the course's version of that distinction, at a small scale.
:::

## IN YOUR EDITOR

Open `chapters/10-automation/examples/ClampSuggestions.lean` and put the cursor at the end of line {{fact 10-automation/examples/ClampSuggestions#u1 line}}, the `grind only [clampBackoffMs]` line. The Infoview shows the goal before that call:

:::state 10-automation/examples/ClampSuggestions@u1 before

Now run the workflow by hand. Replace `grind only [clampBackoffMs]` with `try?` and read the list in the Infoview. Click the third suggestion, or paste it in place of `try?`, then delete `try?`. Check the file:

```sh
./prove check chapters/10-automation/examples/ClampSuggestions.lean
```

You should see:

:::expected 10-automation/examples/ClampSuggestions

Undo your edit (the example file is the course's, not yours). For the math lens, open `chapters/10-automation/examples/ThreeFacts.lean`, put the cursor at the end of the `all_goals first | decide | omega | simp` line, and delete `| simp` from it. Which goal fails now, and whose report does Lean show? Read its `where` lines: which atom stands for the gcd? Undo the change, then check this lesson's exercises from the repository root:

```sh
./prove check 10-04
```

## PRACTICE

<!-- lint-allow: number reason=minutes of practice, not a count of goals or steps -->
**Warm-up** (`10-04-ex1`, about 5 minutes): ask `try?` about two goals, read each list, and keep a proof you can read. `try?` itself is turned off in the check. In your browser: {{live 10-automation/exercises/04-ex1-ask-read-keep/AskReadKeep}}

**Core, code** (`10-04-ex2`, about 8 minutes): a teammate proved the clamp's upper bound with the first suggestion, pasted as printed. Prove the lower bound of the next delay with the smallest call that names what it needs. In your browser: {{live 10-automation/exercises/04-ex2-shrink-the-suggestion/ShrinkClamp}}

**Core, math** (`10-04-ex2m`, about 8 minutes): four facts in one statement, closed by `refine` and one `first` line. In your browser: {{live 10-automation/exercises/04-ex2m-three-closers/ThreeClosers}}

Do either Core variant; both count. In the browser, `try?` runs the Lean version of the live site, which may differ from this course's pinned version, so its list can differ from the one pinned here; the check on your machine uses the pinned version.

**Read the error** (`10-04-st`, off the clock, about 6 minutes): the teammate's `first | omega | decide`. Say whose error Lean kept, how to see the other one, and where the claim breaks.

:::exercises

## EXPLAIN IT

Open `chapters/10-automation/NOTES.md` (run `./prove notes 10` first if it does not exist yet) and answer the three prompts under "10-04" ("What I proved, and why the statement says what I meant", "Which hypothesis or definition, if changed, breaks it", "What this proof does not establish") about the Core exercise you did (`10-04-ex2` or `10-04-ex2m`). Under the first prompt, say which call you kept and why it was the smallest one that still names what the proof needs.

Compare your answers with "10-04 check your explanation" in `chapters/10-automation/HINTS.md`.

## CARDS

```card
id: 10-04-a
q: What four steps turn a `try?` suggestion into a proof line you keep?
a: Ask (try?), read (taught by the course? names what it needs? can you explain it?), shrink (the smallest proof you can read that names what it uses; delete try?), explain (one sentence why the goal holds).
```

```card
id: 10-04-b
q: `first | omega | decide` fails. Whose error do you see, and how do you read the other one?
a: decide's: first reports only the last alternative's failure. Run `omega` alone (or put it last) to read its report.
```
