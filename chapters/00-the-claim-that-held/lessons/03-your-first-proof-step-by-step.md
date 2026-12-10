---
id: 00-03
title: Your first proof, step by step
minutes: 31
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: [⊢, ∧, →, ∀, ∃, ¬]
requires: []
lens: both
lab: proof-theater
lab_model: 00-the-claim-that-held/examples/FirstProof
figures: [I41b, I170]
recall: [00-02-a, 00-01-a, 00-02-b]
skills: [evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back from {{lesson 00-01}} and {{lesson 00-02}}. In the last lesson, Lean's proof about `clamp` failed until it got one more assumption; the proof in this lesson goes through, and you read it one step at a time.

## COMMIT

So far you have seen what a proof attempt reports when it fails. Now you read one that succeeds. A proof works toward a **goal**: one thing still to be shown. At each step you can ask two questions: what may I assume now, and what is still to be shown?

Start with two everyday facts.

```commit
id: a
kind: choice
prompt: You know two facts: it is raining, and it is cold. Must it then be true that it is cold and it is raining?
choice: y | Not always: "and" can mean "and then", and the order of events matters. | misc=and-means-then
choice: z | Only if we know more about the weather: whether the swap works depends on what the facts say. | misc=needs-facts-about-p
choice: w | Yes, but only because rain and cold are about the same moment; for facts about different times it can fail. | misc=and-same-moment
choice: x | Yes, always: both facts hold, so they hold in either order. | correct
feedback: x | Right. "It is cold and it is raining" asks for the same two facts as "it is raining and it is cold", and you hold both. The proof in this lesson says exactly this, in a form that works for any two facts, not only facts about weather.
feedback: y | In everyday speech "and" sometimes carries time: "she sat down and ate" is not the same story as "she ate and sat down". In logic, and in Lean, "and" never carries time. "Raining and cold" says only that both hold, so "cold and raining" says the same thing.
feedback: z | The swap never looks inside the facts. Whatever "it is raining" and "it is cold" say, if both hold, then both hold. That is why one proof will cover every pair of facts, not only these two.
feedback: w | Time plays no part. "p and q" says that both facts hold, whatever moments they are about: "it rained on Monday and it was cold on Tuesday" swaps to "it was cold on Tuesday and it rained on Monday", and says the same thing.
```

Now replace the weather with letters: p and q stand for any two statements, true or false.

```commit
id: b
kind: number
prompt: A proof of "if p and q, then q and p" first assumes "p and q", then unpacks it into two facts, p and q. Right after unpacking, how many goals are left?
answer: {{fact 00-the-claim-that-held/examples/FirstProof#s2 goals_after}}
band: exact | Right: one goal. "q and p" is one thing to show, drawn as one card, until a step builds it. Holding p and q does not build it on its own.
band: low | Holding the pieces is not the same as having built the goal. After unpacking you hold p and q, but "q and p" still has to be put together, q first, by one more step. | misc=unpacking-proves
band: high | Too many. The facts you hold, p and q, are what you may assume, not things left to show; "q and p" is one goal. | misc=facts-are-goals
band: other | If you said two, you counted the two halves of "q and p" as two goals. Lean shows one goal, one card, until a step splits it, and the last step of this proof builds both halves at once, without splitting. | misc=and-goal-is-two
```

## LAB

:::lab proof-theater model=00-the-claim-that-held/examples/FirstProof caption="What you're looking at: a three-line proof with the state Lean shows after each line; the source pane holds the proof, and Lean's state pane its own display."
Lean shows its state in a panel of its own, the state pane; the editor calls that panel the **Infoview**, and the theater uses the same name. Switch on **Predict mode**, then press **Next**. Before each step the theater asks how many goals the Infoview will show after it. Answer, and only then compare with Lean's real state. Three symbols appear in the Infoview: `⊢` is read "the goal is", `∧` is read "and", and `→` is read "implies". You do not need to follow every word in the source pane yet; REASON reads each state aloud, line by line.
:::

:::reveal a
Yes, always. "p and q" claims only that both hold; nothing in it says which came first. So if it is raining and it is cold, then it is cold and it is raining. The proof in the LAB is this argument, written for Lean with letters in place of the weather: assume "p and q", take out the two facts, and put them back together the other way round.
:::

:::reveal b
Lean shows {{fact 00-the-claim-that-held/examples/FirstProof#s2 goals_after}} goal after the unpacking step: {{goals 00-the-claim-that-held/examples/FirstProof@s2}}, read "the goal is q and p". The two facts now sit above the line, named `hp` and `hq`, but the goal has not moved. Only the last step builds "q and p" out of them.
:::

## REASON

### The whole proof

Here is the proof from the LAB, as the file `examples/FirstProof.lean` has it.

:::preview
```lean
theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by
  intro h -- @at s1
  obtain ⟨hp, hq⟩ := h -- @at s2
  exact ⟨hq, hp⟩ -- @at s3
```

Comments that start with `-- @` are labels the course's tools use to name each step; Lean ignores them.
:::

Read the first line aloud: *for any statements p and q, p and q implies q and p.* `theorem and_swap` gives the theorem its name. `(p q : Prop)` says what p and q are. The colon after it introduces the statement itself, and `:= by` means "here is the proof, as steps". The three lines under it are the steps.

Recall from {{lesson 00-01}}: a **statement** is a claim written exactly, in Lean, and a **theorem** is a statement with a proof Lean accepted. "7 is prime" is a statement once it is written in Lean. `Prop` is Lean's word for a statement: a sentence that is true or false, the kind of thing a proof can be about. On paper you would begin "let p and q be arbitrary statements"; `(p q : Prop)` is that sentence.

### Reading a state aloud

A **proof** is an argument that a statement holds, written so that a **checker**, a program that confirms each step follows the rules, can confirm every step. Here the checker is Lean. Between steps Lean shows a **proof state**: everything you may assume, and the goal you still have to show. The state before the first step:

:::state 00-the-claim-that-held/examples/FirstProof@s1 before

Read it top to bottom, aloud.

- `p q : Prop` is read "p and q are statements". Here, and in every proof state, the colon reads "is a …" or "are …": the names on its left, and what they are on its right.
- `⊢` is read "the goal is". Everything above it is what you may assume. What follows it is what you must show.
- The goal is read "p and q implies q and p", or "if p and q, then q and p". The two "and"s group first, so the arrow joins two halves: "p and q" on its left, "q and p" on its right.

The box is one goal, drawn as a card: what you may assume above, what you must show after `⊢`. So far you may assume only that p and q are statements, not that either of them holds.

:::figure I41b caption="What you're looking at: six symbols you will see in proof states, each with its spoken reading; typing them comes in chapter 01." misread="you must find these symbols on your keyboard"

The six readings, with more symbols, are also in the Unicode table on the [reference page](/learn/prove-it/reference/#unicode).

:::from-code
A proof state is like a debugger paused at a line. Above `⊢` are the names in scope, each with what it is; nothing runs, and no name has a value you could print. After `⊢` is what you still owe, like the value a function must still return. Each step of the proof moves the pause point and changes what is in scope.
:::

### Three steps, three states

Each of the three lines is a **tactic**: a command that changes the proof state. You write your first tactic proofs in 01-05, and these three later still: `exact` in 03-02, `intro` in 04-03 and `obtain` in 05-01. Here you read them. After each line comes the state Lean shows, then the same state in plain English.

:::figure I170 caption="What you're looking at: the swap in four stages, what you may assume above a line and what you must show below it; the goal stays the same until the last move builds it." misread="the proof needs to know what p and q say"

**The `intro h` line: assume the "if" part.** To show "if p and q, then q and p", you assume "p and q" and then show "q and p". That is what an "if … then" claim asks for. The tactic `intro h` makes the assumption and names it `h`:

:::state 00-the-claim-that-held/examples/FirstProof@s1 after

In plain English: you may assume h, a proof of p and q. You must show: q and p.

`h` is a **hypothesis**: a named assumption, written above the line. `h : p ∧ q` is read "h is a proof of p and q". The arrow has left the goal: its left half moved above the line, and its right half is what remains to show.

**The `obtain ⟨hp, hq⟩ := h` line: unpack the pair.** `h` holds two facts at once. This line takes it apart into two hypotheses, one per fact, named `hp` and `hq`. Read `:=` here as "from": obtain hp and hq from h. The angle brackets `⟨ ⟩` hold the two pieces of a pair; they are not parentheses.

:::state 00-the-claim-that-held/examples/FirstProof@s2 after

In plain English: you may assume hp, a proof of p, and hq, a proof of q. You must show: q and p.

This is the state commit b asked about. You hold both pieces, but the goal is exactly what it was: one goal, on one card. If you said none, you took holding the pieces for having built the goal. If you said two, you counted the halves of "q and p" as separate goals; Lean splits a goal only when a step asks it to.

**The `exact ⟨hq, hp⟩` line: build the goal.** `exact` says "here is exactly what the goal asks for". `⟨hq, hp⟩` puts the two facts together into a pair, with the fact about q first. After this line the goal count is {{fact 00-the-claim-that-held/examples/FirstProof#s3 goals_after}}, and Lean shows {{goals 00-the-claim-that-held/examples/FirstProof@s3}}.

In plain English: nothing left to show. The proof is complete.

:::fold Write something before opening: the last line puts hq before hp. Why that order?
The goal is `q ∧ p`, so the pair must give a proof of q first and a proof of p second. `hq` is the proof of q. The order inside the brackets follows the order in the goal, not the order in which the facts were unpacked. Unpacking `h` gave p first because `h` said "p and q"; building the goal needs q first because the goal says "q and p".
:::

:::from-math
"Assume P ∧ Q. Then P and Q. Hence Q ∧ P." Each Lean line is one of these sentences. `obtain` is one ∧-elimination that releases both halves at once (`And.casesOn`, shown in the deeper fold of {{lesson 00-04}}); logicians call these rules natural deduction.
:::

:::paper
Assume p and q both hold. Then p holds, and q holds. So q holds and p holds, which is q and p.
:::

:::fold Write something before opening: match each sentence of the paper proof to a line of the Lean proof.
"Assume p and q both hold" is `intro h`: the assumption becomes the hypothesis `h`. "Then p holds, and q holds" is `obtain ⟨hp, hq⟩ := h`: one hypothesis per fact. "So q holds and p holds, which is q and p" is `exact ⟨hq, hp⟩`: the two facts, put together in the order the goal asks for. The paper proof and the Lean proof make the same three moves; Lean's version names every fact, so the checker can confirm each move.
:::

### Why one proof covers every p and q

None of the three lines asks what p says, or what q says. The proof uses only the shape "p and q": a pair of facts, which can be taken apart and put back together in either order.

So the letters can stand for anything. p can be "7 is prime" and q "2 + 2 = 4". Any two statements can fill the places of p and q, true or false, and the one proof covers every choice. Lean reads `(p q : Prop)` that way: for all statements p and q, the claim holds.

Compare this with {{lesson 00-01}}. There, Lean evaluated Euler's polynomial at forty inputs, one at a time, and each evaluation settled one input and said nothing about the next. Here there is nothing to evaluate: p and q are not values that Lean could plug in. The proof is an argument about a shape, so it reaches every input of that shape, including the ones nobody will ever write down. This is "tests sample, proofs cover" (figure I1 in {{lesson 00-01}}) in its smallest form.

:::familiar math
If you picked "and can mean and then" in commit a, you read "and" as a sequence in time. Everyday English does that. Logic's "and", written `∧`, has no time in it: p ∧ q says that both hold, together. So q ∧ p says the same thing, and the proof shows Lean agrees. The same holds for facts about different moments: time is never part of `∧`.

If you picked "only if we know more about the weather", you expected the swap to depend on what the facts say. A proof that needed facts about p would have to say which p, and it would cover only that one. This proof names no p at all, which is why it holds for every p.
:::

:::from-code
The same three moves, assume, unpack and rebuild, are how you prove that a refactor keeps a contract. Assume the old precondition, take it apart into the facts it gives you, and build the postcondition the new code must meet from those facts. The proof never runs the code on an example; it covers every call that meets the precondition.
:::

### Six symbols to read aloud

Proof states are written with a few symbols. Three are in this proof; three more arrive soon. Figure I41b gives each reading; here is an everyday sentence with each one. Typing them in the editor comes in chapter 01.

| Symbol | An everyday sentence with it |
|---|---|
| `⊢` | The goal is: q and p. This is what you still must show. |
| `∧` | It is raining ∧ it is cold: both hold. |
| `→` | It is raining → the street is wet: if it is raining, then the street is wet. |
| `∀` | ∀ natural numbers n, n + 0 = n: for every natural number n, adding 0 changes nothing. |
| `∃` | ∃ a natural number n with n + n = 10: some natural number doubles to 10. |
| `¬` | ¬ it is raining: it is not raining. |

Read `→` as "implies" or as "if … then", never as "hence". "p → q" does not say that p holds; it says only what follows if p does. If the "if" part is false, an if-then claim makes no promise, so it counts as true: "if it is raining, the street is wet" is not broken on a dry day. Chapter 05 returns to this.

:::not-proved
`and_swap` says only that whenever two statements both hold, they hold in the other order too. It does not say that p holds, or that q does: it never asks. It says nothing about rain or cold, nor about any program; the weather was a way to read it, not part of it. The basic principles the proof relied on, as Lean lists them: {{fact 00-the-claim-that-held/examples/FirstProof axioms}}. {{lesson 00-04}} explains what that confirmation rests on.
:::

## IN YOUR EDITOR

Once your workbench is set up ({{lesson 00-05}}), open `chapters/00-the-claim-that-held/examples/FirstProof.lean`. Comments that start with `-- @` are labels the course's tools use; ignore them. Put the cursor at the end of the `intro h` line (line {{fact 00-the-claim-that-held/examples/FirstProof#s1 line}}). The Infoview, the panel beside your code, shows the state after that line:

:::state 00-the-claim-that-held/examples/FirstProof@s1 after

Move the cursor down to the end of the `obtain` line and watch the state change: `h` disappears, and `hp` and `hq` take its place. Then check the whole file from the repository root:

```sh
./prove check chapters/00-the-claim-that-held/examples/FirstProof.lean
```

You should see:

:::expected 00-the-claim-that-held/examples/FirstProof

"goal met: pass" means the proof is complete and Lean confirmed every step. The bracket after it says that no step was left out with `sorry`, and lists the basic principles the proof relied on; {{lesson 00-04}} says more about both. In a terminal, `./prove goals` with the file path, a colon and a line number prints the state at that line, the same one the Infoview shows.

Until then, open the proof in your browser: {{live 00-the-claim-that-held/examples/FirstProof}}

## PRACTICE

**Core** (`00-03-ex1`, four claims about a midpoint): `midpoint lo hi` is the number halfway between `lo` and `hi`, rounded down to an integer. Rounded down means the floor: toward minus infinity, so the midpoint of −3 and 0 is {{fact 00-the-claim-that-held/demos/MidpointClaims#negative eval}}, not −1. Four everyday claims are made about it, and one of them fails for some input. Predict which one, step through Lean's four proof attempts, then give the claim's number and an input where it fails. You write three numbers and no proof.

:::from-code
In Java or Go, `(lo + hi) / 2` overflows when `lo + hi` is larger than the biggest `int`, and the result goes negative. That bug sat for about nine years in the binary search of Java's standard library (Joshua Bloch, "Extra, Extra - Read All About It: Nearly All Binary Searches and Mergesorts are Broken", Google Research blog, 2 June 2006, [research.google/blog](https://research.google/blog/extra-extra-read-all-about-it-nearly-all-binary-searches-and-mergesorts-are-broken/)). Lean's `Int` has no size limit: in `demos/MidpointClaims.lean`, the largest signed 64-bit integer, {{fact 00-the-claim-that-held/demos/MidpointClaims#max64 eval}}, plus 1 evaluates to {{fact 00-the-claim-that-held/demos/MidpointClaims#big eval}}. Lean's fixed-width types, such as `Int64`, do wrap: there the same sum is {{fact 00-the-claim-that-held/demos/MidpointClaims#wrap eval}}. So these four claims are about the mathematics of the midpoint, not about fixed-width integers. Rounding differs too: Java's `(-3 + 0) / 2` gives −1, because Java rounds toward zero; Lean's `Int` gives {{fact 00-the-claim-that-held/demos/MidpointClaims#negative eval}}.
:::

The `./prove` commands need your workbench ({{lesson 00-05}}). Until then, use the browser version linked on the exercise card, which shows Lean's messages beside the code; the exercise README says what the course checks.

**Lean's four attempts.** `demos/MidpointClaims.lean` tries to prove each claim with the same two steps: replace `midpoint` by its definition, then hand the rest to an automatic tactic for arithmetic, `omega` (division by 2 included; you met its messages in {{lesson 00-02}}). Here are the four states after the first step, one per claim, in the order of the claims. Read each one aloud; `≤` is read "is at most", `<` "is less than", and `Int` means the integers.

:::state 00-the-claim-that-held/demos/MidpointClaims@a1 after

:::state 00-the-claim-that-held/demos/MidpointClaims@b1 after

:::state 00-the-claim-that-held/demos/MidpointClaims@c1 after

:::state 00-the-claim-that-held/demos/MidpointClaims@d1 after

`(lo + hi) / 2` is the midpoint with `midpoint` written out. The states show the four claims; none of them says which claim fails.

:::fold Write something before opening: which claim do you expect to fail, and for which input?
Lean's output for the whole file:

{{output 00-the-claim-that-held/demos/MidpointClaims}}

The `omega` line of each attempt, in the order of the claims, is line {{fact 00-the-claim-that-held/demos/MidpointClaims#a2 line}}, {{fact 00-the-claim-that-held/demos/MidpointClaims#b2 line}}, {{fact 00-the-claim-that-held/demos/MidpointClaims#c2 line}} or {{fact 00-the-claim-that-held/demos/MidpointClaims#d2 line}}; the error names the line of the attempt that failed. The `where` part at the bottom says which letter is which. As in {{lesson 00-02}}, read each constraint as a sentence about `lo`, `hi` and the midpoint. The last one is the key: with c the rounded-down midpoint (a + b) / 2, `0 ≤ a + b - 2*c ≤ 1` says that 2c is a + b or one less. Then find two numbers from 0 up that satisfy all the constraints.
:::

:::exercises

## EXPLAIN IT

Answer the three EXPLAIN IT prompts about `midpoint` and `holdsAt` from the Core exercise, under 00-03 in your notes, in the order of the prompts. Until your workbench is set up ({{lesson 00-05}}), a text file of your own works as well.

Then open "Check your explanation" below; it is also "00-03 check your explanation" in `chapters/00-the-claim-that-held/HINTS.md`.

## CARDS

```card
id: 00-03-a
q: In a proof state, how do you read `⊢` aloud, and what is written above it?
a: "The goal is". Above it, one per line: a name, a colon, and what it is: `lo : Int` says lo is an integer; `h : p ∧ q` says h is a proof of p and q.
```

```card
id: 00-03-b
q: Why does one proof of "p and q implies q and p" cover every choice of p and q?
a: It uses only the shape "p and q", never what p and q say.
```
